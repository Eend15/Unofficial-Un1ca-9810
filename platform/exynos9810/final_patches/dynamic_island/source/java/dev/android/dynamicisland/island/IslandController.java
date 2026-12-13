package dev.android.dynamicisland.island;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.graphics.RectF;
import android.media.AudioManager;
import android.media.session.MediaSession;
import android.os.Handler;
import android.os.Looper;
import android.os.SystemClock;
import android.service.notification.StatusBarNotification;
import android.view.MotionEvent;
import android.view.View;
import dev.android.dynamicisland.island.feedback.AudioLevels;
import dev.android.dynamicisland.island.feedback.Haptics;
import dev.android.dynamicisland.island.model.IslandItem;
import dev.android.dynamicisland.island.source.TorchSource;
import dev.android.dynamicisland.island.view.IslandHost;
import dev.android.dynamicisland.island.view.IslandView;
import dev.android.dynamicisland.island.window.IslandWindow;
import dev.android.dynamicisland.settings.ModuleSettings;
import dev.android.dynamicisland.xposed.hooks.HideDuplicated;
import dev.android.dynamicisland.xposed.hooks.ShadeMediaPlayer;
import dev.android.dynamicisland.xposed.Diagnostics;
import dev.android.dynamicisland.xposed.XLog;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * Facade of the island: the single per-process entry point for the Xposed hooks and the callback
 * target of the {@link IslandView} and its window. The work lives in focused collaborators:
 * {@link IslandSources} (gathering), {@link ItemLedger} (ordering, deferral, minimizing, cycling),
 * {@link IslandPlacement} (window, geometry, suppression), {@link HeadsUpTakeover} (banner and
 * verification-code cards), {@link ItemLauncher} and {@link ShadeDragRelay}.
 *
 * <p>There is one instance per System UI process ({@link #init}, {@link #get}). Every state change
 * ends in {@link #requestRefresh()}, which coalesces requests and rebuilds the list on the main
 * thread. Unless noted, everything here runs on the main thread; the {@code set*} / {@code on*}
 * entry points that hooks may call from other threads either post to the main thread or only touch
 * main-thread-safe state.
 */
public final class IslandController implements IslandHost, IslandWindow.Listener {
    private static IntentFilter previewFilter() {
        IntentFilter filter = new IntentFilter(ModuleSettings.ACTION_PILL_PREVIEW);
        filter.addAction(Diagnostics.ACTION_STATUS_PING);
        return filter;
    }

    /** Never re-run a deferred refresh sooner than one frame. */
    private static final long MIN_DEFERRED_REFRESH_MS = 16L;
    /** From this much of the shade pulled down, the island is under it. */
    private static final float SHADE_OPEN_FRACTION = 0.02f;

    private static IslandController instance;

    private final Context ctx;
    /** All callbacks and UI work run here. */
    private final Handler main = new dev.android.dynamicisland.xposed.GuardedHandler(Looper.getMainLooper());
    private final AudioLevels audio = new AudioLevels();
    private final dev.android.dynamicisland.island.feedback.RecorderInput recordingInput;
    private final Haptics haptics;

    private final IslandSources sources;
    private final ItemLedger ledger = new ItemLedger();
    private final IslandPlacement placement;
    private final HeadsUpTakeover headsUp;
    private final IncomingCallBanner incomingBanner = new IncomingCallBanner();
    private final SamsungCallPopupTakeover callPopup;
    private final ItemLauncher launcher;
    private final ShadeDragRelay shadeDrag;
    private final ShadeWatch shadeWatch;

    private boolean refreshPosted;
    private boolean started;
    /** May be read by data-source callbacks that request refresh off-main. */
    private volatile boolean disabled;
    private final Runnable refreshRunnable = this::refreshNow;
    /** Key to "kind package" of the items of the last refresh, for the event log. */
    private Map<String, String> lastItems = new LinkedHashMap<>();

    // Every size is fixed in pixels from the density the island was built with. Samsung's screen
    // resolution switch (HD+/FHD+/WQHD+) and display zoom change the density while SystemUI keeps
    // running, so the window is built again then; otherwise the island stays at the old scale.
    private static final long DENSITY_SETTLE_MS = 300L;
    private int builtDensityDpi;
    private boolean densityRebuildPending;

    private IslandController(Context ctx, ClassLoader classLoader) {
        this.ctx = ctx;
        builtDensityDpi = ctx.getResources().getConfiguration().densityDpi;
        recordingInput = new dev.android.dynamicisland.island.feedback.RecorderInput(ctx, () -> {
            IslandView current = placementView();
            if (current != null) current.onRecordingAudioFrame();
        });
        sources = new IslandSources(ctx, classLoader, main, this::requestRefresh);
        haptics = new Haptics(ctx);
        placement = new IslandPlacement(ctx, main, classLoader, this, this, audio);
        headsUp = new HeadsUpTakeover(sources, placement, this::refreshNow);
        callPopup = new SamsungCallPopupTakeover(ctx, main);
        // Incoming-call cards off: Samsung's own window owns the call until it is answered or ends.
        callPopup.holdWhile(() -> !ModuleSettings.incomingCallCards() && sources.incoming.phoneRinging());
        shadeWatch = new ShadeWatch(main, () -> {
            IslandView current = placement.view();
            return current == null ? null : new ShadeWatch.Target() {
                @Override public boolean needsWatching() { return current.shadeNeedsWatching(); }
                @Override public void shade(float fraction) {
                    current.setShadeFraction(fraction);
                    sources.events.setShadeOpen(fraction > SHADE_OPEN_FRACTION); // a missed closing report must not hold the popups back for good
                }
            };
        }, dev.android.dynamicisland.xposed.hooks.SystemUiHooks::shadeFraction);
        placement.setOnUnlocked(sources.unlock::onUnlocked);
        launcher = new ItemLauncher(ctx, haptics, placement::view);
        shadeDrag = new ShadeDragRelay(ctx, placement::statusBar);
        Diagnostics.live("system ui memory",
                new dev.android.dynamicisland.xposed.MemoryReport(dev.android.dynamicisland.island.window.IslandWindow::materialBufferStats)::line);
    }

    /** Creates the controller on first call (from the System UI hook) and returns it. */
    public static synchronized IslandController init(Context ctx, ClassLoader classLoader) {
        if (instance == null) {
            ModuleSettings.ensureStarted(); // start reading the settings now, not on the first getter call
            instance = new IslandController(ctx, classLoader);
            instance.main.post(instance::start);
            XLog.i("controller created");
        }
        return instance;
    }

    /** The controller, or null before {@link #init}. */
    public static IslandController get() {
        return instance;
    }

    /** Native runtime disables this process's island before restarting SystemUI. */
    public void onDisabled() {
        if (Looper.myLooper() != main.getLooper()) { main.post(this::onDisabled); return; }
        disabled = true;
        placement.dispose();
        main.removeCallbacks(refreshRunnable);
        refreshPosted = false;
        sources.media.cancelPending();
        HideDuplicated.cancelPending();
    }

    // ---- public API used by the hooks ----------------------------------------------------------

    /** Whether a touch at this screen point lands on the island (false while nothing of it takes touches). */
    public boolean isOnIsland(float screenX, float screenY) {
        IslandView view = placement.view();
        return view != null && view.containsScreenPoint(screenX, screenY);
    }

    public IslandItem itemForKey(String notificationKey) {
        return sources.oa.itemForKey(notificationKey);
    }

    public IslandItem mediaItemForSession(MediaSession.Token token) {
        return sources.media.itemForSession(token);
    }

    public boolean isRecordingSession(MediaSession.Token token) {
        return sources.media.isRecordingSession(token);
    }

    private final AutoOpenCards autoOpenCards = new AutoOpenCards();
    /** Prepared for review only: deliberately has no preference key or settings control. */
    private static final boolean ENABLE_SOURCE_PEEKS = false;
    private final SourcePeekRequests sourcePeekRequests = ENABLE_SOURCE_PEEKS ? new SourcePeekRequests() : null;
    private List<StatusBarNotification> lastNotifications = java.util.Collections.emptyList();

    public boolean ownsHeadsUp(String key) { return headsUpOwner(key) != null; }
    public Object headsUpOwner(String key) {
        IslandItem call = sources.incoming.item(key);
        IslandView view = placement.view();
        IslandItem fallback = incomingBanner.owner(key, view);
        if (fallback != null) return fallback;
        return call != null && view != null && !view.isSuppressedNow() && view.isShowingCard(call)
                ? call : headsUp.owner(key);
    }

    public boolean isShownAsCard(IslandItem item) {
        IslandView view = placement.view();
        return view != null && view.isPaintingCard(item);
    }

    public void start() {
        if (Looper.myLooper() != Looper.getMainLooper()) {
            main.post(this::start);
            return;
        }
        if (started || disabled) return;
        started = true;
        sources.start(this::requestRefresh);
        // the position settings take effect without a restart (and the sample item comes and goes with them)
        ModuleSettings.setOnSwitchesChanged(() -> main.post(() -> {
            sources.syncOptionalSources();
            onNotificationsSnapshot(lastNotifications);
            requestRefresh();
            HideDuplicated.rebuild();
            ShadeMediaPlayer.refreshVisiblePlayers();
            dev.android.dynamicisland.xposed.hooks.ShadeLiveCards.refreshVisibleCards(true);
            dev.android.dynamicisland.xposed.hooks.StockPopupStyle.refresh();
        }));
        ModuleSettings.setOnPlacementChanged(() -> main.post(() -> {
            placement.updateGeometry();
            requestRefresh();
        }));
        try {
            ctx.registerReceiver(new BroadcastReceiver() {
                @Override
                public void onReceive(Context context, Intent intent) {
                    requestRefresh();
                }
            }, new IntentFilter("android.media.action.MICROPHONE_MUTE_CHANGED"), Context.RECEIVER_NOT_EXPORTED);
        } catch (Throwable t) {
            XLog.e("mute receiver failed", t);
        }
        try {
            // the settings app moves the island on the real status bar while the position page is open
            ctx.registerReceiver(new BroadcastReceiver() {
                @Override
                public void onReceive(Context context, Intent intent) {
                    String sender = getSentFromPackage();
                    if (!ModuleSettings.PACKAGE.equals(sender) && !"io.mesalabs.unica.dynamicisland".equals(sender)) {
                        return; // only the module's own settings app may move the island
                    }
                    if (Diagnostics.ACTION_STATUS_PING.equals(intent.getAction())) {
                        Diagnostics.acknowledgeStatus(context, intent.getLongExtra("nonce", 0));
                        Diagnostics.publishRequested(context);
                        return;
                    }
                    ModuleSettings.applyPlacementPreview(intent);
                    requestRefresh();
                }
            }, previewFilter(), Context.RECEIVER_EXPORTED);
        } catch (Throwable t) {
            XLog.e("position preview receiver failed", t);
        }
        try {
            ctx.getSystemService(AudioManager.class)
                    .addOnCommunicationDeviceChangedListener(ctx.getMainExecutor(), device -> requestRefresh());
        } catch (Throwable t) {
            XLog.e("speaker listener failed", t);
        }
        requestRefresh();
        placement.scheduleFallbackWindow();
    }

    /** Schedules one list rebuild on the main thread; many requests in a row cost a single refresh. Any thread. */
    public void requestRefresh() {
        if (disabled) return;
        if (Looper.myLooper() != main.getLooper()) {
            main.post(this::requestRefresh);
        } else if (!refreshPosted) {
            refreshPosted = true;
            main.post(refreshRunnable);
        }
    }

    public void onStatusBarViewAttached(View statusBar) {
        if (disabled) return;
        if (placement.statusBar() == statusBar) {
            return;
        }
        placement.statusBarAttached(statusBar);
        requestRefresh();
    }

    public void onStatusBarViewDetached(View statusBar) {
        placement.statusBarDetached(statusBar);
    }

    /**
     * A heads-up banner is about to be shown: take it over as an island card when the island can show
     * it right now.
     *
     * @return true when the island took it (the stock banner must stay away)
     */
    public boolean peekHeadsUp(StatusBarNotification sbn) {
        if (ModuleSettings.systemPopupStyle()) return false;
        boolean wasIncoming = sbn != null && sources.incoming.item(sbn.getKey()) != null;
        if (sources.incoming.posted(sbn)) {
            refreshNow();
            return ownsHeadsUp(sbn.getKey());
        }
        if (wasIncoming) refreshNow();
        return headsUp.take(sbn);
    }

    /** Whether the island has this notification or will take it from the stock banner (nothing is shown). */
    public boolean claimsNotification(StatusBarNotification sbn) {
        return headsUp.claims(sbn);
    }

    /** Whether the island shows this notification right now or just did (its card is up, or was a moment ago). */
    public boolean showingNotification(String key) {
        return headsUp.showing(key);
    }

    /** As above, knowing how the system rates the notification (null when it does not say). */
    public boolean claimsNotification(StatusBarNotification sbn, Integer importance) {
        return headsUp.claims(sbn, importance);
    }

    /** Whether the island takes this call over from Samsung's own window right now (else that window must stay). */
    private boolean islandTakesCall(StatusBarNotification sbn) {
        IslandView view = placement.view();
        if (ModuleSettings.systemPopupStyle()) return dev.android.dynamicisland.xposed.hooks.StockPopupStyle.isShowing(sbn.getKey())
                || incomingBanner.owner(sbn.getKey(), view) != null;
        return SamsungCallPopupTakeover.replaceable(sbn.getNotification(), headsUpOwner(sbn.getKey()) != null,
                view != null && !view.isSuppressedNow());
    }

    /** Native popup pin/unpin can happen after the notification snapshot. */
    public void onSystemPopupChanged() {
        callPopup.setNotifications(lastNotifications, this::islandTakesCall);
        dev.android.dynamicisland.xposed.hooks.ShadeLiveCards.refreshVisibleCards();
        requestRefresh();
    }

    /** True when the island shows a card for this notification and the setting asks to drop the shade row. */
    public boolean hidesOriginal(String notificationKey) {
        IslandView view = placement.view();
        if (view == null || view.isSuppressedNow()) return false;
        return (ModuleSettings.hideProgressOriginals() && sources.progress.isShownOnIsland(notificationKey))
                || (ModuleSettings.hideProgressOriginals() && sources.promoted.isShownOnIsland(notificationKey))
                || (ModuleSettings.hideProgressOriginals() && sources.recorder.isShownOnIsland(notificationKey))
                || sources.rules.isShownOnIsland(notificationKey)
                || (sources.torch.replacesStockNotification() && TorchSource.isStockNotification(notificationKey));
    }

    /** Fed by the notification list hook: progress notifications become cards. */
    public void onNotificationsSnapshot(List<StatusBarNotification> all) {
        onNotificationsSnapshot(all, java.util.Collections.emptyMap());
    }

    /** As above, with each notification's importance (by key) where the system said what it is. */
    public void onNotificationsSnapshot(List<StatusBarNotification> all, java.util.Map<String, Integer> importance) {
        onNotificationsSnapshot(all, importance, java.util.Collections.emptySet());
    }

    /** As above, and the keys Do Not Disturb keeps from popping up: the island does not pop them up either. */
    public void onNotificationsSnapshot(List<StatusBarNotification> all, java.util.Map<String, Integer> importance,
                                        java.util.Set<String> blocked) {
        headsUp.setImportance(importance);
        headsUp.setBlocked(blocked);
        lastNotifications = new ArrayList<>(all);
        List<StatusBarNotification> snapshot = lastNotifications;
        sources.torch.noteStockNotification(snapshot, () -> {
            IslandView torchView = placement.view();
            return torchView != null && torchView.isSuppressedNow();
        });
        List<StatusBarNotification> allowed = new ArrayList<>(all.size());
        for (StatusBarNotification sbn : all) {
            if (sbn != null && ModuleSettings.appAllowed(sbn.getPackageName())) {
                allowed.add(sbn);
            }
        }
        Runnable policies = () -> {
            boolean incomingChanged = sources.incoming.update(snapshot);
            callPopup.setNotifications(snapshot, this::islandTakesCall);
            if (incomingChanged) requestRefresh();
            java.util.Set<String> live = new java.util.HashSet<>();
            for (StatusBarNotification sbn : snapshot) if (sbn != null) live.add(sbn.getKey());
            autoOpenCards.notifications(live);
            headsUp.setSnapshot(snapshot);
        };
        if (Looper.myLooper() == main.getLooper()) policies.run();
        else main.post(policies);
        sources.recorder.update(all); // recording lifecycle is not an ordinary-notification app-filter rule
        sources.promoted.update(snapshot);
        sources.progress.update(allowed);
        sources.rules.update(allowed);
        List<StatusBarNotification> forCodes = new ArrayList<>(snapshot);
        Runnable scan = () -> {
            try {
                headsUp.scanForCodes(forCodes);
                headsUp.scanAll(forCodes);
            } catch (Throwable t) {
                XLog.once("IslandController.showNewCodes", t);
            }
        };
        // the card touches views: only ever from the main thread
        if (Looper.myLooper() == Looper.getMainLooper()) {
            scan.run();
        } else {
            main.post(scan);
        }
        sources.calls.update(all);
    }

    public void setOngoingActivityController(Object controller) {
        placement.setOngoingActivityController(controller);
        requestRefresh();
    }

    public void setCallController(Object controller) {
        sources.oa.callController = controller;
    }

    public void setCastBundle(Object bundle) {
        sources.cast.onBundle(bundle);
        requestRefresh();
    }

    /** Samsung's flashlight controller, which sets and remembers the torch brightness level. */
    public void setFlashlightController(Object controller) {
        sources.torch.setSamsungController(controller);
    }

    public void setCastController(Object controller) {
        sources.cast.castController = controller;
    }

    /** @param state SystemUI StatusBarState: 0 shade, 1 keyguard, 2 locked shade */
    public void setBarState(int state) {
        placement.setBarState(state);
    }

    public void setDozing(boolean value) {
        if (value) recordingInput.setTarget(null);
        placement.setDozing(value);
    }

    /** Early power transition, before keyguard/AOD can cover the exit animation. */
    public void setSleeping(boolean sleeping) {
        if (Looper.myLooper() != main.getLooper()) { main.post(() -> setSleeping(sleeping)); return; }
        if (sleeping) recordingInput.setTarget(null);
        placement.setSleeping(sleeping);
    }

    public void finishSleeping() {
        if (Looper.myLooper() != main.getLooper()) { main.post(this::finishSleeping); return; }
        recordingInput.setTarget(null);
        placement.finishSleeping();
    }

    /** @param state non-zero while the status bar is hidden (full-screen app) */
    public void setStatusBarWindowState(int state) {
        placement.setStatusBarWindowState(state);
    }

    public void setShadeExpansion(float fraction) {
        if (Looper.myLooper() != main.getLooper()) { main.post(() -> setShadeExpansion(fraction)); return; }
        sources.events.setShadeOpen(fraction > SHADE_OPEN_FRACTION);
        IslandView view = placement.view();
        if (view != null) {
            view.setShadeFraction(fraction);
            if (view.shadeNeedsWatching()) shadeWatch.poke();
            // Compact-pill disappearance changes no overlay card coverage. The
            // onIslandFrame coverage token handles real card handoffs, without
            // rebuilding every notification row on each quick-panel open/close.
        }
    }

    /** The launcher asked for the island position (it just started an app-close animation). */
    public void onExitTargetsRequested() {
        placement.pushExitTargets(true);
    }

    // ---- IslandHost ----------------------------------------------------------------------------

    @Override
    public boolean onShadeFade(float alpha, float scale, float px, float py) {
        IslandWindow window = placement.window();
        return window != null && window.setSurfaceFade(alpha, scale, px, py);
    }

    private int shadeCardCoverage;

    @Override
    public void onIslandFrame() {
        placement.onFrame();
        IslandView view = placement.view();
        recordingInput.setTarget(view == null ? null : view.recordingInputTarget());
        int coverage = view == null ? 0 : view.shadeCardCoverageToken();
        if (coverage != shadeCardCoverage) {
            shadeCardCoverage = coverage;
            dev.android.dynamicisland.xposed.hooks.ShadeLiveCards.refreshVisibleCards();
        }
    }

    @Override
    public void onOpenItem(IslandItem item, RectF from) {
        launcher.open(item, from);
    }

    @Override
    public void onItemAction(IslandItem item, IslandItem.Action action) {
        if (action.remoteInputs != null && action.intent != null && startReply(item, action)) {
            return;
        }
        if (action.remoteInputs != null && item.contentIntent != null) {
            launcher.open(item, null); // the reply field could not be shown: open the conversation instead
            return;
        }
        launcher.runAction(action);
    }

    /** Opens the text field for answering the message of {@code item}; false when it cannot be shown. */
    private boolean startReply(IslandItem item, IslandItem.Action action) {
        if (!ReplyInputs.hasFreeForm(action.remoteInputs)) return false;
        IslandWindow window = placement.window();
        if (window == null) {
            return false;
        }
        CharSequence name = item.title == null ? "" : item.title;
        long originalExpiry = item.expiresAtUptime;
        boolean shown = window.showReply(IslandText.get(ctx, "island_reply_to", name),
                IslandText.get(ctx, "island_send"), new IslandWindow.ReplyListener() {
            @Override
            public void onSend(CharSequence text) {
                if (launcher.sendReply(action, text)) endReply(window);
                else window.replyFailed(IslandText.get(ctx, "island_reply_failed"));
            }

            @Override
            public void onDismiss() {
                endReply(window);
            }
        });
        if (shown) {
            // the timers stop while the user types: the card's own countdown and the popup's lifetime
            item.expiresAtUptime = Long.MAX_VALUE / 2;
            placement.view().setHeld(true);
        } else {
            item.expiresAtUptime = originalExpiry;
        }
        return shown;
    }

    private void endReply(IslandWindow window) {
        window.hideReply();
        placement.view().setHeld(false);
        placement.view().collapse();
    }

    @Override
    public void onPeekClosed(String key) {
        IslandWindow window = placement.window();
        if (window != null && window.isReplying()) {
            window.hideReply(); // the card was closed under the reply field (a swipe): the field goes with it
        }
        IslandItem showing = sources.peeks.showing();
        if (showing != null && showing.key.equals(key)) {
            sources.peeks.dismiss(showing);
        }
        requestRefresh();
    }

    @Override
    public void onExpandedChanged(boolean expanded) {
        sources.torch.onControlsExpanded(expanded);
        haptics.tick();
        dev.android.dynamicisland.xposed.hooks.ShadeLiveCards.refreshVisibleCards();
        if (!expanded) requestRefresh();
        IslandWindow window = placement.window();
        if (window != null) {
            window.setWatchOutsideTouch(expanded && !placement.view().isPeekOpen());
        }
        placement.pushExitTargets(false);
    }

    @Override
    public void onCycle(int direction) {
        if (ledger.cycle(direction)) {
            requestRefresh();
        }
    }

    @Override
    public void onShadeDragStart(float downX, float downY, long downTime) {
        shadeDrag.start(downX, downY, downTime);
    }

    @Override
    public void onShadeDragEvent(MotionEvent event) {
        shadeDrag.move(event);
    }

    @Override
    public void onMinimize(IslandItem item) {
        if (ledger.minimize(item)) {
            requestRefresh();
        }
    }

    @Override
    public void onRestore() {
        if (ledger.restore()) {
            requestRefresh();
        }
    }

    @Override
    public boolean hasMinimized() {
        return ledger.hasMinimized();
    }

    @Override
    public void onWindowHeightNeeded(int px) {
        placement.setNeededHeight(px);
    }

    @Override
    public AudioLevels audio() {
        return audio;
    }

    private IslandView placementView() { return placement.view(); }

    @Override public dev.android.dynamicisland.island.feedback.RecorderInput recordingAudio() {
        return recordingInput;
    }

    // ---- IslandWindow.Listener -----------------------------------------------------------------

    @Override
    public void onWindowConfigurationChanged() {
        if (densityRebuildPending) return;
        int dpi = currentDensityDpi();
        if (dpi != builtDensityDpi && dpi > 0) {
            // a switch reports several configurations in a row: wait for it to settle
            densityRebuildPending = true;
            XLog.i("display density " + builtDensityDpi + " -> " + dpi + ", rebuilding the island window");
            main.postDelayed(this::rebuildForDensity, DENSITY_SETTLE_MS);
            return;
        }
        main.post(placement::updateGeometry);
        // the wallpaper colours reach the island as a configuration change: the system accent may have moved
        main.post(() -> {
            if (ModuleSettings.accentSystem() && ModuleSettings.refreshSystemAccent(ctx)) requestRefresh();
        });
    }

    private int currentDensityDpi() {
        IslandWindow window = placement.window();
        return (window != null ? window.view.getResources() : ctx.getResources()).getConfiguration().densityDpi;
    }

    /** Makes the window, its view and every size in them again for the current density. */
    private void rebuildForDensity() {
        densityRebuildPending = false;
        if (disabled) return;
        recordingInput.setTarget(null);
        placement.rebuildForDensity();
        builtDensityDpi = currentDensityDpi();
        IslandView view = placement.view();
        Float shade = dev.android.dynamicisland.xposed.hooks.SystemUiHooks.shadeFraction();
        if (view != null && shade != null) view.setShadeFraction(shade);
        ShadeMediaPlayer.refreshVisiblePlayers();
        dev.android.dynamicisland.xposed.hooks.ShadeLiveCards.refreshVisibleCards(true);
        requestRefresh();
    }

    @Override
    public void onWindowInsetsChanged() {
        placement.updateGeometry();
    }

    // ---- refresh -------------------------------------------------------------------------------

    /** Event log: which items appeared or went away since the last refresh (only changes, so it stays quiet). */
    private void logItemChanges(ItemLedger.Arrangement shape) {
        Map<String, String> now = new LinkedHashMap<>();
        for (IslandItem item : shape.shown) {
            now.put(item.key, item.kind + (item.packageName == null ? "" : " " + item.packageName));
        }
        for (IslandItem item : shape.bubbled) {
            now.put(item.key, item.kind + " minimized" + (item.packageName == null ? "" : " " + item.packageName));
        }
        for (Map.Entry<String, String> e : now.entrySet()) {
            if (!e.getValue().equals(lastItems.get(e.getKey()))) {
                XLog.event((lastItems.containsKey(e.getKey()) ? "item changed " : "item added ") + e.getKey() + " [" + e.getValue() + "]");
            }
        }
        for (Map.Entry<String, String> e : lastItems.entrySet()) {
            if (!now.containsKey(e.getKey())) {
                XLog.event("item removed " + e.getKey() + " [" + e.getValue() + "]");
            }
        }
        lastItems = now;
    }

    /** Rebuilds the item list from all sources and hands it to the view. A failure only skips this refresh. */
    private void refreshNow() {
        try {
            refreshPosted = false;
            if (disabled) return;
            ShadeMediaPlayer.refreshRecordingRows();
            placement.ensureWindow(false);
            IslandView view = placement.view();
            if (view == null) {
                return;
            }
            IslandSources.Gathered gathered = sources.gather();
            if (ModuleSettings.systemPopupStyle()) {
                // Native popup rows take precedence. Samsung's app-owned call mini-window has no heads-up row
                // on some builds; only that case needs the dedicated incoming-call fallback.
                gathered.items.removeIf(item -> item.incomingCall && item.sourceKey != null
                        && dev.android.dynamicisland.xposed.hooks.HeadsUpHooks.nativePopupPending(item.sourceKey));
                sources.peeks.dismiss(sources.peeks.showing());
                gathered.items.removeIf(item -> item.key.startsWith("peek:"));
            }
            long now = SystemClock.uptimeMillis();
            ItemLedger.Arrangement shape = ledger.arrange(gathered.items, gathered.hiddenByForeground, now);
            view.setGlowSession(gathered.glowSession);
            java.util.Set<String> ringing = new java.util.HashSet<>(sources.incoming.activeKeys());
            for (IslandItem item : gathered.items) if (item.incomingCall) ringing.add(item.key);
            incomingBanner.beforeUpdate(view, ringing, shape.shown);
            view.setItems(shape.shown, shape.hint, shape.bubbled);
            if (incomingBanner.show(view, shape.shown)) {
                for (IslandItem item : shape.shown) if (item.incomingCall && view.isShowingCard(item))
                    dev.android.dynamicisland.xposed.hooks.HeadsUpHooks.dismissStock(item.sourceKey);
            }
            callPopup.setNotifications(lastNotifications, this::islandTakesCall);
            if (sourcePeekRequests != null) {
                IslandItem requested = sourcePeekRequests.next(shape.shown, ModuleSettings.autoOpenCards(), now);
                if (requested != null && !view.isExpanded() && view.canPeek()) {
                    long duration = sourcePeekRequests.duration(requested, now);
                    if (duration > 0 && view.peek(requested, duration)) sourcePeekRequests.opened(requested);
                }
            }
            IslandItem nextCard = autoOpenCards.next(shape.shown, ModuleSettings.autoOpenCards(), now);
            if (nextCard != null && !view.isExpanded() && view.canPeek() && view.peek(nextCard, ModuleSettings.autoOpenMs())) autoOpenCards.opened(nextCard);
            logItemChanges(shape);
            Diagnostics.fact("islands", shape.shown.size() + " shown, " + shape.bubbled.size() + " minimized");
            Diagnostics.publish(ctx);
            if (shape.flyIn) {
                view.absorb();
            }
            if (shape.nextDeferredAt != Long.MAX_VALUE) {
                main.postDelayed(this::requestRefresh, Math.max(MIN_DEFERRED_REFRESH_MS, shape.nextDeferredAt - now));
            }
            placement.updateExitPackages(gathered.packages);
            onIslandFrame();
        } catch (Throwable t) {
            refreshPosted = false;
            XLog.once("IslandController.refreshNow", t);
        }
    }
}
