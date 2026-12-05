LOG_STEP_IN "- Restoring Exynos9810 rear fingerprint enrollment UI"

SOURCE_APK="$SRC_DIR/platform/exynos9810/blobs/device/$TARGET_CODENAME/system/priv-app/BiometricSetting/BiometricSetting.apk"
DEST_APK="$WORK_DIR/system/system/priv-app/BiometricSetting/BiometricSetting.apk"
DECODED_APK="$APKTOOL_DIR/system/priv-app/BiometricSetting/BiometricSetting.apk"

[ -f "$SOURCE_APK" ] || ABORT "Target BiometricSetting.apk not found for $TARGET_CODENAME"
mkdir -p "$(dirname "$DEST_APK")"
cp -f "$SOURCE_APK" "$DEST_APK"
SET_METADATA "system" "system/priv-app/BiometricSetting/BiometricSetting.apk" 0 0 644 "u:object_r:system_file:s0"

# Use the target S9/S9+/Note9 BiometricSetting package, which includes the rear
# sensor enrollment guide animation and the swipe enrollment screens. Prevent
# BUILD_APKS from replacing this compatible target app with the donor's optical
# fingerprint UI build.
case "$DECODED_APK" in
    "$APKTOOL_DIR"/system/priv-app/BiometricSetting/BiometricSetting.apk)
        [ ! -d "$DECODED_APK" ] || rm -rf "$DECODED_APK"
        ;;
    *) ABORT "Refusing unexpected BiometricSetting decode path: $DECODED_APK" ;;
esac

# The One UI 8 credential view uses lockout calls Android 17 removed, so the
# biometric prompt crashed when switching to PIN (for example when changing
# the USB mode with face unlock set up). Decode the target app and redirect them.
"$TOOLS_DIR/bin/apktool" d -r -j 1 -o "$DECODED_APK" "$DEST_APK" || ABORT "Failed to decode BiometricSetting"
python3 "$MODPATH/patch_lockout_compat.py" "$DECODED_APK" "$MODPATH/LockoutCompat.smali" \
    || ABORT "Failed to patch BiometricSetting lockout calls"
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_BIOAUTH_CONFIG_FINGERPRINT_FEATURES" "rear,swipe_enroll"

LOG_STEP_OUT
