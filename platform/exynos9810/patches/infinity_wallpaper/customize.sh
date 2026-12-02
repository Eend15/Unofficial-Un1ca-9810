# Galaxy S9 native 3D gyro Infinity Wallpapers (5 colors: Blue, Gold, Pink, Purple, Gray)
# + One UI 9 AODService_v80 transition stars bridge + S9AodWallpaperPolicy
PAYLOAD_DIR="${INFINITY_PAYLOAD_DIR:-}"
if [ -z "$PAYLOAD_DIR" ]; then
    for cand in \
        "$SRC_DIR/prebuilts/infinity_wallpaper/payload" \
        "$HOME/Unofficial-Un1ca-9810/unica/mods/s9_infinity_Wallpaper/payload"; do
        if [ -f "$cand/system/priv-app/SpriteWallpaper/SpriteWallpaper.apk" ] && \
           [ -f "$cand/system/priv-app/wallpaper-res/wallpaper-res.apk" ]; then
            PAYLOAD_DIR="$cand"
            break
        fi
    done
fi

if [ -n "$PAYLOAD_DIR" ]; then
    LOG_STEP_IN "- Installing native 3D gyro S9 Infinity wallpaper engine & 5-color catalog"
    for APP in SpriteWallpaper wallpaper-res; do
        CACHE="$APKTOOL_DIR/system/priv-app/$APP/$APP.apk"
        [ -d "$CACHE" ] && rm -rf -- "$CACHE"
        ADD_TO_WORK_DIR "$PAYLOAD_DIR" "system" \
            "system/priv-app/$APP/$APP.apk" 0 0 644 "u:object_r:system_file:s0"
        rm -rf -- "$WORK_DIR/system/system/priv-app/$APP/oat"
    done

    # Guard ACTION_UNLOCK against non-interactive screen-off events in One UI 9
    DECODE_APK "system" "system/priv-app/SpriteWallpaper/SpriteWallpaper.apk"
    python3 "$MODPATH/patch_oneui9_aod_stars.py" --sprite \
        "$APKTOOL_DIR/system/priv-app/SpriteWallpaper/SpriteWallpaper.apk" \
        || ABORT "Failed to patch SpriteWallpaper.apk for One UI 9 Home-to-AOD transition"

    # Enable INFINITY + fullscreen AOD transition stars floating features
    SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_LCD_CONFIG_AOD_FULLSCREEN" "1"
    SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_LOCKSCREEN_CONFIG_WALLPAPER_STYLE" "MOTION,INFINITY,VIDEO,INCONSISTENCY"
    SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_LOCKSCREEN_CONFIG_DEFAULT_WALLPAPER_STYLE" "INFINITY"
    LOG_STEP_OUT
else
    LOGW "Native S9 Infinity payload not found; keeping donor wallpaper-res.apk"
fi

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

unset PAYLOAD_DIR APP CACHE
