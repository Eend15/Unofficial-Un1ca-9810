# Android 17 libui dropped gralloc2, but the Exynos9810 Mali vendor only provides mapper 2.x.
# Without it SurfaceFlinger/cameraserver/media.swcodec abort with "gralloc-mapper is missing".
# libui.so is an Android 16 gralloc2-capable build, libui_shim.so (source: gralloc2/libui_shim.S) adds
# the libui symbols Android 17 added. Both from OneROM by DaDevMikey (GPL-3.0,
# target/beyond2lte/patches/product_abilist/gralloc2).
ADD_TO_WORK_DIR "$MODPATH/gralloc2" "system" "system/lib64/libui.so" 0 0 644 "u:object_r:system_lib_file:s0"
ADD_TO_WORK_DIR "$MODPATH/gralloc2" "system" "system/lib64/libui_shim.so" 0 0 644 "u:object_r:system_lib_file:s0"

# Android 17 Bitmap_writeToParcel seals immutable memfd blobs with F_SEAL_SHRINK|F_SEAL_GROW|F_SEAL_FUTURE_WRITE (0x16).
# Linux 4.9 predates F_SEAL_FUTURE_WRITE (5.1+), so fcntl(F_ADD_SEALS) returns EINVAL and breaks hardware screenshots
# and all cross-process immutable Bitmap parceling ("Could not copy bitmap to parcel blob.").
# Patch mov w8, #0x16 -> mov w8, #0x6 (F_SEAL_SHRINK|F_SEAL_GROW).
HEX_PATCH "$WORK_DIR/system/system/lib64/libhwui.so" \
    "7f030072c8028052c900805221818052" \
    "7f030072c8008052c900805221818052"

# Exynos9810 60Hz SurfaceFlinger & ART smoothness tuning (non-placebo):
# - Non-zero VSync phase offsets + latch_unsignaled prevent 1ms late fences from dropping to 30fps during One UI blur.
# - Prime Skia RenderEngine shader cache at boot and disable background perfmond Perfetto overhead.
# - Use 6 dex2oat threads so background AOT compilation (speed-profile) completes faster.
SET_PROP "system" "debug.sf.latch_unsignaled" "1"
SET_PROP "system" "debug.sf.auto_latch_unsignaled" "false"
SET_PROP "system" "ro.surface_flinger.vsync_event_phase_offset_ns" "2000000"
SET_PROP "system" "ro.surface_flinger.vsync_sf_event_phase_offset_ns" "6000000"
SET_PROP "system" "ro.surface_flinger.set_idle_timer_ms" "0"
SET_PROP "system" "ro.surface_flinger.set_touch_timer_ms" "0"
SET_PROP "system" "service.sf.prime_shader_cache" "1"
SET_PROP "system" "dalvik.vm.dex2oat-threads" "6"
SET_PROP "system" "debug.perfmond.default.perfetto" "0"
