LOG_STEP_IN "- Applying Exynos9810 One UI 9.0 system bring-up, SDHMS & SwCodec fixes"

# 1. Patch libmeminfo.so GPU BPF readers (kernel 4.9 has no GPU BPF map)
python3 - "$WORK_DIR/system/system/lib64/libmeminfo.so" <<'PY' || ABORT "libmeminfo.so patch failed"
from pathlib import Path
import subprocess, sys

lib = Path(sys.argv[1])
data = bytearray(lib.read_bytes())
out = subprocess.check_output(["readelf", "-sW", str(lib)], text=True)
syms = {}
for line in out.splitlines():
    parts = line.split()
    if len(parts) >= 8 and any(k in parts[7] for k in ("ReadProcessGpuUsageKb", "ReadPerProcessGpuMem", "ReadGpuTotalUsageKb")):
        syms[parts[7]] = int(parts[1], 16)
assert len(syms) == 3, f"Expected 3 GPU BPF symbols in libmeminfo.so, found {syms}"
stub = bytes.fromhex("00008052c0035fd6")  # mov w0, #0; ret
for name, off in syms.items():
    data[off:off+8] = stub
lib.write_bytes(data)
print(f"Patched {len(syms)} GPU BPF functions in libmeminfo.so")
PY

# 2. Remove stale Android 10 NFC JNI (Android 17 uses com.android.nfcservices APEX)
DELETE_FROM_WORK_DIR "system" "system/lib64/libnfc_nci_jni.so"

# (The ACodec::reconfigEncoder4OtherApps fread overflow is patched in patches/vendor_runtime32.)

# 3. Fix SystemUI BasicRune corner round & SDHMS SIOP policy filename
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_SYSTEMUI_CONFIG_CORNER_ROUND" "2.0"
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_SYSTEM_CONFIG_SIOP_POLICY_FILENAME" "siop_r12s_s5e9945"

# 4. SDHMS OverheatComplexType.DEX crash loop: fixed at the source, the <DEX> entry is removed from
#    unica/patches/dvfs/assets/siop_default.xml (the plain policy that module installs for ssrm_default targets).

# 5. Stage early-boot media.swcodec Gralloc2 overlay (libui.so + libui_shim.so)
cat > "$WORK_DIR/system/system/bin/un1ca_swcodec_gralloc2.sh" <<'SH'
#!/system/bin/sh
SRC="/apex/com.android.media.swcodec/lib64"
DST="/dev/un1ca_swcodec_lib64"
[ -d "$SRC" ] || exit 0
[ -f "/system/lib64/libui.so" ] || exit 0
mkdir -p "$DST"
cp "$SRC/"* "$DST/"
cp -f /system/lib64/libui.so "$DST/libui.so"
[ -f /system/lib64/libui_shim.so ] && cp -f /system/lib64/libui_shim.so "$DST/libui_shim.so"
# Smart View / wireless DeX: the WFD source runs on c2.android.avc.encoder (no HW Codec2 on 9810),
# but libavc only writes SPS/PPS on the first frame, so IDRs requested by the TV carry no headers
# and the sink never starts decoding. Make ih264e_pic_init set i4_gen_header on every IDR.
# Only applied to the known swcodec build (md5 match), so a mainline update is left untouched.
AVC="$DST/libcodec2_soft_avcenc.so"
if [ -f "$AVC" ] && [ "$(md5sum "$AVC" | cut -d' ' -f1)" = "fb9dd6b1441efb63c70d432f84ce521a" ]; then
    printf '\150\073\000\271\112\005\000\021\177\247\002\051\150\253\004\051\037\040\003\325' | \
        dd of="$AVC" bs=1 seek=416300 conv=notrunc 2>/dev/null
fi
chmod 0755 "$DST"
chmod 0644 "$DST/"*.so 2>/dev/null
chcon -R u:object_r:system_lib_file:s0 "$DST" 2>/dev/null
mount --bind "$DST" "$SRC"
SH
chmod 755 "$WORK_DIR/system/system/bin/un1ca_swcodec_gralloc2.sh"
SET_METADATA "system" "system/bin/un1ca_swcodec_gralloc2.sh" 0 2000 755 "u:object_r:system_file:s0"

cat > "$WORK_DIR/system/system/etc/init/un1ca_swcodec_gralloc2.rc" <<'RC'
on post-fs-data
    exec u:r:un1ca_boot:s0 root root -- /system/bin/sh /system/bin/un1ca_swcodec_gralloc2.sh
RC
chmod 644 "$WORK_DIR/system/system/etc/init/un1ca_swcodec_gralloc2.rc"
SET_METADATA "system" "system/etc/init/un1ca_swcodec_gralloc2.rc" 0 0 644 "u:object_r:system_file:s0"
python3 "$SRC_DIR/platform/exynos9810/tools/add_sepolicy_rules.py" "$WORK_DIR/system/system/system_ext/etc/selinux" \
    "$MODPATH/sepolicy/boot.cil" || ABORT "Failed to add the boot script SELinux rules"

# 6. Exynos9810 boot-completed I/O, cgroup and scheduler tuning. Plain init writes: init may write
#    these nodes under Enforcing, a root shell script may not even start. The schedutil rate limits
#    are in the kernel's device tree, which re-applies them on every frequency change.
cat > "$WORK_DIR/system/system/etc/init/un1ca_exynos9810_perf.rc" <<'RC'
on property:sys.boot_completed=1
    # UFS storage: no rotational queueing
    write /sys/block/sda/queue/scheduler noop
    write /sys/block/sda/queue/iostats 0
    write /sys/block/sda/queue/add_random 0
    # Reading ahead in zram only costs CPU time
    write /proc/sys/vm/page-cluster 0
    # The app on screen goes before background work
    write /dev/cpuctl/top-app/cpu.shares 10240
    write /dev/cpuctl/foreground/cpu.shares 1024
    write /dev/cpuctl/background/cpu.shares 256
    # Android 17 no longer configures schedtune. Restore Android 10's EAS hint: wake
    # foreground tasks on idle CPUs instead of packing them onto busy ones.
    write /dev/stune/top-app/schedtune.prefer_idle 1
    write /dev/stune/foreground/schedtune.prefer_idle 1
    start un1ca_perf_apps

service un1ca_perf_apps /system/bin/sh /system/bin/un1ca_perf_apps.sh
    user shell
    group shell
    disabled
    oneshot
    seclabel u:r:shell:s0
RC
chmod 644 "$WORK_DIR/system/system/etc/init/un1ca_exynos9810_perf.rc"
SET_METADATA "system" "system/etc/init/un1ca_exynos9810_perf.rc" 0 0 644 "u:object_r:system_file:s0"

cat > "$WORK_DIR/system/system/bin/un1ca_perf_apps.sh" <<'SH'
#!/system/bin/sh
# Sync default_device_name with target brand name (fixes dirty-flash SM-S721B / Galaxy S24 FE)
BRAND="$(sed -n 's/.*<SEC_FLOATING_FEATURE_SETTINGS_CONFIG_BRAND_NAME>\([^<]*\)<.*/\1/p' /system/etc/floating_feature.xml | head -n 1)"
case "$(settings get global default_device_name 2>/dev/null)" in
    ""|null|SM-S721B|"Galaxy S24 FE") [ -n "$BRAND" ] && settings put global default_device_name "$BRAND" ;;
esac

# Keep the code that draws SystemUI, One UI Home and the keyboard fully compiled. The island runs
# inside SystemUI. No-op when already compiled; recompiles after a framework change.
for PKG in com.android.systemui io.mesalabs.unica.dynamicisland com.sec.android.app.launcher \
        com.samsung.android.honeyboard; do
    cmd package compile -m speed "$PKG" >/dev/null 2>&1
done

# The ROM ships without precompiled apps, so a new install runs all of them uncompiled until ART's
# nightly job. Once per build, compile the daily apps right away, limited to the hot code in the
# profiles that come with them. This takes well under a minute and little storage.
BUILD="$(getprop ro.unica.timestamp)"
if [ "$(settings get global unica_compiled_build 2>/dev/null)" != "$BUILD" ]; then
    for PKG in com.samsung.android.dialer com.samsung.android.app.contacts com.samsung.android.incallui \
            com.sec.android.gallery3d com.sec.android.app.myfiles com.sec.android.app.camera \
            com.android.settings com.google.android.webview com.android.vending com.google.android.gms; do
        cmd package compile -m speed-profile "$PKG" >/dev/null 2>&1
    done
    settings put global unica_compiled_build "$BUILD"
fi
SH
chmod 755 "$WORK_DIR/system/system/bin/un1ca_perf_apps.sh"
SET_METADATA "system" "system/bin/un1ca_perf_apps.sh" 0 2000 755 "u:object_r:system_file:s0"

# 7. Samsung Health heart rate / SpO2 with the MAX86915 sensor
# Samsung Health only measures through Samsung's HealthService, which the S24 FE does not ship.
# Take it and its permissions from the device's own stock firmware, plus the HRM permission
# definitions, and grant Samsung Health its body sensor permissions once per boot.
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system" "system/priv-app/HealthService" 0 0 755 "u:object_r:system_file:s0"
for REL in \
    "etc/permissions/android.hardware.sensor.heartrate.xml" \
    "etc/permissions/privapp-permissions-com.sec.android.app.shealth.xml"; do
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system" "system/$REL" 0 0 644 "u:object_r:system_file:s0"
done
# The stock APK also carries a 32-bit library. This ROM has no 32-bit apps, so the package manager
# refused to install it. Hide that entry under a name of the same length (a rebuilt APK would lose
# Samsung's signature and with it the sensor permissions); the 64-bit library sits next to the APK.
python3 - "$WORK_DIR/system/system/priv-app/HealthService" <<'PY' || ABORT "HealthService patch failed"
from pathlib import Path
import sys

app = Path(sys.argv[1])
if not (app / "lib/arm64/libPlatformStrings.so").is_file():
    sys.exit("HealthService has no 64-bit library")
apk = app / "HealthService.apk"
data = apk.read_bytes()
if data.count(b"lib/armeabi/") != 2:
    sys.exit("unexpected HealthService.apk")
apk.write_bytes(data.replace(b"lib/armeabi/", b"xib/armeabi/"))
PY
# Android 17 only scans system apps on an allowed-system-preload list and refuses to boot
# a privileged app that asks for a permission missing from its allowlist.
install -D -m 644 "$MODPATH/health/un1ca_health.xml" "$WORK_DIR/system/system/etc/sysconfig/un1ca_health.xml"
SET_METADATA "system" "system/etc/sysconfig/un1ca_health.xml" 0 0 644 "u:object_r:system_file:s0"
REL="etc/permissions/privapp-permissions-com.sec.android.service.health.xml"
install -D -m 644 "$MODPATH/health/$(basename "$REL")" "$WORK_DIR/system/system/$REL"
SET_METADATA "system" "system/$REL" 0 0 644 "u:object_r:system_file:s0"
COMMON_BLOBS="$SRC_DIR/platform/exynos9810/blobs/device/common/system"
for REL in \
    "etc/permissions/com.samsung.permission.HRM_EXT.xml" \
    "etc/default-permissions/default-permissions-com.sec.android.app.shealth.xml"; do
    mkdir -p "$(dirname "$WORK_DIR/system/system/$REL")"
    cp -f "$COMMON_BLOBS/$REL" "$WORK_DIR/system/system/$REL" || ABORT "Missing $REL"
    SET_METADATA "system" "system/$REL" 0 0 644 "u:object_r:system_file:s0"
done
install -D -m 755 "$MODPATH/health/unica_health_sensor_grant.sh" "$WORK_DIR/system/system/bin/unica_health_sensor_grant.sh"
install -D -m 644 "$MODPATH/health/unica_health_sensor_grant.rc" "$WORK_DIR/system/system/etc/init/unica_health_sensor_grant.rc"
SET_METADATA "system" "system/bin/unica_health_sensor_grant.sh" 0 2000 755 "u:object_r:system_file:s0"
SET_METADATA "system" "system/etc/init/unica_health_sensor_grant.rc" 0 0 644 "u:object_r:system_file:s0"
unset COMMON_BLOBS REL

# 8. Install & bridge stock LED Cover Icon Editor (starlte/star2lte/crownlte)
LED_APK_NAME=""
case "$TARGET_CODENAME" in
    starlte|star2lte) LED_APK_NAME="LedCoverAppStar" ;;
    crownlte)         LED_APK_NAME="LedCoverAppCrown" ;;
esac
if [ -n "$LED_APK_NAME" ]; then
    LED_SRC="$SRC_DIR/platform/exynos9810/blobs/device/$TARGET_CODENAME/system/priv-app/$LED_APK_NAME/$LED_APK_NAME.apk"
    LED_PERM="$SRC_DIR/platform/exynos9810/blobs/device/$TARGET_CODENAME/system/etc/permissions/privapp-permissions-com.samsung.android.app.ledcoverdream.xml"
    if [ -f "$LED_PERM" ]; then
        mkdir -p "$WORK_DIR/system/system/etc/permissions"
        cp -f "$LED_PERM" "$WORK_DIR/system/system/etc/permissions/privapp-permissions-com.samsung.android.app.ledcoverdream.xml"
        chmod 644 "$WORK_DIR/system/system/etc/permissions/privapp-permissions-com.samsung.android.app.ledcoverdream.xml"
        SET_METADATA "system" "system/etc/permissions/privapp-permissions-com.samsung.android.app.ledcoverdream.xml" 0 0 644 "u:object_r:system_file:s0"
    else
        ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system" "system/etc/permissions/privapp-permissions-com.samsung.android.app.ledcoverdream.xml" 0 0 644 "u:object_r:system_file:s0" \
            || ABORT "Failed to add the LED Icon Editor permissions"
    fi

    # The donor ships no LED View Cover service, so the cover stayed dark and
    # the icon editor had nothing to talk to. Add LedCoverService 15.2.30
    # (systemui shared UID; rebuilt with the platform key like SystemUI) and
    # route its NFC calls through the samsungnfc bridge. The permission and
    # feature files come unchanged from the device's own stock firmware.
    LCS_REL="system/priv-app/LedCoverService/LedCoverService.apk"
    LCS_SRC="$SRC_DIR/platform/exynos9810/blobs/device/common/$LCS_REL"
    [ -f "$LCS_SRC" ] || ABORT "LedCoverService blob is missing: ${LCS_SRC//$SRC_DIR\//}"
    mkdir -p "$(dirname "$WORK_DIR/system/$LCS_REL")"
    cp -f "$LCS_SRC" "$WORK_DIR/system/$LCS_REL"
    chmod 644 "$WORK_DIR/system/$LCS_REL"
    SET_METADATA "system" "system/priv-app/LedCoverService" 0 0 755 "u:object_r:system_file:s0"
    SET_METADATA "system" "$LCS_REL" 0 0 644 "u:object_r:system_file:s0"
    for LCS_XML in \
        "privapp-permissions-com.sec.android.cover.ledcover.xml" \
        "com.sec.feature.cover.nfcledcover.xml"; do
        ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system" "system/etc/permissions/$LCS_XML" 0 0 644 "u:object_r:system_file:s0" \
            || ABORT "Failed to add $LCS_XML"
    done
    LCS_APK_DIR="$APKTOOL_DIR/$LCS_REL"
    if [ ! -d "$LCS_APK_DIR" ]; then
        "$TOOLS_DIR/bin/apktool" d -r -j 1 -o "$LCS_APK_DIR" "$WORK_DIR/system/$LCS_REL" || ABORT "Failed to decode LedCoverService"
    fi
    LOG "- Bridging LedCoverService to One UI 9 Samsung NFC service"
    python3 "$MODPATH/ledcover/patch_led_cover_service.py" "$LCS_APK_DIR" "$MODPATH/ledcover/bridge" || ABORT "Failed to patch LedCoverService"
    unset LCS_REL LCS_SRC LCS_XML LCS_APK_DIR

    if [ -f "$LED_SRC" ]; then
        LED_DST_REL="system/priv-app/$LED_APK_NAME/$LED_APK_NAME.apk"
        mkdir -p "$(dirname "$WORK_DIR/system/$LED_DST_REL")"
        cp -f "$LED_SRC" "$WORK_DIR/system/$LED_DST_REL"
        chmod 644 "$WORK_DIR/system/$LED_DST_REL"
        SET_METADATA "system" "system/priv-app/$LED_APK_NAME" 0 0 755 "u:object_r:system_file:s0"
        SET_METADATA "system" "$LED_DST_REL" 0 0 644 "u:object_r:system_file:s0"
        LED_APK_DIR="$APKTOOL_DIR/$LED_DST_REL"
        if [ ! -d "$LED_APK_DIR" ]; then
            "$TOOLS_DIR/bin/apktool" d -r -j 1 -o "$LED_APK_DIR" "$WORK_DIR/system/$LED_DST_REL" || ABORT "Failed to decode $LED_APK_NAME"
        fi
        LOG "- Bridging $LED_APK_NAME to One UI 9 Samsung NFC service"
        python3 "$MODPATH/ledcover/patch_led_icon_editor.py" "$LED_APK_DIR" "$MODPATH/ledcover/bridge" || ABORT "Failed to patch $LED_APK_NAME"
    fi

    # Android 17 only scans system apps listed in an allowed-system-preload list;
    # the donor's list has neither LED cover package, so both were skipped at boot.
    mkdir -p "$WORK_DIR/system/system/etc/sysconfig"
    cat > "$WORK_DIR/system/system/etc/sysconfig/un1ca_ledcover.xml" << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<config>
    <allowed-system-preload package="com.sec.android.cover.ledcover" />
    <allowed-system-preload package="com.samsung.android.app.ledcoverdream" />
</config>
EOF
    chmod 644 "$WORK_DIR/system/system/etc/sysconfig/un1ca_ledcover.xml"
    SET_METADATA "system" "system/etc/sysconfig/un1ca_ledcover.xml" 0 0 644 "u:object_r:system_file:s0"

    # One UI 9 only ships LED back covers, so the cover authenticator rewrites every
    # NFC LED cover (type 7) to an LED back cover (type 14) and no longer lists type 7
    # as supported. That made the stock LED View Cover stack take its back cover
    # paths: the LEDs stayed dark and the LED Icon Editor never enabled itself. Keep
    # the authenticated type, accept it with the NFC LED cover feature and bind
    # LedCoverService for it, as stock does.
    if ! grep -qs "un1ca_not_nfc_led_cover" \
            "$APKTOOL_DIR"/system/framework/services.jar/smali*/com/android/server/sepunion/cover/CoverServiceManager.smali; then
        SMALI_PATCH "system" "system/framework/services.jar" \
            "smali_classes2/com/android/server/sepunion/cover/CoverServiceManager.smali" "replace" \
            'verifySystemFeature(Landroid/content/Context;I)Z' \
            'packed-switch p1, :pswitch_data_0' \
            '    const/4 v0, 0x7\n\n    if-ne p1, v0, :un1ca_not_nfc_led_cover\n\n    invoke-static {p0}, Lcom/android/server/sepunion/cover/Feature;->getInstance(Landroid/content/Context;)Lcom/android/server/sepunion/cover/Feature;\n\n    sget-boolean p0, Lcom/android/server/sepunion/cover/Feature;->sIsSupportNfcLedCover:Z\n\n    return p0\n\n    :un1ca_not_nfc_led_cover\n    packed-switch p1, :pswitch_data_0' \
            || ABORT "Failed to accept the LED View Cover type"
        SMALI_PATCH "system" "system/framework/services.jar" \
            "smali_classes2/com/android/server/sepunion/cover/CoverServiceManager.smali" "replace" \
            'getPredefinedCoverServiceNameLocked(I)Landroid/content/ComponentName;' \
            'const/16 v0, 0xe' \
            '    const/4 v0, 0x7\n\n    if-eq p1, v0, :cond_3\n\n    const/16 v0, 0xe' \
            || ABORT "Failed to bind LedCoverService for the LED View Cover"
    fi
    for COVER_AUTH_PATCH in \
        '-$$Nest$mhandleAuthResponse(Lcom/samsung/accessory/manager/authentication/cover/CoverAuthenticator;Landroid/os/Message;)V|if-ne v11, v13, :cond_5|goto :cond_5' \
        'setCoverVerified(ZLcom/samsung/accessory/manager/authentication/cover/CoverInfo;Lcom/samsung/accessory/manager/authentication/AuthenticationResult;)V|if-ne v9, v7, :cond_1|goto :cond_1'; do
        IFS='|' read -r COVER_AUTH_METHOD COVER_AUTH_OLD COVER_AUTH_NEW <<< "$COVER_AUTH_PATCH"
        SMALI_PATCH "system" "system/framework/services.jar" \
            "smali_classes2/com/samsung/accessory/manager/authentication/cover/CoverAuthenticator.smali" "replace" \
            "$COVER_AUTH_METHOD" "$COVER_AUTH_OLD" "$COVER_AUTH_NEW" \
            || ABORT "Failed to keep the LED View Cover type"
    done
    unset COVER_AUTH_PATCH COVER_AUTH_METHOD COVER_AUTH_OLD COVER_AUTH_NEW
fi
unset LED_APK_NAME LED_SRC LED_PERM LED_DST_REL LED_APK_DIR

# 9. Remove crashing FaceService & unsupported eSIM/EuiccGoogle (saves ~140 MB RAM & stops SIGSEGV loop)
for REL in \
    "system/priv-app/FaceService" \
    "system/priv-app/smartfaceservice" \
    "system/system_ext/overlay/smartfaceservice_overlay.apk" \
    "system/etc/sysconfig/preinstalled-packages-com.samsung.faceservice.xml" \
    "system/priv-app/EuiccGoogle" \
    "system/etc/autoinstalls/autoinstalls-com.google.android.euicc.xml" \
    "system/etc/default-permissions/default-permissions-com.google.android.euicc.xml" \
    "system/etc/permissions/privapp-permissions-com.samsung.euicc.mep.xml" \
    "system/etc/permissions/privapp-permissions-google-euicc.xml"; do
    DELETE_FROM_WORK_DIR "system" "$REL"
done
unset REL

# 10. Apply Exynos9810 ART (SystemUI speed) & 4GB/6GB DHA cached-process RAM policy
python3 "$MODPATH/performance_policy.py" --work-dir "$WORK_DIR" --target "$TARGET_CODENAME" --apply \
    || ABORT "performance_policy.py failed"

# 11. Keep the ART boot image across reboots. odsign signs ART's on-device boot image with a
#     MAX_BOOT_LEVEL keystore key; the S9's Keymaster 3 cannot keep that key, so every boot
#     odsign rejected its own signatures, wiped the boot image and recompiled the framework.
#     When that compile failed, Zygote ran imageless and every app's compiled code became
#     unusable (SystemUI run-from-apk, 354 apps verify-only). Run ART's odrefresh directly:
#     it reuses valid artifacts and recompiles only after a framework change. The stand-in
#     always reports odsign done, so a failed compile can never stall boot.
install -D -m 755 "$MODPATH/art/un1ca_odrefresh.sh" "$WORK_DIR/system/system/bin/un1ca_odrefresh.sh" \
    || ABORT "Failed to install un1ca_odrefresh.sh"
install -D -m 644 "$MODPATH/art/un1ca_odrefresh.rc" "$WORK_DIR/system/system/etc/init/un1ca_odrefresh.rc" \
    || ABORT "Failed to install un1ca_odrefresh.rc"
SET_METADATA "system" "system/bin/un1ca_odrefresh.sh" 0 2000 755 "u:object_r:system_file:s0"
SET_METADATA "system" "system/etc/init/un1ca_odrefresh.rc" 0 0 644 "u:object_r:system_file:s0"
#     The stand-in runs a shell in the odsign domain, which only has odsign_exec as an entrypoint.
#     Under Enforcing it would exit 127 and init would wait forever on odsign.key.done.
python3 "$SRC_DIR/platform/exynos9810/tools/add_sepolicy_rules.py" "$WORK_DIR/system/system/system_ext/etc/selinux" \
    "$MODPATH/art/un1ca_odrefresh.cil" || ABORT "Failed to add the odrefresh SELinux rules"
#     Graphics buffers come from /dev/ion on the 4.9 kernel, but the Android 17 platform policy
#     no longer grants ion_device to anyone, so under Enforcing nothing could draw.
python3 "$SRC_DIR/platform/exynos9810/tools/add_sepolicy_rules.py" "$WORK_DIR/system/system/system_ext/etc/selinux" \
    "$MODPATH/sepolicy/ion.cil" || ABORT "Failed to add the ion SELinux rules"
#     The debloat drops the prebuilt framework boot image together with its profile. Without
#     boot-image.prof odrefresh compiles framework.jar only from ART's own profile, so SystemUI
#     and every app run the framework's hot paths (View, Choreographer) in the interpreter.
#     Restore the donor's framework profile so odrefresh compiles them like stock does.
for f in boot-image.prof boot-image.bprof; do
    ADD_TO_WORK_DIR "$SOURCE_FIRMWARE" "system" "system/etc/$f" 0 0 644 "u:object_r:system_file:s0" \
        || ABORT "Failed to restore system/etc/$f"
done

# 12. Settings only shows "Software update" when the FOTA agent (com.wssyncmldm) is installed;
#     the upstream debloat removes it. Restore the donor's APK (without its donor-compiled odex).
ADD_TO_WORK_DIR "$SOURCE_FIRMWARE" "system" "system/priv-app/FotaAgent/FotaAgent.apk" 0 0 644 "u:object_r:system_file:s0" \
    || ABORT "Failed to restore FotaAgent"
SET_METADATA "system" "system/priv-app/FotaAgent" 0 0 755 "u:object_r:system_file:s0"
ADD_TO_WORK_DIR "$SOURCE_FIRMWARE" "system" "system/etc/permissions/privapp-permissions-com.wssyncmldm.xml" 0 0 644 "u:object_r:system_file:s0" \
    || ABORT "Failed to restore FotaAgent permissions"
# The settings mod hides the entry when ChoiDujour is absent; FotaAgent is back, so show it.
SMALI_PATCH "system" "system/priv-app/SecSettings/SecSettings.apk" \
    "smali_classes3/com/samsung/android/settings/homepage/TopLevelSoftwareUpdatePreferenceController.smali" "return" \
    'getAvailabilityStatus()I' \
    '0' || ABORT "Failed to show Software update in Settings"

LOG_STEP_OUT

# Allow UN1CA Settings to persist the Exynos9810 Bixby button remap choice under enforcing SELinux
BIXBY_CONTEXTS="$WORK_DIR/system/system/etc/selinux/plat_property_contexts"
if [ -f "$BIXBY_CONTEXTS" ] && ! grep -q '^persist.sys.unica.bixby_action ' "$BIXBY_CONTEXTS"; then
    printf '%s\n' 'persist.sys.unica.bixby_action u:object_r:system_prop:s0 exact uint' >> "$BIXBY_CONTEXTS"
fi
unset BIXBY_CONTEXTS

# Patch Android 17 libhwui.so F_ADD_SEALS (0x16 -> 0x06) for Linux 4.9 (no F_SEAL_FUTURE_WRITE),
# fixing Bitmap.nativeWriteToParcel crashes in BiometricPrompt / Google & Samsung account sign-in
if [ -f "$WORK_DIR/system/system/lib64/libhwui.so" ]; then
    LOG_STEP_IN "- Patching libhwui.so memfd seal flags for Kernel 4.9"
    python3 "$MODPATH/patch_libhwui_seal.py" "$WORK_DIR/system/system/lib64/libhwui.so"         || ABORT "Failed to patch libhwui.so F_SEAL_FUTURE_WRITE"
    LOG_STEP_OUT
fi

# Notification highlights (Galaxy AI): the S26 Settings ship config_na_enable=true,
# the source firmware Settings have it false and hide the menu
EVAL "sed -i \"s/config_na_enable\\\">false/config_na_enable\\\">true/\" \"$APKTOOL_DIR/system/priv-app/SecSettings/SecSettings.apk/res/values/bools.xml\""

# Audio eraser: the separator model runs on the Mali GPU in fp32 because the S24 libsbs
# only allows fp16 on its light model. In fp32 it needs ~1.4 s of GPU time per 2 s of
# audio during playback, which starves the editor preview (~3 fps). fp16 halves that.
python3 - "$WORK_DIR/system/system/lib64/libsbs.so" <<'PY' || ABORT "libsbs.so patch failed"
from pathlib import Path
import subprocess, sys

lib = Path(sys.argv[1])
data = bytearray(lib.read_bytes())
sym = "_ZN24MultiSourceSeparatorFreq4initEv"
start = size = None
for line in subprocess.check_output(["readelf", "-sW", str(lib)], text=True).splitlines():
    parts = line.split()
    if len(parts) >= 8 and parts[7] == sym and parts[3] == "FUNC":
        start, size = int(parts[1], 16), int(parts[2])
assert start, f"{sym} not found in libsbs.so"
# Code segment offset: file offset = vaddr - p_vaddr + p_offset
for line in subprocess.check_output(["readelf", "-lW", str(lib)], text=True).splitlines():
    parts = line.split()
    if parts[:1] == ["LOAD"] and "E" in parts[6:-1]:
        off, vaddr = int(parts[1], 16), int(parts[2], 16)
start = start - vaddr + off
old = bytes.fromhex("e3031f2a")  # mov w3, wzr (allow precision loss = false)
new = bytes.fromhex("23008052")  # mov w3, #1
hits = [i for i in range(start, start + size, 4) if data[i:i+4] == old]
assert len(hits) == 1, f"Expected one precision flag in {sym}, found {len(hits)}"
data[hits[0]:hits[0]+4] = new
lib.write_bytes(data)
print("Enabled fp16 GPU inference for the audio eraser separator")
PY
