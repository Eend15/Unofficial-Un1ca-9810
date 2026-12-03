# Stock Galaxy S9/S9+/Note9 iris scanner & Intelligent Scan on One UI 9 / Android 17.
[[ "$TARGET_CODENAME" =~ ^(starlte|star2lte|crownlte)$ ]] || return 0

TARGET_FW="$(cut -d "/" -f 1 -s <<< "$TARGET_FIRMWARE")_$(cut -d "/" -f 2 -s <<< "$TARGET_FIRMWARE")"
STOCK_SYS="$FW_DIR/$TARGET_FW/system/system"
SYS="$WORK_DIR/system/system"

for F in ffffffff000000000000000000000047.tlbin ffffffffd0000000000000000000001a.tlbin; do
    [ -s "$WORK_DIR/vendor/app/mcRegistry/$F" ] || ABORT "Iris TEE trustlet missing from vendor: $F"
done

LOG_STEP_IN "- Adding Galaxy S9/S9+/Note9 Iris Scanner & Intelligent Scan"

# Enable RGB color front-camera preview & normal 2-circle overlay (instead of monochrome IR + robotic HUD mask)
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_CAMERA_CONFIG_IRIS_OPERATION" "RGB"

for REL in lib64/hw/iris.default.so lib64/libIrisTlc.so lib64/libIrisLibrary_preview.so \
        lib64/libIrisSensorListener.so framework/semcamera.jar \
        etc/permissions/irisservice.xml etc/permissions/semcamera.xml \
        etc/permissions/privapp-permissions-com.samsung.android.server.iris.xml \
        priv-app/SecIrisService/SecIrisService.apk; do
    [ -s "$STOCK_SYS/$REL" ] || ABORT "Stock iris file missing from $TARGET_FW: $REL"
    mkdir -p "$SYS/$(dirname "$REL")"
    cp -f "$STOCK_SYS/$REL" "$SYS/$REL"
done

python3 "$MODPATH/native/apply_byte_patch.py" "$MODPATH/native/irisd.patch.json" \
    "$STOCK_SYS/bin/irisd" "$SYS/bin/irisd" || ABORT "irisd byte patch failed"
python3 "$MODPATH/native/apply_byte_patch.py" "$MODPATH/native/libIrisService.patch.json" \
    "$STOCK_SYS/lib64/libIrisService.so" "$SYS/lib64/libIrisService.so" || ABORT "libIrisService byte patch failed"
cp -f "$MODPATH/native/libiris_a10_shim.so" "$SYS/lib64/libiris_a10_shim.so"

mkdir -p "$SYS/etc/init" "$SYS/etc/sysconfig"
cp -f "$MODPATH/native/irisd.rc" "$SYS/etc/init/irisd.rc"
cat > "$SYS/etc/sysconfig/un1ca_iris.xml" << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<config>
    <allow-in-power-save package="com.samsung.android.server.iris" />
    <allow-in-data-usage-save package="com.samsung.android.server.iris" />
    <allowed-system-preload package="com.samsung.android.server.iris" />
    <allowed-system-preload package="com.samsung.android.irissettings" />
</config>
EOF

# Lower Iris IR camera (cam_id=90) resource_cost 51 -> 49 so Front (51) + Iris IR (49) = 100 <= 100
# for simultaneous Intelligent Scan (Face + Iris).
for CAMLIB in "$WORK_DIR/vendor/lib/libexynoscamera3.so" "$WORK_DIR/vendor/lib64/libexynoscamera3.so"; do
    if [ -f "$CAMLIB" ]; then
        python3 - "$CAMLIB" << 'PY' || ABORT "cam_id=90 resource_cost patch failed"
import pathlib, sys
old = bytes.fromhex("5a000000010000000e01000033000000")
new = bytes.fromhex("5a000000010000000e01000031000000")
p = pathlib.Path(sys.argv[1])
d = p.read_bytes()
if old in d:
    assert d.count(old) == 1
    p.write_bytes(d.replace(old, new, 1))
PY
    fi
done

if [ -d "$SYS/system_ext/etc/selinux" ]; then
    python3 "$MODPATH/sepolicy/patch_sepolicy.py" "$SYS/system_ext/etc/selinux" || ABORT "iris SELinux patch failed"
fi

SET_METADATA "system" "system/bin/irisd" 0 2000 755 "u:object_r:irisd_exec:s0"
# The donor has no /system/lib64/hw, so the folder needs its own entry.
SET_METADATA "system" "system/lib64/hw" 0 0 755 "u:object_r:system_lib_file:s0"
for REL in lib64/hw/iris.default.so lib64/libIrisTlc.so lib64/libIrisLibrary_preview.so \
        lib64/libIrisSensorListener.so lib64/libIrisService.so lib64/libiris_a10_shim.so; do
    SET_METADATA "system" "system/$REL" 0 0 644 "u:object_r:system_lib_file:s0"
done
for REL in framework/semcamera.jar etc/init/irisd.rc etc/sysconfig/un1ca_iris.xml \
        etc/permissions/irisservice.xml etc/permissions/semcamera.xml \
        etc/permissions/privapp-permissions-com.samsung.android.server.iris.xml \
        priv-app/SecIrisService/SecIrisService.apk priv-app/IrisSettings/IrisSettings.apk; do
    SET_METADATA "system" "system/$REL" 0 0 644 "u:object_r:system_file:s0"
done
for REL in priv-app/SecIrisService priv-app/IrisSettings; do
    SET_METADATA "system" "system/$REL" 0 0 755 "u:object_r:system_file:s0"
done

# SecIrisService (raw Android 10 resources, patched DEX)
REL="system/priv-app/SecIrisService/SecIrisService.apk"
DIR="$APKTOOL_DIR/$REL"
rm -rf "$DIR"
"$TOOLS_DIR/bin/apktool" d -r -j 1 -o "$DIR" "$SYS/priv-app/SecIrisService/SecIrisService.apk" || ABORT "SecIrisService decode failed"
python3 "$MODPATH/secirisservice/patch_sec_iris_service.py" "$DIR" "$MODPATH/secirisservice/smali" || ABORT "SecIrisService patch failed"

# IrisSettings (resource-only 88-language iris strings package)
DIR="$APKTOOL_DIR/system/priv-app/IrisSettings/IrisSettings.apk"
rm -rf "$DIR"
mkdir -p "$DIR/original/META-INF" "$SYS/priv-app/IrisSettings"
cp -r "$MODPATH/irissettings/." "$DIR/"

# SecSettings ("Irises" & "Intelligent Scan" in Screen lock and biometrics)
REL="system/priv-app/SecSettings/SecSettings.apk"
DIR="$APKTOOL_DIR/$REL"
[ -d "$DIR" ] || DECODE_APK "system" "$REL" || ABORT "SecSettings decode failed"
python3 "$MODPATH/settings/patch_secsettings_iris.py" "$DIR" "$MODPATH/settings/smali" || ABORT "SecSettings iris patch failed"

# SystemUI (lock screen iris unlock + Intelligent Scan; the privacy dot exemption is in
# final_patches/iris_privacy, after the Adaptive colour tone mod rewrites the same method)
REL="system_ext/priv-app/SystemUI/SystemUI.apk"
DIR="$APKTOOL_DIR/$REL"
[ -d "$DIR" ] || DECODE_APK "system" "$REL" || ABORT "SystemUI decode failed"
python3 "$MODPATH/systemui/patch_systemui_iris.py" "$DIR" "$MODPATH/systemui/smali" || ABORT "SystemUI iris patch failed"

unset TARGET_FW STOCK_SYS SYS F REL DIR CAMLIB
LOG_STEP_OUT
