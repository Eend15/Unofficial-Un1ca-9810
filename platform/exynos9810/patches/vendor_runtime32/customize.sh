# The One UI 9 donor is 64-bit only, while the 9810 vendor keeps 32-bit services.
# Stage their missing Android 17 runtime dependencies and a private, target-tested
# graphics pair for the legacy OMX service. Its search paths are added at post-fs.
SRC="$SRC_DIR/platform/exynos9810/blobs/runtime32-src"

LOG_STEP_IN "- Staging private 32-bit vendor runtime"
ADDED="$(python3 "$SRC_DIR/platform/exynos9810/tools/stage_runtime32.py" "$WORK_DIR/vendor" \
    "$SRC/linker" "$SRC/lib" --omx-compat "$SRC/vndk33/libui.so" "$SRC/omx/libnativewindow.so")" \
    || ABORT "32-bit runtime staging failed"
while IFS= read -r rel; do
    case "$rel" in
        bin/linker32) SET_METADATA "vendor" "$rel" 0 2000 755 "u:object_r:vendor_file:s0" ;;
        lib/runtime32|lib/runtime32/omx) SET_METADATA "vendor" "$rel" 0 0 755 "u:object_r:vendor_file:s0" ;;
        *) SET_METADATA "vendor" "$rel" 0 0 644 "u:object_r:vendor_file:s0" ;;
    esac
done <<< "$ADDED"

mkdir -p "$WORK_DIR/vendor/bin" "$WORK_DIR/vendor/etc/init"
cp "$SRC_DIR/platform/exynos9810/patches/vendor_runtime32/un1ca_runtime32_linkerconfig.sh" \
    "$WORK_DIR/vendor/bin/un1ca_runtime32_linkerconfig.sh"
cp "$SRC_DIR/platform/exynos9810/patches/vendor_runtime32/un1ca_runtime32.rc" \
    "$WORK_DIR/vendor/etc/init/un1ca_runtime32.rc"
SET_METADATA "vendor" "bin/un1ca_runtime32_linkerconfig.sh" 0 2000 755 "u:object_r:vendor_file:s0"
SET_METADATA "vendor" "etc/init/un1ca_runtime32.rc" 0 0 644 "u:object_r:vendor_configs_file:s0"
# The vendor OMX core (libstagefright_omx_vendor) links the vendor copy of libstagefright_foundation,
# while the soft and Exynos OMX plugins link the staged Android 17 one. Two copies in one process
# each have their own empty AString, so AString::append from one realloc'ed the other's static
# string and media.codec aborted on its first component ("misaligned pointer when reallocating").
# The staged copy exports every symbol the vendor users need; link the vendor name to it so the
# linker finds the already loaded library by inode and keeps a single copy.
[ -f "$WORK_DIR/vendor/lib/runtime32/libstagefright_foundation.so" ] \
    || ABORT "runtime32 libstagefright_foundation.so missing"
ln -sfn runtime32/libstagefright_foundation.so "$WORK_DIR/vendor/lib/libstagefright_foundation_vendor.so"
# The script runs as init, which may not exec a shell or rewrite /linkerconfig under Enforcing.
python3 "$SRC_DIR/platform/exynos9810/tools/add_sepolicy_rules.py" "$WORK_DIR/system/system/system_ext/etc/selinux" \
    "$SRC_DIR/platform/exynos9810/patches/vendor_runtime32/un1ca_runtime32.cil" \
    || ABORT "Failed to add the runtime32 SELinux rules"
# Fix 32-bit vendor AIDL registration & lookup (e.g. ISehBluetoothAudioProviderFactory/default in android.hardware.audio.service):
# 1. Android 17 inserted getService2 (0x2) and checkService2 (0x4) in IServiceManager.aidl, shifting all 13 subsequent
#    transaction codes (+1 for checkService, +2 for addService..getServiceDebugInfo). Apply in reverse order to avoid collisions.
# 2. android.hardware.audio.service called ProcessState::initWithDriver("/dev/vndbinder"), hijacking libbinder.so's singleton
#    away from /dev/binder (servicemanager) so libbinder_ndk's AServiceManager_addService failed with status=-129.
HEX_PATCH "$WORK_DIR/vendor/lib/runtime32/libbinder.so" "01684f690e210094b847" "01684f6910210094b847" # getServiceDebugInfo 0xe->0x10
HEX_PATCH "$WORK_DIR/vendor/lib/runtime32/libbinder.so" "002100910d21b04750b1" "002100910f21b04750b1" # tryUnregisterService 0xd->0xf
HEX_PATCH "$WORK_DIR/vendor/lib/runtime32/libbinder.so" "002100910c21b04750b1" "002100910e21b04750b1" # registerClientCallback 0xc->0xe
HEX_PATCH "$WORK_DIR/vendor/lib/runtime32/libbinder.so" "002100910b21b84750b1" "002100910d21b84750b1" # getConnectionInfo 0xb->0xd
HEX_PATCH "$WORK_DIR/vendor/lib/runtime32/libbinder.so" "002100910a21b84750b1" "002100910c21b84750b1" # getUpdatableNames 0xa->0xc
HEX_PATCH "$WORK_DIR/vendor/lib/runtime32/libbinder.so" "002100910921b84750b1" "002100910b21b84750b1" # updatableViaApex 0x9->0xb
HEX_PATCH "$WORK_DIR/vendor/lib/runtime32/libbinder.so" "002100910821b84750b1" "002100910a21b84750b1" # getDeclaredInstances 0x8->0xa
HEX_PATCH "$WORK_DIR/vendor/lib/runtime32/libbinder.so" "002100910721b84750b1" "002100910921b84750b1" # isDeclared 0x7->0x9
HEX_PATCH "$WORK_DIR/vendor/lib/runtime32/libbinder.so" "002100910621b04750b1" "002100910821b04750b1" # unregisterForNotifications 0x6->0x8
HEX_PATCH "$WORK_DIR/vendor/lib/runtime32/libbinder.so" "002100910521b04750b1" "002100910721b04750b1" # registerForNotifications 0x5->0x7
HEX_PATCH "$WORK_DIR/vendor/lib/runtime32/libbinder.so" "002100910421b84750b1" "002100910621b84750b1" # listServices 0x4->0x6
HEX_PATCH "$WORK_DIR/vendor/lib/runtime32/libbinder.so" "002100910321b04750b1" "002100910521b04750b1" # addService 0x3->0x5
HEX_PATCH "$WORK_DIR/vendor/lib/runtime32/libbinder.so" "002100910221b84750b1" "002100910321b84750b1" # checkService 0x2->0x3
HEX_PATCH "$WORK_DIR/vendor/bin/hw/android.hardware.audio.service" \
    "2f6465762f766e6462696e64657200" \
    "2f6465762f62696e64657200000000"

# Skip 5-second blocking AServiceManager_getService("ISehCodecSolution/default") on /dev/vndbinder
# when secmm.codecsolution.ready=1; prevents GraphicBufferSource / MotionPhoto 5s compose timeout.
HEX_PATCH "$WORK_DIR/vendor/lib/libcodecsolutionhelper_vendor.so" "9df81000312819d10020" "9df81000312819e00020"
HEX_PATCH "$WORK_DIR/vendor/lib64/libcodecsolutionhelper_vendor.so" "e88340391fc50071a1020054" "e88340391fc5007115000014"

# The legacy OMX encoders send recording through ACodec::reconfigEncoder4OtherApps, which the
# Codec2-only donor never reaches. It freads 512 bytes into a 255-byte buffer, so FORTIFY aborts
# mediaserver on every hardware recording (UHD 60 "Kan opname niet opslaan"). Read at most 254 bytes.
# The same code exists twice in the library.
HEX_PATCH "$WORK_DIR/system/system/lib64/libstagefright.so" "2100805202408052e30314aa" "21008052c21f8052e30314aa"
HEX_PATCH "$WORK_DIR/system/system/lib64/libstagefright.so" "2100805202408052e30314aa" "21008052c21f8052e30314aa"

LOG_STEP_OUT
