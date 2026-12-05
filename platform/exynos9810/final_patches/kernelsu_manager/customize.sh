# Runs as a final patch: the ROM debloat list removes /system/preload after the
# platform patches, which dropped the manager from earlier builds.
# Keep the package-style folder name: https://github.com/tiann/KernelSU/issues/886
KSU_REL="system/preload/KernelSU-Next/com.rifsxd.ksunext-mesa==/base.apk"
LOG "- Downloading KernelSU Next manager"
DOWNLOAD_FILE "https://github.com/KernelSU-Next/KernelSU-Next/releases/download/v3.4.0/KernelSU_Next_v3.4.0_33294-release.apk" \
    "$WORK_DIR/system/$KSU_REL"

# Register it like the preload module does for its apps
SET_METADATA "system" "system/preload" 0 0 755 "u:object_r:system_file:s0"
SET_METADATA "system" "system/preload/KernelSU-Next" 0 0 755 "u:object_r:system_file:s0"
SET_METADATA "system" "system/preload/KernelSU-Next/com.rifsxd.ksunext-mesa==" 0 0 755 "u:object_r:system_file:s0"
SET_METADATA "system" "$KSU_REL" 0 0 644 "u:object_r:system_file:s0"
if ! grep -qF "$KSU_REL" "$WORK_DIR/system/system/etc/vpl_apks_count_list.txt"; then
    echo "$KSU_REL" >> "$WORK_DIR/system/system/etc/vpl_apks_count_list.txt"
fi
unset KSU_REL
