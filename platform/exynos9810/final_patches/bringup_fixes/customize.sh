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
cp -a "$SRC/"* "$DST/" 2>/dev/null
cp -f /system/lib64/libui.so "$DST/libui.so"
[ -f /system/lib64/libui_shim.so ] && cp -f /system/lib64/libui_shim.so "$DST/libui_shim.so"
chmod 0755 "$DST"
chmod 0644 "$DST/"*.so 2>/dev/null
chcon -R u:object_r:system_lib_file:s0 "$DST" 2>/dev/null
mount --bind "$DST" "$SRC"
SH
chmod 755 "$WORK_DIR/system/system/bin/un1ca_swcodec_gralloc2.sh"
SET_METADATA "system" "system/bin/un1ca_swcodec_gralloc2.sh" 0 2000 755 "u:object_r:system_file:s0"

cat > "$WORK_DIR/system/system/etc/init/un1ca_swcodec_gralloc2.rc" <<'RC'
on post-fs-data
    exec - root root -- /system/bin/sh /system/bin/un1ca_swcodec_gralloc2.sh
RC
chmod 644 "$WORK_DIR/system/system/etc/init/un1ca_swcodec_gralloc2.rc"
SET_METADATA "system" "system/etc/init/un1ca_swcodec_gralloc2.rc" 0 0 644 "u:object_r:system_file:s0"

# 6. Port One UI 8 Exynos9810 boot-completed I/O, cgroup & VM smoothness tuning (previously only in addon.d)
cat > "$WORK_DIR/system/system/bin/un1ca_exynos9810_perf.sh" <<'SH'
#!/system/bin/sh
# UFS 2.1 flash storage tuning (noop scheduler instead of rotational cfq)
for disk in /sys/block/sd* /sys/block/mmc*; do
    [ -d "$disk/queue" ] || continue
    if [ -f "$disk/queue/scheduler" ]; then
        if grep -q 'noop' "$disk/queue/scheduler" 2>/dev/null; then
            echo "noop" > "$disk/queue/scheduler" 2>/dev/null
        elif grep -q 'none' "$disk/queue/scheduler" 2>/dev/null; then
            echo "none" > "$disk/queue/scheduler" 2>/dev/null
        fi
    fi
    echo 256 > "$disk/queue/read_ahead_kb" 2>/dev/null
    echo 0 > "$disk/queue/iostats" 2>/dev/null
    echo 0 > "$disk/queue/add_random" 2>/dev/null
done

# Prioritize active UI/SystemUI/Launcher over background tasks
if [ -f /dev/cpuctl/top-app/cpu.shares ]; then
    echo 10240 > /dev/cpuctl/top-app/cpu.shares 2>/dev/null
    echo 1024 > /dev/cpuctl/foreground/cpu.shares 2>/dev/null
    echo 256 > /dev/cpuctl/background/cpu.shares 2>/dev/null
fi

# ZRAM-friendly VM tuning
echo 100 > /proc/sys/vm/swappiness 2>/dev/null
echo 15 > /proc/sys/vm/dirty_ratio 2>/dev/null
echo 5 > /proc/sys/vm/dirty_background_ratio 2>/dev/null
echo 80 > /proc/sys/vm/vfs_cache_pressure 2>/dev/null
echo 10 > /proc/sys/vm/stat_interval 2>/dev/null
echo 0 > /proc/sys/vm/page-cluster 2>/dev/null
SH
chmod 755 "$WORK_DIR/system/system/bin/un1ca_exynos9810_perf.sh"
SET_METADATA "system" "system/bin/un1ca_exynos9810_perf.sh" 0 2000 755 "u:object_r:system_file:s0"

cat > "$WORK_DIR/system/system/etc/init/un1ca_exynos9810_perf.rc" <<'RC'
on property:sys.boot_completed=1
    exec - root root -- /system/bin/sh /system/bin/un1ca_exynos9810_perf.sh
RC
chmod 644 "$WORK_DIR/system/system/etc/init/un1ca_exynos9810_perf.rc"
SET_METADATA "system" "system/etc/init/un1ca_exynos9810_perf.rc" 0 0 644 "u:object_r:system_file:s0"

LOG_STEP_OUT

# Allow UN1CA Settings to persist the Exynos9810 Bixby button remap choice under enforcing SELinux
BIXBY_CONTEXTS="$WORK_DIR/system/system/etc/selinux/plat_property_contexts"
if [ -f "$BIXBY_CONTEXTS" ] && ! grep -q '^persist.sys.unica.bixby_action ' "$BIXBY_CONTEXTS"; then
    printf '%s\n' 'persist.sys.unica.bixby_action u:object_r:system_prop:s0 exact uint' >> "$BIXBY_CONTEXTS"
fi
unset BIXBY_CONTEXTS
