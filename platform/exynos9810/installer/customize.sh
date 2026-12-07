# Exynos9810 flashable zip payload: repartitioner, boot ramdisk and DS-ACK kernel.

E9810_DIR="$SRC_DIR/platform/exynos9810"
E9810_OUT="$TMP_DIR/exynos9810"

# CHECK_SHA256 <file> <sha256> <name>
CHECK_SHA256()
{
    [ -f "$1" ] || { LOGE "$3 is missing: $1"; exit 1; }
    [[ "$(sha256sum "$1" | cut -d " " -f 1)" == "$2" ]] || { LOGE "$3 failed SHA-256 verification"; exit 1; }
}

mkdir -p "$E9810_OUT" "$TMP_DIR/addon.d"
cp -a "$E9810_DIR/installer/repartition/." "$E9810_OUT/"
cp -a "$E9810_DIR/installer/battery_tweaks.sh" "$TMP_DIR/addon.d/battery_tweaks.sh"
chmod 0755 "$TMP_DIR/addon.d/battery_tweaks.sh" "$E9810_OUT/sgdisk"
CHECK_SHA256 "$E9810_OUT/sgdisk" "876291fe8b0b4dcd0c46f16e06944a17560622d75442d1bd96dcca8773a05a06" "sgdisk"

# Untouched Samsung boot image; the kernel installer swaps kernel + DTB on top of it.
CHECK_SHA256 "$E9810_DIR/installer/ramdisk.img" "6a6fe0cd652b22103e88547254c0b8b777aef9612b40309ab1150fe1d1ee410e" "Boot ramdisk"
cp -a "$E9810_DIR/installer/ramdisk.img" "$E9810_OUT/ramdisk.img"

# The DTB fstab type must match the image filesystem, or first-stage mount fails.
# EXYNOS9810_KERNEL_VARIANT (platform config): Permissive-KernelSU (bring-up) or Enforcing-KernelSU.
: "${EXYNOS9810_KERNEL_VARIANT:=$(. "$E9810_DIR/config.sh" > /dev/null 2>&1; echo "$EXYNOS9810_KERNEL_VARIANT")}"
case "$EXYNOS9810_KERNEL_VARIANT:$TARGET_OS_FILE_SYSTEM_TYPE" in
    Enforcing-KernelSU:erofs) KERNEL_SHA256="8f827f62db38c6e31756abc934aea0034fdf38fd1b80d9eaaf78ed157ad21fe1" ;;
    Enforcing-KernelSU:ext4) KERNEL_SHA256="6ebbc8039ba950144b4a6fdfe67d41ba13a8e887347efddc0e345976602b347a" ;;
    Permissive-KernelSU:erofs) KERNEL_SHA256="c7c6d467966618b0dbeb1287e2229c789b0e1ef0c58c2a5d0f5a04a55f5ff2cd" ;;
    Permissive-KernelSU:ext4) KERNEL_SHA256="642b5f35c90503a87629c3a66ad47f2a6f90c99241e0f2199cb627086cc7f036" ;;
    *) LOGE "Unsupported kernel variant/filesystem: $EXYNOS9810_KERNEL_VARIANT/$TARGET_OS_FILE_SYSTEM_TYPE"; exit 1 ;;
esac
KERNEL_NAME="$EXYNOS9810_KERNEL_VARIANT-$TARGET_OS_FILE_SYSTEM_TYPE"
KERNEL_ZIP="${EXYNOS9810_KERNEL_ZIP:-$E9810_DIR/prebuilt/DS-ACK-V1.14-05.12.2026-$KERNEL_NAME-dtb.zip}"
[ -n "${EXYNOS9810_KERNEL_ZIP:-}" ] || CHECK_SHA256 "$KERNEL_ZIP" "$KERNEL_SHA256" "DS-ACK kernel"
unzip -tq "$KERNEL_ZIP" > /dev/null || { LOGE "Kernel zip is damaged"; exit 1; }
for m in G960F G960N G965F G965N N960F N960N; do
    unzip -Z1 "$KERNEL_ZIP" | grep -qx "floyd/$m-kernel" || { LOGE "Kernel zip lacks $m"; exit 1; }
done
DTB_EROFS="$(unzip -p "$KERNEL_ZIP" floyd/G960F-dtb | strings | grep -c erofs || true)"
if { [[ "$TARGET_OS_FILE_SYSTEM_TYPE" == "erofs" ]] && [ "${DTB_EROFS:-0}" -eq 0 ]; } ||
   { [[ "$TARGET_OS_FILE_SYSTEM_TYPE" == "ext4" ]] && [ "${DTB_EROFS:-0}" -gt 0 ]; }; then
    LOGE "Kernel DTB fstab does not match $TARGET_OS_FILE_SYSTEM_TYPE"
    exit 1
fi
LOG "- Bundling $(basename "$KERNEL_ZIP")"
cp -a "$KERNEL_ZIP" "$E9810_OUT/kernel.zip"
printf 'fs_type=%s\n' "$TARGET_OS_FILE_SYSTEM_TYPE" > "$E9810_OUT/fs_type.prop"
# The installer must never write an image into a partition that is too small for it:
# record each image's real size (line 2 of its transfer list is the block count) so
# preflight.sh and repartition.sh size the layout from the image, not a fixed guess.
for p in system vendor odm; do
    [ -f "$TMP_DIR/$p.transfer.list" ] || continue
    BLOCKS="$(sed -n 2p "$TMP_DIR/$p.transfer.list")"
    [[ "$BLOCKS" =~ ^[0-9]+$ ]] || { LOGE "Cannot read the $p image size"; exit 1; }
    printf '%s_min_mib=%s\n' "$p" "$(((BLOCKS * 4096 + 1048575) / 1048576))" >> "$E9810_OUT/fs_type.prop"
done

# TWRP for 9810 cannot run the upstream updater build; use the recovery-compatible one.
cp -a "$E9810_DIR/installer/update-binary" "$TMP_DIR/META-INF/com/google/android/update-binary"

# Run the layout check/repartition before the first image is written, hook the vendor
# boot fix in after the vendor image and give every block_image_update one retry
# (a single SD/OTG read error would otherwise abort mid-write).
UPDATER_SCRIPT="$TMP_DIR/META-INF/com/google/android/updater-script"
[ -f "$UPDATER_SCRIPT" ] && python3 - "$UPDATER_SCRIPT" "$SRC_DIR/target/$TARGET_CODENAME/installer/install-start.edify" <<'PY'
import re, sys
from pathlib import Path
p = Path(sys.argv[1]); s = p.read_text()
start = Path(sys.argv[2]).read_text()
if "prepare_layout.sh" not in s:
    i = s.find('ui_print("Patching ')
    if i < 0: raise SystemExit("first image patch not found")
    s = s[:i] + start + chr(10) + s[i:]
marker = 'abort("E2001: Failed to update vendor image.");'
fix = '''
ui_print("Applying Exynos9810 vendor boot fixes...");
run_program("/sbin/sh", "/tmp/exynos9810/vendor_bootfix.sh") == 0 ||
    abort("E9810: Failed to apply vendor boot fixes.");'''
if "vendor_bootfix.sh" not in s:
    i = s.find(marker)
    if i < 0: raise SystemExit("vendor image marker not found")
    s = s[:i + len(marker)] + fix + s[i + len(marker):]
pat = re.compile(r'(?P<c>block_image_update\("[^"]+/by-name/(?P<p>[A-Z]+)", [^\n]*\)) \|\|\n(?P<i>[ \t]*)abort\((?P<m>"E\d+: Failed to update \w+ image\.")\);')
if "retrying once" not in s:
    s, n = pat.subn(lambda m: f'{m["c"]} ||\n{m["i"]}(ui_print("Writing {m["p"]} failed, retrying once...");\n{m["i"]} {m["c"]}) ||\n{m["i"]}abort({m["m"]});', s)
    if not n: raise SystemExit("block_image_update calls not found")
s = s.replace('"/tmp/exynos9810/kernel.zip", "META-INF/com/google/android/*", "-d"', '"/tmp/exynos9810/kernel.zip", "-d"')
p.write_text(s)
PY
