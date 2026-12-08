# Auto Blocker reports "not supported" unless ro.security.keystore.keytype contains
# "sak". The Exynos 9810 keystore only has GAK, and none of the Auto Blocker features
# use the attestation key, so make the SAK check accept any key type.
RAMPART="system/app/Rampart/Rampart.apk"
if [ -f "$WORK_DIR/system/$RAMPART" ]; then
    DECODE_APK "system" "$RAMPART"
    _FILE="$(grep -rl --include="*.smali" "DeviceConfigUtil: isSAKSupported=" \
        "$APKTOOL_DIR/system/${RAMPART//system\//}" | head -n 1)"
    [ -n "$_FILE" ] || ABORT "Rampart SAK check not found"
    _METHOD="$(awk '/^\.method/ { m = $0 } /DeviceConfigUtil: isSAKSupported=/ { print m; exit }' "$_FILE" \
        | sed 's/^.* //')"
    SMALI_PATCH "system" "$RAMPART" "${_FILE#"$APKTOOL_DIR/system/${RAMPART//system\//}/"}" "replace" \
        "$_METHOD" 'sak' '' \
        || ABORT "Failed to patch the Rampart SAK check"
    unset _FILE _METHOD
fi
unset RAMPART
