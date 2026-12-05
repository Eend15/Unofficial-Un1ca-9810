#!/usr/bin/env python3
"""Weave the built-in Dynamic Island call-sites into a decoded One UI 9 SystemUI.

The island runs inside SystemUI without any hooking framework: every SystemUI
method it observes is renamed to unica_di_<sha256(signature)> and replaced by a
wrapper that dispatches through io.mesalabs.unica.dynamicisland.Bootstrap. The
companion's NativeRuntime then calls the renamed original around its callbacks.
Observed constructors report the finished object through ConstructorCalls, which
also lists every woven constructor for the runtime.

Targets are matched by class and method name, so the weave follows signature
changes between SystemUI builds. Missing targets are reported and skipped; the
island disables only the feature that needed them. Running it again is a no-op.

Usage: weave.py <decoded-SystemUI-dir> <bootstrap-smali-dir>
"""
import hashlib
import re
import shutil
import sys
from pathlib import Path

BRIDGE = "Lio/mesalabs/unica/dynamicisland/Bootstrap;"
CALLS = "Lio/mesalabs/unica/dynamicisland/ConstructorCalls;"
APP = "com/android/systemui/application/impl/SystemUIApplicationImpl.smali"
BOOT_CALL = f"    invoke-static {{p0}}, {BRIDGE}->start(Landroid/app/Application;)V\n\n"

# SystemUI members the island observes, by class and method name.
METHODS = {
    "com.android.keyguard.KeyguardUpdateMonitor": [
        "handleStartedGoingToSleep", "handleStartedWakingUp", "handleFinishedGoingToSleep",
        "dispatchStartedWakingUp", "onFaceAuthenticated", "onFingerprintAuthenticated"],
    "com.android.systemui.edgelighting.EdgeLightingService": ["onCreate", "onDestroy"],
    "com.android.systemui.edgelighting.SystemUIConditionListenerService$1": ["isRowPinned"],
    "com.android.systemui.edgelighting.scheduler.EdgeLightingScheduler": ["-$$Nest$mstartNotiEffect"],
    "com.android.systemui.log.QuickPanelLoggerHelper$PanelStateLogger": ["log"],
    "com.android.systemui.media.QSMediaCornerRoundedView": [
        "dispatchDraw", "dispatchTouchEvent", "onMeasure"],
    "com.android.systemui.media.SecMediaControlPanel": ["bind"],
    "com.android.systemui.plugins.statusbar.StatusBarStateController$StateListener": [
        "onDozingChanged", "onStateChanged"],
    "com.android.systemui.qs.SecQSPanelResourcePicker": ["getPanelWidth"],
    "com.android.systemui.qs.animator.QSAnimView": ["nowWithDebugCallers"],
    "com.android.systemui.qs.panelresource.SecQSPanelResourceNormalPicker": [
        "getPanelWidth", "getMediaPlayerExpandHeight"],
    "com.android.systemui.qs.panelresource.SecQSPanelResourceWalletPicker": ["getMediaPlayerExpandHeight"],
    "com.android.systemui.shade.ShadeExpansionStateManager": ["addExpansionListener"],
    "com.android.systemui.shared.system.TaskStackChangeListeners$Impl": [
        "onTaskStackChanged", "onTaskMovedToFront", "onTaskFocusChanged", "onActivityPinned",
        "onActivityUnpinned"],
    "com.android.systemui.statusbar.StatusBarStateControllerImpl": ["addCallback"],
    "com.android.systemui.statusbar.events.SystemStatusAnimationSchedulerImpl": ["onStatusEvent"],
    "com.android.systemui.statusbar.notification.collection.NotificationEntry": ["getKey"],
    "com.android.systemui.statusbar.notification.collection.ShadeListBuilder": [
        "applyFilters", "filterNotifs"],
    "com.android.systemui.statusbar.notification.headsup.HeadsUpManagerImpl": [
        "addListener", "removeNotification", "setEntryPinned", "shouldHeadsUpBecomePinned",
        "updateNotificationInternal"],
    "com.android.systemui.statusbar.notification.interruption.EdgeLightingSuppressor": ["shouldSuppress"],
    "com.android.systemui.statusbar.notification.interruption.VisualInterruptionDecisionProviderImpl": [
        "makeAndLogHeadsUpDecision", "makeUnloggedHeadsUpDecision"],
    "com.android.systemui.statusbar.notification.row.ActivatableNotificationView": [
        "applyGradientBackground", "dispatchDraw", "dispatchTouchEvent", "initBackground", "updateBackground",
        "initBlurBackground", "keepLandBlurClipInfo", "isMediaNotification", "isBlurBackground"],
    "com.android.systemui.statusbar.notification.row.ExpandableNotificationRow": [
        "isActionButtonLongClick", "doLongClickCallback", "getCustomClipPath"],
    "com.android.systemui.statusbar.notification.row.ExpandableOutlineView": ["getCustomClipPath"],
    "com.android.systemui.statusbar.notification.row.NotificationBackgroundView": [
        "setCustomBackground", "setTint"],
    "com.android.systemui.statusbar.notification.row.NotificationContentView": [
        "dispatchDraw", "dispatchTouchEvent", "getMinHeight", "onMeasure", "selectLayout",
        "setContractedChild", "setExpandedChild", "setHeadsUpChild", "updateExpandButtons",
        "onAttachedToWindow", "onDetachedFromWindow"],
    "com.android.systemui.statusbar.notification.row.NotificationRowContentBinderImpl$AsyncInflationTask": [
        "onAsyncInflationFinished"],
    "com.android.systemui.statusbar.notification.row.NotificationRowContentBinderImpl$Companion": [
        "access$apply"],
    "com.android.systemui.statusbar.notification.row.wrapper.NotificationViewWrapper": ["needsInversion"],
    "com.android.systemui.statusbar.phone.BiometricUnlockController": ["onBiometricAuthenticated"],
    "com.android.systemui.statusbar.phone.PhoneStatusBarViewController": ["onViewAttached", "onViewDetached"],
    "com.android.systemui.statusbar.phone.fragment.CollapsedStatusBarFragment": [
        "animateShow", "onDozingChanged", "onStateChanged"],
    "com.android.systemui.statusbar.phone.ongoingactivity.ChipAnimationController": [
        "animateChipShow", "clockViewNudgeAnimation", "showView", "handleOnGoingActivityChipAnimation",
        "handleOnGoingCallChipAnimation"],
    "com.android.systemui.statusbar.phone.ongoingactivity.OngoingActivityController": [
        "add$1", "killGhost", "remove", "shouldVisible", "update$1$1", "update", "updateMediaChipData",
        "updateParentViewVisibility", "isChipExpandCondition", "sendChipInfoForAppExitAnimation",
        "onAsyncInflationFinished", "OaDataListChanged", "removeOngoingActivityData"],
    "com.android.systemui.statusbar.phone.ongoingactivity.OngoingActivityDataHelper": [
        "notifyRankingStateChanged", "notifyRemoveItemNowbarObservers", "notifyUpdateItemNowbarObservers",
        "onAsyncInflationFinished", "removeOngoingActivityByKey", "setBaseActivityComponentName",
        "updateOngoingList"],
    "com.android.systemui.statusbar.phone.ongoingcall.OngoingCallController": [
        "addCallback", "removeChipInfo", "sendStateChangeEvent", "updateChip"],
    "com.android.systemui.statusbar.phone.ongoingcall.SamsungOngoingCallController": [
        "removeChipInfo", "sendStateChangeEvent", "updateChip"],
    "com.android.systemui.statusbar.pipeline.shared.domain.interactor.SamsungHomeStatusBarInteractor$shouldHideStatusBarForChargingVI$2": [
        "invoke", "invokeSuspend"],
    "com.android.systemui.statusbar.pipeline.shared.ui.binder.HomeStatusBarViewBinderImpl": [
        "bind", "adjustVisibility"],
    "com.android.systemui.statusbar.policy.SecFlashlightControllerImpl": ["setFlashlightLevel"],
    "com.android.wm.shell.common.TaskStackListenerImpl": [
        "onActivityPinned", "onActivityUnpinned", "onTaskStackChanged", "onTaskMovedToFront"],
    "com.android.wm.shell.windowdecor.viewholder.AppHandleViewHolder$createStatusBarInputLayer$2": [
        "onTouch"],
    "com.android.wm.shell.windowdecor.viewholder.MultiTaskingHandleViewHolder$createStatusBarInputLayer$2": [
        "onTouch"],
    "com.android.wm.shell.windowdecor.viewholder.MultiTaskingHandleViewHolder$createStatusBarInputLayer$4": [
        "onTouch"],
    "noticolorpicker.NotificationColorPicker": ["getColorCurvePreset"],
}
# Classes whose finished instances the island captures.
CONSTRUCTORS = [
    "com.android.systemui.shade.ShadeExpansionStateManager",
    "com.android.systemui.statusbar.StatusBarStateControllerImpl",
    "com.android.systemui.statusbar.phone.ongoingactivity.OngoingActivityController",
    "com.android.systemui.statusbar.phone.ongoingcall.OngoingCallController",
    "com.android.systemui.statusbar.phone.ongoingcall.SamsungOngoingCallController",
    "com.android.systemui.statusbar.phone.ongoingcast.SamsungOngoingCastController",
    "com.android.systemui.statusbar.phone.ongoingcast.SamsungOngoingCastViewModel$SamsungCastChipBundle",
    "com.android.systemui.statusbar.policy.SecFlashlightControllerImpl",
    "com.android.systemui.statusbar.window.StatusBarWindowStateController",
]

METHOD = re.compile(r"(?ms)^\.method (?P<flags>[^\n]*?) ?(?P<sig>[^\s(]+\([^\n]*)\n(?P<body>.*?)^\.end method")
BOX = {"Z": ("Boolean", "booleanValue"), "B": ("Byte", "byteValue"), "C": ("Character", "charValue"),
       "S": ("Short", "shortValue"), "I": ("Integer", "intValue"), "J": ("Long", "longValue"),
       "F": ("Float", "floatValue"), "D": ("Double", "doubleValue")}
# Opcodes whose first register is only read.
READS_FIRST = re.compile(r"^\s*(invoke-|iput|sput|aput|if-|return|throw|monitor-|fill-array-data|"
                         r"filled-new-array|packed-switch|sparse-switch|check-cast|instance-of v)")


def identity(sig):
    return "unica_di_" + hashlib.sha256(sig.encode()).hexdigest()[:16]


def types(desc):
    return re.findall(r"\[*L[^;]+;|\[*[ZBCSIJFD]", desc)


def words(t):
    return 2 if t in ("J", "D") else 1


def wrapper_body(owner, sig, static):
    params = types(sig[sig.index("(") + 1:sig.index(")")])
    ret = sig.split(")", 1)[1]
    code = ["    .locals 6", f"    const v4, {len(params)}", "    new-array v3, v4, [Ljava/lang/Object;"]
    reg = 0 if static else 1
    for i, t in enumerate(params):
        if t in BOX:
            code += [f"    invoke-static/range {{p{reg} .. p{reg + words(t) - 1}}}, "
                     f"Ljava/lang/{BOX[t][0]};->valueOf({t})Ljava/lang/{BOX[t][0]};",
                     "    move-result-object v5"]
        else:
            code.append(f"    move-object/from16 v5, p{reg}")
        code += [f"    const v4, {i}", "    aput-object v5, v3, v4"]
        reg += words(t)
    code += ["    const/4 v0, 0x0" if static else "    move-object/from16 v0, p0",
             f"    const-class v1, {owner}", f'    const-string v2, "{sig}"',
             f"    invoke-static {{v0, v1, v2, v3}}, {BRIDGE}->invoke(Ljava/lang/Object;Ljava/lang/Class;"
             "Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/Object;"]
    if ret == "V":
        code.append("    return-void")
    elif ret in BOX:
        cls, unbox = BOX[ret]
        wide = words(ret) == 2
        code += ["    move-result-object v0", f"    check-cast v0, Ljava/lang/{cls};",
                 f"    invoke-virtual {{v0}}, Ljava/lang/{cls};->{unbox}(){ret}",
                 "    move-result-wide v0" if wide else "    move-result v0",
                 "    return-wide v0" if wide else "    return v0"]
    else:
        code += ["    move-result-object v0", f"    check-cast v0, {ret}", "    return-object v0"]
    return "\n".join(code)


def weave_methods(text, owner, names, report):
    existing = {m.group("sig") for m in METHOD.finditer(text)}
    found = set()

    def edit(m):
        flags, sig, body = m.group("flags", "sig", "body")
        name = sig.split("(")[0]
        if name not in names:
            return m.group(0)
        found.add(name)
        if {"abstract", "native", "constructor"} & set(flags.split()):
            return m.group(0)
        renamed = identity(sig) + sig[len(name):]
        if renamed in existing:  # already woven
            if BRIDGE + "->invoke" not in body:
                raise RuntimeError(f"Unexpected body for woven {owner}->{sig}")
            return m.group(0)
        annotations = "\n".join(re.findall(r"(?ms)^    \.annotation .*?^    \.end annotation", body))
        report.append(f"{owner}->{sig}")
        wrapper = (f".method {flags} {sig}\n{wrapper_body(owner, sig, 'static' in flags.split())}\n"
                   f"{annotations}\n.end method")
        return f".method {flags} {renamed}\n{body}.end method\n\n{wrapper}"

    text = METHOD.sub(edit, text)
    return text, sorted(set(names) - found)


def ctor_sites(text, owner, cls):
    """Insert the ConstructorCalls observer before each return of every constructor."""
    sites = []

    def edit(m):
        flags, sig, body = m.group("flags", "sig", "body")
        if "constructor" not in flags.split() or not sig.startswith("<init>(") or "static" in flags.split():
            return m.group(0)
        call_id = identity(cls + "#" + sig)
        call = f"    invoke-static/range {{p0 .. p0}}, {CALLS}->{call_id}({owner})V\n"
        sites.append((call_id, sig))
        if call in body:
            return m.group(0)
        for line in body.splitlines():
            parts = line.strip().split(None, 1)
            if parts and parts[0][:1] in (".", ":", "#"):
                continue
            if len(parts) == 2 and re.match(r"p0\b", parts[1]) and not READS_FIRST.match(line):
                raise RuntimeError(f"{owner}-><init> reuses p0; cannot observe it safely: {line.strip()}")
        new_body = re.sub(r"(?m)^(\s*)return-void$", lambda r: call + r.group(0), body)
        return f".method {flags} {sig}\n{new_body}.end method"

    return METHOD.sub(edit, text), sites


def calls_class(sites):
    out = [f".class public final {CALLS}", ".super Ljava/lang/Object;", ""]
    for cls, owner, call_id, sig in sites:
        out += [f".method public static {call_id}({owner})V", "    .locals 4",
                "    const/4 v3, 0x0", "    new-array v3, v3, [Ljava/lang/Object;",
                "    move-object/from16 v0, p0", f"    const-class v1, {owner}", f'    const-string v2, "{sig}"',
                f"    invoke-static {{v0, v1, v2, v3}}, {BRIDGE}->constructed(Ljava/lang/Object;Ljava/lang/Class;"
                "Ljava/lang/String;[Ljava/lang/Object;)V", "    return-void", ".end method", ""]
    out += [".method public static sites()[Ljava/lang/String;", "    .locals 3",
            f"    const v0, {len(sites)}", "    new-array v0, v0, [Ljava/lang/String;"]
    for i, (cls, _, _, sig) in enumerate(sites):
        out += [f'    const-string v1, "{cls}#{sig}"', f"    const v2, {i}", "    aput-object v1, v0, v2"]
    out += ["    return-object v0", ".end method", ""]
    return "\n".join(out)


def find_class(root, cls):
    found = list(root.glob("smali*/" + cls.replace(".", "/") + ".smali"))
    if len(found) > 1:
        raise RuntimeError("Duplicate SystemUI class " + cls)
    return found[0] if found else None


def main(root, assets):
    if not (root / "apktool.yml").is_file():
        raise RuntimeError(f"Not a decoded APK: {root}")
    app = list(root.glob("smali*/" + APP))
    if len(app) != 1:
        raise RuntimeError("SystemUIApplicationImpl not found")
    bootstrap = sorted(Path(assets).glob("Bootstrap*.smali"))
    if not any(p.name == "Bootstrap.smali" for p in bootstrap):
        raise RuntimeError("Bootstrap smali missing")

    changed, woven, missing, ctors = {}, [], [], []
    for cls in sorted(set(METHODS) | set(CONSTRUCTORS)):
        path = find_class(root, cls)
        if path is None:
            missing.append(cls)
            continue
        owner = "L" + cls.replace(".", "/") + ";"
        text = path.read_text(encoding="utf-8")
        if cls in METHODS:
            text, absent = weave_methods(text, owner, METHODS[cls], woven)
            missing += [f"{cls}#{n}" for n in absent]
        if cls in CONSTRUCTORS:
            text, sites = ctor_sites(text, owner, cls)
            if not sites:
                missing.append(cls + "#<init>")
            ctors += [(cls, owner, call_id, sig) for call_id, sig in sites]
        changed[path] = text

    app_text = app[0].read_text(encoding="utf-8")
    if BOOT_CALL not in app_text:
        anchor = ".method public final onCreate()V\n    .locals 7\n\n"
        if app_text.count(anchor) != 1:
            raise RuntimeError("SystemUIApplicationImpl.onCreate changed")
        app_text = app_text.replace(anchor, anchor + BOOT_CALL)
    changed[app[0]] = app_text

    # All checks passed; write everything.
    for path, text in changed.items():
        path.write_text(text, encoding="utf-8")

    # The renamed originals add a method each; SystemUI's dex files are already
    # close to the 64K reference limit. Keep the woven classes and the island
    # classes in a dex of their own.
    own = [p.parents[4] for p in root.glob("smali*/io/mesalabs/unica/dynamicisland/Bootstrap.smali")]
    if own:
        dex = own[0]
    else:
        numbers = [int(d.name[len("smali_classes"):]) for d in root.glob("smali_classes*") if d.is_dir()]
        dex = root / f"smali_classes{max(numbers + [1]) + 1}"
    for path in changed:
        if path == app[0] or dex in path.parents:
            continue
        target = dex.joinpath(*path.relative_to(root).parts[1:])
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.move(str(path), str(target))
    for old in root.glob("smali*/io/mesalabs/unica/dynamicisland"):
        shutil.rmtree(old)
    dest = dex / "io/mesalabs/unica/dynamicisland"
    dest.mkdir(parents=True)
    for src in bootstrap:
        shutil.copyfile(src, dest / src.name)
    (dest / "ConstructorCalls.smali").write_text(calls_class(ctors), encoding="utf-8")

    print(f"Dynamic Island: {len(woven)} call-sites woven, {len(ctors)} constructors observed")
    if missing:
        print("Dynamic Island: not in this SystemUI (feature skipped): " + ", ".join(missing))


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    try:
        main(Path(sys.argv[1]), Path(sys.argv[2]))
    except (OSError, RuntimeError) as exc:
        sys.exit(f"Dynamic Island weave failed: {exc}")
