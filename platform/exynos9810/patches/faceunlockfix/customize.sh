# Genuine Samsung RGB Face Unlock (FaceunlockFix) for Exynos 9810 (starlte/star2lte/crownlte).
# Uses the Samsung faced daemon (bin/faced) isolated via libfaceunlockfix_hwredirect.so and the
# V2 HIDL bridge in services.jar (with Intelligent Scan shared-camera stream support).
[[ "$TARGET_CODENAME" =~ ^(starlte|star2lte|crownlte)$ ]] || return 0

TARGET_FW="$(cut -d "/" -f 1 -s <<< "$TARGET_FIRMWARE")_$(cut -d "/" -f 2 -s <<< "$TARGET_FIRMWARE")"
STOCK_SYS="$FW_DIR/$TARGET_FW/system/system"
SYS="$WORK_DIR/system/system"

LOG_STEP_IN "- Staging FaceunlockFix native runtime and V2 HIDL bridge"

mkdir -p "$SYS/bin" "$SYS/lib64/faceunlockfix" "$SYS/etc/init"

# The stock Android 10 faced links libkeystore_binder.so, which Android 17 no longer has,
# so it never started and face registration failed. bin/faced is the same daemon in the
# build that links libgui/libui instead; it uses the same libraries and binder interface.
cp -f "$MODPATH/bin/faced" "$SYS/bin/faced" || ABORT "Missing faced"
cp -f "$STOCK_SYS/lib64/hw/face.default.so" "$SYS/lib64/faceunlockfix/face.faceunlockfix.so" || ABORT "Missing stock face.default.so"
cp -f "$STOCK_SYS/lib64/libFaceService.so" "$SYS/lib64/faceunlockfix/libFaceService.so" || ABORT "Missing stock libFaceService.so"
cp -f "$STOCK_SYS/lib64/libsecfr_engine.so" "$SYS/lib64/faceunlockfix/libsecfr_engine.so" || ABORT "Missing stock libsecfr_engine.so"

clang --target=aarch64-linux-android31 -shared -fPIC -nostdlib \
    -DFACEUNLOCKFIX_STANDALONE_CROSSCOMPILE -I"$MODPATH" \
    -Wl,-soname,libfaceunlockfix_hwredirect.so -Wl,-z,now -Wl,-z,relro \
    -o "$SYS/lib64/faceunlockfix/libfaceunlockfix_hwredirect.so" \
    "$MODPATH/faceunlockfix_hwredirect.c" || ABORT "Failed to compile libfaceunlockfix_hwredirect.so"

cp -f "$MODPATH/faceunlockfixd.rc" "$SYS/etc/init/faceunlockfixd.rc"

# Disable any competing legacy vendor faced init stanza
for RC in "$WORK_DIR/vendor/etc/init/"*faced*.rc; do
    [ -f "$RC" ] && sed -i 's/^service faced /# disabled by faceunlockfix: service faced /' "$RC"
done

SET_METADATA "system" "system/bin/faced" 0 2000 755 "u:object_r:faced_exec:s0"
SET_METADATA "system" "system/lib64/faceunlockfix" 0 0 755 "u:object_r:system_lib_file:s0"
for LIB in face.faceunlockfix.so libFaceService.so libsecfr_engine.so libfaceunlockfix_hwredirect.so; do
    SET_METADATA "system" "system/lib64/faceunlockfix/$LIB" 0 0 644 "u:object_r:system_lib_file:s0"
done
SET_METADATA "system" "system/etc/init/faceunlockfixd.rc" 0 0 644 "u:object_r:system_file:s0"
SET_PROP "system" "ro.un1ca.faceunlockfix.builtin" "1"

# init -> faced is a domain transition. Without noatsecure the kernel marks faced AT_SECURE on
# Enforcing and the linker drops the LD_PRELOAD/LD_LIBRARY_PATH redirect, so faced opens no
# face HAL and registration has no camera preview.
POLICY="$SYS/system_ext/etc/selinux/system_ext_sepolicy.cil"
grep -qxF "(type faced)" "$POLICY" || ABORT "system_ext policy has no faced type"
grep -qxF "(allow init faced (process (noatsecure)))" "$POLICY" || \
    printf '%s\n' ";; UN1CA faceunlockfix: keep the faced LD_PRELOAD redirect on Enforcing" \
        "(allow init faced (process (noatsecure)))" >> "$POLICY"
unset POLICY

# Stage FaceunlockFix bridge classes into services.jar (smali_classes3)
DECODE_APK "system" "system/framework/services.jar"
BRIDGE_TMP="$(mktemp -d)"
cp "$MODPATH/faceunlockfix_bridge.dex" "$BRIDGE_TMP/classes.dex"
(cd "$BRIDGE_TMP" && zip -q0 bridge.jar classes.dex)
"$TOOLS_DIR/bin/apktool" d -f -r -o "$BRIDGE_TMP/decoded" "$BRIDGE_TMP/bridge.jar" > /dev/null
rm -rf "$APKTOOL_DIR/system/framework/services.jar/smali_classes3"
cp -a "$BRIDGE_TMP/decoded/smali" "$APKTOOL_DIR/system/framework/services.jar/smali_classes3"
rm -rf "$BRIDGE_TMP"

# The bridge implements none of the Samsung-only ISehBiometricsFace 2.0 calls. One UI 9
# makes some of them (sehGetFaceTag during registration took system_server down with an
# AbstractMethodError), so give every one of them a safe implementation.
BRIDGE_HIDL="$APKTOOL_DIR/system/framework/services.jar/smali_classes3/com/android/server/biometrics/sensors/face/faceunlockfix/FaceunlockFixHidl.smali"
[ -f "$BRIDGE_HIDL" ] || ABORT "FaceunlockFixHidl.smali not found in the bridge"
grep -q '^\.method public sehGetFaceTag(' "$BRIDGE_HIDL" || cat "$MODPATH/FaceunlockFixHidl-seh.smali" >> "$BRIDGE_HIDL"
unset BRIDGE_HIDL

# One UI 9 sets the face sensor rotation at every enroll through sehSetRotation, which
# the S9's face HIDL 2.0 does not have: the AbstractMethodError took system_server down
# (soft reboot) as soon as face registration started. The sensor needs no rotation.
if grep -q 'sehSetRotation' "$APKTOOL_DIR/system/framework/services.jar/smali/com/android/server/biometrics/sensors/face/aidl/SemFaceServiceExImpl.smali"; then
    SMALI_PATCH "system" "system/framework/services.jar" \
        "smali/com/android/server/biometrics/sensors/face/aidl/SemFaceServiceExImpl.smali" "null" \
        'daemonSetRotation(I)V' || ABORT "Failed to drop the face sensor rotation call"
fi

unset TARGET_FW STOCK_SYS SYS RC LIB BRIDGE_TMP
LOG_STEP_OUT
