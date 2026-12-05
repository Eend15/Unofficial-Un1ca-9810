# After face unlock the green camera dot stayed on: the camera stop was reported without
# the attribution it started with, so SystemUI ignored it (see patch_privacy_stop.py).
REL="system_ext/priv-app/SystemUI/SystemUI.apk"
DIR="$APKTOOL_DIR/$REL"
[ -d "$DIR" ] || DECODE_APK "system" "$REL" || ABORT "SystemUI decode failed"
python3 "$MODPATH/patch_privacy_stop.py" "$DIR" || ABORT "SystemUI privacy stop patch failed"
unset REL DIR
