# Note9 (crownlte) only; starlte and star2lte list this module in skip_modules.
# unica/patches/spen already adds AirCommand and the S Pen apps from b0qxxx;
# this module makes them work on the Note9 under One UI 9. The AirCommand and
# services.jar changes are the patch files under smali/.

SPEN_BLOBS="$SRC_DIR/platform/exynos9810/blobs/device/crownlte/pen"
SPEN_SYS="$WORK_DIR/system/system"

LOG_STEP_IN "- Enabling the Note9 S Pen"

# hasSystemFeature("com.sec.feature.spen_usp") gates the whole S Pen stack.
# The S24 FE system has no declaration; use the stock N960F one (level 40,
# matching SPEN_VERSION=40 in sff.sh) and drop any other level.
for f in "$SPEN_SYS/etc/permissions"/com.sec.feature.spen_usp*.xml; do
    [ -f "$f" ] || continue
    [ "${f##*/}" = "com.sec.feature.spen_usp_level40.xml" ] && continue
    DELETE_FROM_WORK_DIR "system" "system/etc/permissions/${f##*/}"
done
install -D -m 0644 "$MODPATH/com.sec.feature.spen_usp_level40.xml" \
    "$SPEN_SYS/etc/permissions/com.sec.feature.spen_usp_level40.xml"
SET_METADATA "system" "system/etc/permissions/com.sec.feature.spen_usp_level40.xml" 0 0 644 "u:object_r:system_file:s0"

# unica/patches/spen copies b0qxxx's libandroid_runtime.so, which is built for
# Android 16. Its JNI registrations do not match the Android 17 framework, so
# keep the donor's own runtime. Zygote cannot start with the Android 16 one, so
# a missing donor file must stop the build instead of being skipped. The firmware
# folder is MODEL_CSC (SOURCE_FIRMWARE also carries an IMEI part).
SOURCE_FW_PATH="$FW_DIR/$(cut -d "/" -f 1 -s <<< "$SOURCE_FIRMWARE")_$(cut -d "/" -f 2 -s <<< "$SOURCE_FIRMWARE")"
[ -f "$SOURCE_FW_PATH/system/system/lib64/libandroid_runtime.so" ] \
    || ABORT "Missing the donor libandroid_runtime.so in $SOURCE_FW_PATH"
for LIB in lib lib64; do
    if [ -f "$SOURCE_FW_PATH/system/system/$LIB/libandroid_runtime.so" ]; then
        ADD_TO_WORK_DIR "$SOURCE_FIRMWARE" "system" "system/$LIB/libandroid_runtime.so" 0 0 644 "u:object_r:system_lib_file:s0"
        cmp -s "$SOURCE_FW_PATH/system/system/$LIB/libandroid_runtime.so" "$SPEN_SYS/$LIB/libandroid_runtime.so" \
            || ABORT "system/$LIB/libandroid_runtime.so is not the donor's"
    elif [ -f "$SPEN_SYS/$LIB/libandroid_runtime.so" ]; then
        # The donor has no 32-bit framework: drop the Android 16 leftover.
        DELETE_FROM_WORK_DIR "system" "system/$LIB/libandroid_runtime.so"
    fi
done
unset SOURCE_FW_PATH

# FactoryAirCommandManager carries the silo insert/eject events. It runs as
# android.uid.system, so it must be signed with the ROM platform key or
# PackageManager rejects it.
FACM_SRC="$SPEN_BLOBS/app/FactoryAirCommandManager/FactoryAirCommandManager.apk"
[ -f "$FACM_SRC" ] || ABORT "Missing $FACM_SRC"
CERT_PREFIX="aosp"
$ROM_IS_OFFICIAL && CERT_PREFIX="unica"
mkdir -p "$SPEN_SYS/app/FactoryAirCommandManager"
signapk "$SRC_DIR/security/${CERT_PREFIX}_platform.x509.pem" "$SRC_DIR/security/${CERT_PREFIX}_platform.pk8" \
    "$FACM_SRC" "$SPEN_SYS/app/FactoryAirCommandManager/FactoryAirCommandManager.apk" \
    || ABORT "Failed to sign FactoryAirCommandManager"
SET_METADATA "system" "system/app/FactoryAirCommandManager" 0 0 755 "u:object_r:system_file:s0"
SET_METADATA "system" "system/app/FactoryAirCommandManager/FactoryAirCommandManager.apk" 0 0 644 "u:object_r:system_file:s0"
unset CERT_PREFIX FACM_SRC

# AirCommand opens Samsung Notes for Create note and screen-off memo; the
# S24 FE system has no Notes. Stage the Samsung-signed Galaxy Store build
# with its native libraries next to it.
NOTES_SRC="$SPEN_BLOBS/notes/SamsungNotes-4.4.45.37.apk"
[ -f "$NOTES_SRC" ] || ABORT "Missing ${NOTES_SRC//$SRC_DIR\//}; Create note and screen-off memo need it"
install -D -m 0644 "$NOTES_SRC" "$SPEN_SYS/app/SamsungNotes/SamsungNotes.apk"
python3 "$MODPATH/stage_notes_native.py" --apk "$NOTES_SRC" \
    --output "$SPEN_SYS/app/SamsungNotes/lib/arm64" || ABORT "Failed to stage Samsung Notes libraries"
SET_METADATA "system" "system/app/SamsungNotes" 0 0 755 "u:object_r:system_file:s0"
SET_METADATA "system" "system/app/SamsungNotes/SamsungNotes.apk" 0 0 644 "u:object_r:system_file:s0"
SET_METADATA "system" "system/app/SamsungNotes/lib" 0 0 755 "u:object_r:system_file:s0"
SET_METADATA "system" "system/app/SamsungNotes/lib/arm64" 0 0 755 "u:object_r:system_file:s0"
for f in "$SPEN_SYS/app/SamsungNotes/lib/arm64/"*.so; do
    SET_METADATA "system" "system/app/SamsungNotes/lib/arm64/${f##*/}" 0 0 644 "u:object_r:system_file:s0"
done
unset NOTES_SRC

# Screen write (SmartCapture) bundles its own S Pen engine with front-buffer
# rendering, which shows ink only on pen-up here. An app-local copy with it
# off is loaded before the one inside the APK.
SC_APK="$SPEN_SYS/app/SmartCapture/SmartCapture.apk"
if [ -f "$SC_APK" ]; then
    python3 "$MODPATH/spen_engine_fbr.py" --apk "$SC_APK" --output "${SC_APK%/*}/lib/arm64" \
        || ABORT "Failed to stage the SmartCapture S Pen engine"
    SET_METADATA "system" "system/app/SmartCapture/lib" 0 0 755 "u:object_r:system_file:s0"
    SET_METADATA "system" "system/app/SmartCapture/lib/arm64" 0 0 755 "u:object_r:system_file:s0"
    SET_METADATA "system" "system/app/SmartCapture/lib/arm64/libSPenEngine.so" 0 0 644 "u:object_r:system_file:s0"
fi
unset SC_APK

# Check the staged result: files, the single USP40 declaration, floating
# features, AirCommand Bluetooth grants, ro.smps.enable on system and the
# vendor init ownership of the Wacom BLE charging node.
python3 "$MODPATH/verify_payload.py" "$WORK_DIR" || ABORT "Note9 S Pen payload is incomplete"

unset SPEN_BLOBS SPEN_SYS
LOG_STEP_OUT
