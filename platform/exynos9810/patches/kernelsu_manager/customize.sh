# The unica/mods/preload module registers everything under /system/preload (metadata + vpl_apks_count_list.txt).
# Keep the package-style folder name: https://github.com/tiann/KernelSU/issues/886
LOG "- Downloading KernelSU Next manager"
DOWNLOAD_FILE "https://github.com/KernelSU-Next/KernelSU-Next/releases/download/v3.4.0/KernelSU_Next_v3.4.0_33294-release.apk" \
    "$WORK_DIR/system/system/preload/KernelSU-Next/com.rifsxd.ksunext-mesa==/base.apk"
