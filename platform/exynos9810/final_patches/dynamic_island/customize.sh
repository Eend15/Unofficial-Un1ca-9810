# Built-in Dynamic Island: the companion app draws the island inside SystemUI.
# SystemUI gets static call-sites for the members the island observes (see
# source/weave.py); UN1CA > UI settings gets the switch and the settings entry.
(cd "$MODPATH" && sha256sum --quiet -c SHA256SUMS) || ABORT "Dynamic Island payload checksum mismatch"

REL="system_ext/priv-app/SystemUI/SystemUI.apk"
[ -d "$APKTOOL_DIR/$REL" ] || DECODE_APK "system" "$REL" || ABORT "SystemUI decode failed"
LOG "- Weaving Dynamic Island call-sites into SystemUI"
python3 "$MODPATH/source/weave.py" "$APKTOOL_DIR/$REL" "$MODPATH/smali" || ABORT "Dynamic Island SystemUI weave failed"

REL="system/priv-app/SecSettings/SecSettings.apk"
[ -d "$APKTOOL_DIR/$REL" ] || DECODE_APK "system" "$REL" || ABORT "SecSettings decode failed"
python3 "$MODPATH/source/settings.py" "$APKTOOL_DIR/$REL" "$MODPATH/source/settings-smali" \
    || ABORT "Dynamic Island settings entry failed"

# SystemUI loads the companion from /system, so it must carry the platform key.
DI_CERT=aosp
[ "${ROM_IS_OFFICIAL:-false}" != true ] || DI_CERT=unica
DI_OUT="$TMP_DIR/dynamic-island"
rm -rf "$DI_OUT"
mkdir -p "$DI_OUT/system/app/UnicaDynamicIsland" "$DI_OUT/system/etc/sysconfig"
"$TOOLS_DIR/bin/signapk" "$SRC_DIR/security/${DI_CERT}_platform.x509.pem" \
    "$SRC_DIR/security/${DI_CERT}_platform.pk8" "$MODPATH/payload/UnicaDynamicIsland.apk" \
    "$DI_OUT/system/app/UnicaDynamicIsland/UnicaDynamicIsland.apk" || ABORT "Failed to sign the Dynamic Island companion"
ADD_TO_WORK_DIR "$DI_OUT" "system" "system/app/UnicaDynamicIsland/UnicaDynamicIsland.apk" \
    0 0 644 "u:object_r:system_file:s0" || ABORT "Failed to add the Dynamic Island companion"

# Android 17 only scans system apps on an allowed-system-preload list. The
# companion also runs exempt from battery optimisation; otherwise it is killed
# in the background and the island stays gone until it is toggled.
cat > "$DI_OUT/system/etc/sysconfig/unica_dynamicisland.xml" << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<config>
    <allowed-system-preload package="io.mesalabs.unica.dynamicisland" />
    <allow-in-power-save package="io.mesalabs.unica.dynamicisland" />
</config>
EOF
ADD_TO_WORK_DIR "$DI_OUT" "system" "system/etc/sysconfig/unica_dynamicisland.xml" \
    0 0 644 "u:object_r:system_file:s0" || ABORT "Failed to add the Dynamic Island sysconfig"
unset REL DI_CERT DI_OUT
