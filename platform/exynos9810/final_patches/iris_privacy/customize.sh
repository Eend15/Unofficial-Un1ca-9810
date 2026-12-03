# The iris service opens the front camera for every scan, which shows the camera privacy dot.
# Exempt it in AppOpsControllerImpl.isUserVisible, the same way Samsung exempts its own
# platform-signed sensor services. Runs as a final patch because the Adaptive colour tone mod
# patches the start of that method and needs its stock layout.
REL="system_ext/priv-app/SystemUI/SystemUI.apk"
DIR="$APKTOOL_DIR/$REL"
[ -d "$DIR" ] || DECODE_APK "system" "$REL" || ABORT "SystemUI decode failed"
python3 "$SRC_DIR/platform/exynos9810/patches/irisscannerfix/systemui/patch_systemui_iris.py" --privacy "$DIR" \
    || ABORT "SystemUI iris privacy patch failed"
unset REL DIR
