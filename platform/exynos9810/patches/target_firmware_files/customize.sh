# The ROM patches read some target values straight from the target firmware's /system
# (floating_feature.xml, cameradata/portrait_data, etc/task_profiles/*_28-30.json). The Android 10 stock 9810 firmware
# keeps floating_feature.xml in /vendor and has no portrait_data or versioned task profiles, so provide the 9810
# versions in the extracted target firmware (runs before unica/patches).
TARGET_FW_DIR="$FW_DIR/$(cut -d "/" -f 1 -s <<< "$TARGET_FIRMWARE")_$(cut -d "/" -f 2 -s <<< "$TARGET_FIRMWARE")"
EVAL "cp -a \"$SRC_DIR/platform/exynos9810/blobs/target_firmware/.\" \"$TARGET_FW_DIR/\"" || exit 1
LOG "- Provided floating_feature.xml and cameradata/portrait_data in the target firmware"

# TARGET_PLATFORM_SDK_VERSION equals the donor's (to skip the pre-API 36 legacy paths), so unica/patches/vintf
# copies the target firmware's framework manifest over the donor one. The Android 10 manifest lacks Android 17
# framework HALs (e.g. AIDL android.frameworks.sensorservice.ISensorManager -> servicemanager rejects it -> system_server
# aborts), so provide the donor's framework manifest there. Its HIDL entries (max-level="8") still cover the 9810
# vendor (target-level 4).
SOURCE_FW_DIR="$FW_DIR/$(cut -d "/" -f 1 -s <<< "$SOURCE_FIRMWARE")_$(cut -d "/" -f 2 -s <<< "$SOURCE_FIRMWARE")"
if ! cmp -s "$SOURCE_FW_DIR/system/system/etc/vintf/manifest.xml" "$TARGET_FW_DIR/system/system/etc/vintf/manifest.xml"; then
    EVAL "cp -a \"$SOURCE_FW_DIR/system/system/etc/vintf/manifest.xml\" \"$TARGET_FW_DIR/system/system/etc/vintf/manifest.xml\"" || exit 1
    LOG "- Provided the donor framework VINTF manifest in the target firmware"
fi

# The Android 10 stock build.prop has no ro.build.version.oneui (One UI 2.5), so upstream checks on the
# target One UI version (unica/patches/legacy: drop Knox Matrix/fabric_crypto below One UI 5.1.1) are skipped.
if ! grep -q "^ro.build.version.oneui=" "$TARGET_FW_DIR/system/system/build.prop"; then
    echo "ro.build.version.oneui=20500" >> "$TARGET_FW_DIR/system/system/build.prop"
    LOG "- Added ro.build.version.oneui=20500 to the target firmware build.prop"
fi
