# The ROM patches inspect $WORK_DIR/kernel/boot.img (sdFAT, ksmbd, kernel version, battery
# and usb_notify drivers). On 9810 that is the unused stock kernel, and its Samsung header
# (DTB size stored in the header_version field) cannot be parsed by unpack_bootimg.
# Build the real boot image instead: the DS-ACK kernel of this device + the 9810 ramdisk.
# The installer still writes the ramdisk and installs the kernel zip on the phone.
case "$TARGET_CODENAME" in
    starlte) MODEL="G960F" ;;
    star2lte) MODEL="G965F" ;;
    crownlte) MODEL="N960F" ;;
    *) ABORT "Unknown Exynos9810 target: $TARGET_CODENAME" ;;
esac
: "${EXYNOS9810_KERNEL_VARIANT:=$(. "$SRC_DIR/platform/exynos9810/config.sh" > /dev/null 2>&1; echo "$EXYNOS9810_KERNEL_VARIANT")}"
case "$EXYNOS9810_KERNEL_VARIANT" in
    Enforcing-KernelSU) KERNEL_NAME="Enforcing-KernelSU-Next-v3.4.0-legacy-SuSFS-$TARGET_OS_FILE_SYSTEM_TYPE" ;;
    *) KERNEL_NAME="$EXYNOS9810_KERNEL_VARIANT-$TARGET_OS_FILE_SYSTEM_TYPE" ;;
esac
KERNEL_ZIP="${EXYNOS9810_KERNEL_ZIP:-$SRC_DIR/platform/exynos9810/prebuilt/DS-ACK-V1.14-21.11.2026-$KERNEL_NAME-dtb.zip}"
[ -f "$KERNEL_ZIP" ] || ABORT "Kernel zip not found: $KERNEL_ZIP"

T="$(mktemp -d)"
LOG "- Building boot.img from $(basename "$KERNEL_ZIP") ($MODEL)"
unzip -p "$KERNEL_ZIP" "floyd/G960F-kernel" > "$T/kernel"
if [[ "$MODEL" != "G960F" ]]; then
    unzip -p "$KERNEL_ZIP" "floyd/$MODEL-kernel" > "$T/kernel.patch"
    EVAL "bspatch \"$T/kernel\" \"$T/kernel.$MODEL\" \"$T/kernel.patch\"" || ABORT "bspatch failed for $MODEL"
    mv -f "$T/kernel.$MODEL" "$T/kernel"
fi
python3 - "$SRC_DIR/platform/exynos9810/installer/ramdisk.img" "$T" <<'PY' || ABORT "Cannot read the 9810 ramdisk"
import struct, sys
d = open(sys.argv[1], "rb").read()
ks, ka, rs, ra = struct.unpack_from("<4I", d, 8)
page = struct.unpack_from("<I", d, 36)[0]
off = page + ((ks + page - 1) // page) * page
open(sys.argv[2] + "/ramdisk", "wb").write(d[off:off + rs])
open(sys.argv[2] + "/cmdline", "w").write(d[64:64 + 512].split(b"\0")[0].decode(errors="ignore"))
PY
EVAL "mkbootimg --header_version 0 --kernel \"$T/kernel\" --ramdisk \"$T/ramdisk\" --base 0x10000000 \
    --kernel_offset 0x00008000 --ramdisk_offset 0x01000000 --tags_offset 0x00000100 --pagesize 2048 \
    --cmdline \"$(cat "$T/cmdline")\" -o \"$WORK_DIR/kernel/boot.img\"" || ABORT "mkbootimg failed"
rm -rf "$T"
