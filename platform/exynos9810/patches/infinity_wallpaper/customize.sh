# Galaxy S9 native 3D gyro Infinity Wallpapers (5 colors: Blue, Gold, Pink, Purple, Gray)
# followed by donor S24 FE wallpapers + One UI 9 AODService_v80 transition stars bridge + S9AodWallpaperPolicy
BLOBS="$SRC_DIR/platform/exynos9810/blobs/infinity_wallpaper"

LOG_STEP_IN "- Installing native 3D gyro S9 Infinity engine & merging 5 Infinity + S24 FE wallpapers"
CACHE="$APKTOOL_DIR/system/priv-app/SpriteWallpaper/SpriteWallpaper.apk"
[ -d "$CACHE" ] && rm -rf -- "$CACHE"
ADD_TO_WORK_DIR "$BLOBS" "system" \
    "system/priv-app/SpriteWallpaper/SpriteWallpaper.apk" 0 0 644 "u:object_r:system_file:s0" \
    || ABORT "Failed to add SpriteWallpaper.apk"
rm -rf -- "$WORK_DIR/system/system/priv-app/SpriteWallpaper/oat"

# Guard ACTION_UNLOCK against non-interactive screen-off events in One UI 9
DECODE_APK "system" "system/priv-app/SpriteWallpaper/SpriteWallpaper.apk"
python3 "$MODPATH/patch_oneui9_aod_stars.py" --sprite \
    "$APKTOOL_DIR/system/priv-app/SpriteWallpaper/SpriteWallpaper.apk" \
    || ABORT "Failed to patch SpriteWallpaper.apk for One UI 9 Home-to-AOD transition"

# Keep donor S24 FE wallpaper-res.apk and add only the 5 S9 Infinity videos + catalog entries first.
# The videos are stored in parts under 50 MB.
DECODE_APK "system" "system/priv-app/wallpaper-res/wallpaper-res.apk"
_WP_DIR="$APKTOOL_DIR/system/priv-app/wallpaper-res/wallpaper-res.apk"
for N in 1 2 3 4 5; do
    _VIDEO="$BLOBS/system/priv-app/wallpaper-res/video_00$N.mp4"
    [ -e "$_VIDEO.00" ] || ABORT "S9 Infinity video missing: ${_VIDEO//$SRC_DIR\//}"
    cat "$_VIDEO."[0-9][0-9] > "$_WP_DIR/res/raw/video_00$N.mp4" || ABORT "Failed to add video_00$N.mp4"
done
python3 "$MODPATH/merge_catalog.py" \
    "$_WP_DIR/res/raw/resources_info.json" \
    "$_WP_DIR/res/raw/E12-resources_info.json" \
    "$_WP_DIR/apktool.yml" \
    || ABORT "Failed to merge S9 Infinity + S24 FE wallpaper catalog"
unset _WP_DIR _VIDEO N
# The INFINITY + fullscreen AOD floating features are in platform/exynos9810/sff.sh
LOG_STEP_OUT

# Patch One UI 9's own AODService_v80.apk with the InfinityAodBridge transition stars hooks
if [ -f "$WORK_DIR/system/system/priv-app/AODService_v80/AODService_v80.apk" ]; then
    LOG_STEP_IN "- Porting S9 AOD transition stars bridge to One UI 9 AODService_v80.apk"
    DECODE_APK "system" "system/priv-app/AODService_v80/AODService_v80.apk"
    python3 "$MODPATH/patch_oneui9_aod_stars.py" \
        "$APKTOOL_DIR/system/priv-app/AODService_v80/AODService_v80.apk" \
        "$MODPATH/aod/InfinityAodBridge.smali" \
        || ABORT "Failed to patch One UI 9 AODService_v80.apk for AOD transition stars"
    LOG_STEP_OUT
fi

# Show the lock screen wallpaper on the AOD only for the Infinity videos. This ran as a root
# app_process daemon in the su domain, which cannot start under Enforcing; system_server now
# re-checks the lock wallpaper whenever it saves wallpaper settings or switches user.
LOG_STEP_IN "- Adding the Infinity AOD wallpaper policy to WallpaperManagerService"
WMS="smali_classes2/com/android/server/wallpaper/WallpaperManagerService.smali"
SMALI_PATCH "system" "system/framework/services.jar" "$WMS" "replace" \
    'saveSettingsLocked(II)V' \
    'new-instance v0, Lcom/android/server/utils/TimingsTraceAndSlog;' \
    '    iget-object v0, p0, Lcom/android/server/wallpaper/WallpaperManagerService;->mContext:Landroid/content/Context;\n\n    invoke-static {v0}, Lcom/android/server/wallpaper/UnicaAodWallpaperPolicy;->schedule(Landroid/content/Context;)V\n\n    new-instance v0, Lcom/android/server/utils/TimingsTraceAndSlog;' \
    || ABORT "Failed to hook WallpaperManagerService.saveSettingsLocked"
SMALI_PATCH "system" "system/framework/services.jar" "$WMS" "replace" \
    'switchUser(ILandroid/os/IRemoteCallback;)V' \
    'move-object/from16 v0, p0' \
    '    move-object/from16 v0, p0\n\n    iget-object v1, v0, Lcom/android/server/wallpaper/WallpaperManagerService;->mContext:Landroid/content/Context;\n\n    invoke-static {v1}, Lcom/android/server/wallpaper/UnicaAodWallpaperPolicy;->schedule(Landroid/content/Context;)V' \
    || ABORT "Failed to hook WallpaperManagerService.switchUser"
# The merged catalog pairs the lock screen with the home live wallpaper. For a paired
# lock wallpaper the factory default sets a null component, which Android 17's
# WallpaperData.setDescription rejects: system_server then crashes on every first boot
# (wiped data). A paired lock wallpaper has no component of its own, so skip that call.
SWMS="smali_classes2/com/samsung/android/server/wallpaper/SemWallpaperManagerService.smali"
SMALI_PATCH "system" "system/framework/services.jar" "$SWMS" "replace" \
    'setFactoryDefaultWallpaper(IILcom/android/server/wallpaper/WallpaperData;Lcom/android/server/wallpaper/WallpaperData;)V' \
    'invoke-virtual {p3, p4}, Lcom/android/server/wallpaper/WallpaperData;->setWallpaperComponent(Landroid/content/ComponentName;)V' \
    'nop' \
    || ABORT "Failed to patch SemWallpaperManagerService.setFactoryDefaultWallpaper"
SWMS_FILE="$(find "$APKTOOL_DIR/system/framework/services.jar" -path "*/com/samsung/android/server/wallpaper/SemWallpaperManagerService.smali" | head -n 1)"
! awk '/^\.method.*setFactoryDefaultWallpaper\(IIL/,/^\.end method/' "$SWMS_FILE" \
    | grep -q 'invoke-virtual {p3, p4}, Lcom/android/server/wallpaper/WallpaperData;->setWallpaperComponent' \
    || ABORT "SemWallpaperManagerService still sets a null lock wallpaper component"
unset SWMS SWMS_FILE
cp -f "$MODPATH/services/UnicaAodWallpaperPolicy.smali" \
    "$APKTOOL_DIR/system/framework/services.jar/smali_classes2/com/android/server/wallpaper/UnicaAodWallpaperPolicy.smali" \
    || ABORT "Failed to add UnicaAodWallpaperPolicy"
unset WMS
LOG_STEP_OUT

unset BLOBS CACHE
