package io.mesalabs.unica.camera;

import android.animation.AnimatorListenerAdapter;
import android.util.Log;
import android.view.Gravity;
import android.view.MotionEvent;
import android.view.View;
import android.widget.FrameLayout;
import android.widget.ImageView;
import android.widget.TextView;
import java.lang.ref.WeakReference;
import java.lang.reflect.Field;
import java.lang.reflect.Method;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.WeakHashMap;

/** A genuine One UI 9 Camera quick-setting model/holder, owned and scrolled by RecyclerView. */
public final class ApertureAdapterItems {
    static final String MARKER = "UN1CA_NATIVE_APERTURE_ITEM";
    static final int ITEM_ID = -21838;

    public interface Controller extends View.OnClickListener {
        boolean available();
        void paint(TextView text, View item);
    }

    private static final WeakHashMap<Object, WeakReference<Controller>> owners = new WeakHashMap<>();
    private static final WeakHashMap<View, Saved> customized = new WeakHashMap<>();

    private static final class Saved {
        final WeakReference<Object> holder;
        final FrameLayout.LayoutParams textParams;
        Saved(Object holder, TextView text) {
            this.holder = new WeakReference<>(holder);
            textParams = new FrameLayout.LayoutParams((FrameLayout.LayoutParams) text.getLayoutParams());
        }
    }

    static void set(Object object, String name, Object value) throws Exception {
        for (Class<?> c = object.getClass(); c != null; c = c.getSuperclass()) {
            try {
                Field f = c.getDeclaredField(name);
                f.setAccessible(true);
                f.set(object, value);
                return;
            } catch (NoSuchFieldException ignored) {
            }
        }
        throw new NoSuchFieldException(name);
    }

    static boolean marker(Object item) {
        try { return MARKER.equals(ApertureControl.field(item, "f")); }
        catch (Exception ignored) { return false; }
    }

    static Controller owner(Object adapter) {
        WeakReference<Controller> ref = owners.get(adapter);
        Controller result = ref == null ? null : ref.get();
        return result != null && result.available() ? result : null;
    }

    public static void attach(View root, Controller controller) throws Exception {
        Object adapter = ApertureControl.field(root, "i");
        if (adapter == null) return;
        owners.put(adapter, new WeakReference<>(controller));
        if (refresh(adapter)) notifyLater(root, adapter);
    }

    public static void detach(View root) {
        try {
            Object adapter = ApertureControl.field(root, "i");
            if (adapter == null) return;
            owners.remove(adapter);
            if (refresh(adapter)) notifyLater(root, adapter);
        } catch (Exception e) {
            Log.w("UnicaAperture", "Native item detach", e);
        }
    }

    static void notifyLater(View root, Object adapter) {
        root.post(() -> {
            try { ApertureControl.call(adapter, "notifyDataSetChanged"); }
            catch (Exception e) { Log.w("UnicaAperture", "Native adapter refresh", e); }
        });
    }

    public static boolean refresh(Object adapter) {
        try {
            if (!"MAIN".equals(((Enum<?>) ApertureControl.field(adapter, "b")).name())) return false;
            List<?> original = (List<?>) ApertureControl.field(adapter, "f");
            if (original == null) return false;
            ArrayList<Object> list = new ArrayList<>();
            Object custom = null, motion = null;
            for (Object item : original) {
                if (marker(item)) { custom = item; continue; }
                list.add(item);
                String cmdName = ((Enum<?>) ApertureControl.field(item, "a")).name();
                if ("MOTION_PHOTO_MENU".equals(cmdName) || "MOTION_PHOTO_TOGGLE_MENU".equals(cmdName) || "MOTION_PHOTO_SELECT_MENU".equals(cmdName)) motion = item;
            }
            Controller controller = owner(adapter);
            if (controller != null && motion != null) {
                if (custom == null) {
                    custom = ApertureControl.call(motion, "clone");
                    if (custom == motion) throw new IllegalStateException("Camera item clone failed");
                    Object command = ApertureControl.field(motion, "a");
                    Object sentinel = command.getClass().getField("QUICK_SETTING_INDICATOR_DIVIDER").get(null);
                    set(custom, "a", sentinel);
                    set(custom, "b", null);
                    set(custom, "c", ITEM_ID);
                    set(custom, "d", ITEM_ID);
                    set(custom, "f", MARKER);
                    set(custom, "g", false);
                    set(custom, "h", true);
                    set(custom, "i", false);
                }
                list.add(list.indexOf(motion) + 1, custom);
            }
            boolean same = list.size() == original.size();
            if (same) {
                for (int i = 0; i < list.size(); i++) {
                    if (list.get(i) != original.get(i)) { same = false; break; }
                }
            }
            if (same) return false;
            set(adapter, "f", list);
            Log.i("UnicaAperture", "Native adapter aperture item=" + (controller != null && motion != null) + " count=" + list.size());
            return true;
        } catch (Exception e) {
            Log.w("UnicaAperture", "Native model insertion rejected", e);
            return false;
        }
    }

    public static boolean bind(Object adapter, Object holder, int position) {
        try {
            List<?> list = (List<?>) ApertureControl.field(adapter, "f");
            if (list == null || position < 0 || position >= list.size()) return false;
            Object model = list.get(position);
            View item = (View) ApertureControl.field(holder, "a");
            ImageView image = (ImageView) ApertureControl.field(holder, "b");
            TextView text = (TextView) ApertureControl.field(holder, "c");
            Controller controller = owner(adapter);
            if (marker(model) && controller == null) {
                item.setVisibility(View.GONE);
                return true;
            }
            if (!marker(model)) {
                Saved saved = customized.remove(item);
                if (saved != null) {
                    item.setOnClickListener((View.OnClickListener) holder);
                    item.setOnKeyListener((View.OnKeyListener) holder);
                    item.setOnTouchListener(null);
                    item.setTooltipText(null);
                    item.setStateDescription(null);
                    item.setVisibility(View.VISIBLE);
                    item.setEnabled(true);
                    item.setSelected(false);
                    item.setPressed(false);
                    text.setLayoutParams(saved.textParams);
                    text.setContentDescription(null);
                    text.setVisibility(View.INVISIBLE);
                    image.setPressed(false);
                    image.setDuplicateParentStateEnabled(false);
                    image.setVisibility(View.VISIBLE);
                }
                return false;
            }
            if (!customized.containsKey(item)) customized.put(item, new Saved(holder, text));
            set(holder, "g", model);
            int size = item.getResources().getDimensionPixelSize(
                item.getResources().getIdentifier("quick_setting_item_size", "dimen", item.getContext().getPackageName()));
            FrameLayout.LayoutParams params = new FrameLayout.LayoutParams(size, size, Gravity.CENTER);
            text.setLayoutParams(params);
            text.setGravity(Gravity.CENTER);
            text.setVisibility(View.VISIBLE);
            text.setClickable(false);
            text.setFocusable(false);
            text.setImportantForAccessibility(View.IMPORTANT_FOR_ACCESSIBILITY_NO);
            image.setImageDrawable(null);
            image.setAlpha(1f);
            image.setDuplicateParentStateEnabled(false);
            image.setFocusable(false);
            image.setPressed(false);
            int ripple = item.getResources().getIdentifier("default_ripple_effect", "drawable", item.getContext().getPackageName());
            if (ripple != 0) image.setBackground(item.getContext().getDrawable(ripple));
            View badge = (View) ApertureControl.field(holder, "d");
            if (badge != null) badge.setVisibility(View.INVISIBLE);
            text.bringToFront();
            item.setVisibility(View.VISIBLE);
            item.setClickable(true);
            item.setFocusable(true);
            item.setOnClickListener(controller);
            item.setOnTouchListener((view, event) -> {
                int action = event.getActionMasked();
                if (action == MotionEvent.ACTION_DOWN) image.setPressed(true);
                else if (action == MotionEvent.ACTION_UP || action == MotionEvent.ACTION_CANCEL) image.setPressed(false);
                else if (action == MotionEvent.ACTION_MOVE) image.setPressed(event.getX() >= 0 && event.getX() < view.getWidth() && event.getY() >= 0 && event.getY() < view.getHeight());
                return false;
            });
            controller.paint(text, item);
            int orientation = (Integer) ApertureControl.field(adapter, "h");
            Method m = holder.getClass().getDeclaredMethod("a", int.class);
            m.setAccessible(true);
            m.invoke(holder, orientation);
            return true;
        } catch (Exception e) {
            Log.e("UnicaAperture", "Native aperture binder", e);
            return false;
        }
    }

    public static boolean rotate(Object holder, int orientation) {
        try {
            if (!marker(ApertureControl.field(holder, "g"))) return false;
            View item = (View) ApertureControl.field(holder, "a");
            Class<?> util = Class.forName("ve.b0", true, item.getContext().getClassLoader());
            util.getMethod("M1", View.class, float.class, AnimatorListenerAdapter.class)
                .invoke(null, item, (float) orientation, null);
            return true;
        } catch (Exception e) {
            Log.w("UnicaAperture", "Native item rotation", e);
            return false;
        }
    }

    public static void repaint(Controller controller) {
        for (Map.Entry<View, Saved> entry : new ArrayList<>(customized.entrySet())) {
            try {
                Object holder = entry.getValue().holder.get();
                if (holder == null) { customized.remove(entry.getKey()); continue; }
                Object model = ApertureControl.field(holder, "g");
                if (!marker(model)) continue;
                TextView text = (TextView) ApertureControl.field(holder, "c");
                controller.paint(text, entry.getKey());
            } catch (Exception e) {
                Log.w("UnicaAperture", "Native aperture paint", e);
            }
        }
    }
}
