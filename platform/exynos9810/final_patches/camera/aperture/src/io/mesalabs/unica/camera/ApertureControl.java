package io.mesalabs.unica.camera;

import android.content.Context;
import android.hardware.camera2.CameraCharacteristics;
import android.hardware.camera2.CameraManager;
import android.util.Log;
import java.lang.reflect.Field;
import java.lang.reflect.Method;

/** Reflection and capability helpers for Exynos9810 physical dual-aperture control on One UI 9. */
public final class ApertureControl {
    static final String TAG = "UnicaAperture";

    static Object field(Object object, String name) throws Exception {
        for (Class<?> c = object.getClass(); c != null; c = c.getSuperclass()) {
            try {
                Field f = c.getDeclaredField(name);
                f.setAccessible(true);
                return f.get(object);
            } catch (NoSuchFieldException ignored) {
            }
        }
        throw new NoSuchFieldException(name + " on " + object.getClass().getName());
    }

    static Object call(Object object, String name) throws Exception {
        for (Class<?> c = object.getClass(); c != null; c = c.getSuperclass()) {
            try {
                Method m = c.getDeclaredMethod(name);
                m.setAccessible(true);
                return m.invoke(object);
            } catch (NoSuchMethodException ignored) {
            }
        }
        throw new NoSuchMethodException(name + " on " + object.getClass().getName());
    }

    static boolean dualAperture(Context context, Object maker) {
        try {
            Object device = field(maker, "mCamDevice");
            if (device == null) return false;
            String id = (String) call(device, "p");
            CameraManager manager = context.getSystemService(CameraManager.class);
            if (manager == null || id == null) return false;
            CameraCharacteristics c = manager.getCameraCharacteristics(id);
            Integer facing = c.get(CameraCharacteristics.LENS_FACING);
            if (facing == null || facing != CameraCharacteristics.LENS_FACING_BACK) return false;
            float[] apertures = c.get(CameraCharacteristics.LENS_INFO_AVAILABLE_APERTURES);
            if (apertures == null || apertures.length < 2) return false;
            boolean has15 = false, has24 = false;
            for (float a : apertures) {
                if (Math.abs(a - 1.5f) < 0.05f) has15 = true;
                if (Math.abs(a - 2.4f) < 0.05f) has24 = true;
            }
            return has15 && has24;
        } catch (Exception e) {
            Log.w(TAG, "Dual aperture capability check failed", e);
            return false;
        }
    }
}
