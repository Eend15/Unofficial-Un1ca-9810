# Dynamic resolution default density must not compound on every boot (see fix_screen_ratio_density.py).
# Only relevant when the target enables DYN_RESOLUTION_CONTROL on a donor without it (multi-resolution flags
# are then set in unica/patches/product_feature).
if ! $SOURCE_COMMON_SUPPORT_DYN_RESOLUTION_CONTROL && $TARGET_COMMON_SUPPORT_DYN_RESOLUTION_CONTROL; then
    DECODE_APK "system" "system/framework/services.jar"
    LOG "- Making the dynamic resolution default density idempotent in WindowManagerService"
    python3 "$MODPATH/fix_screen_ratio_density.py" \
        "$(SMALI_PATH "system" "system/framework/services.jar" "smali_classes2/com/android/server/wm/WindowManagerService.smali")" \
        || ABORT "Exynos9810 screen ratio density fix failed"
fi
