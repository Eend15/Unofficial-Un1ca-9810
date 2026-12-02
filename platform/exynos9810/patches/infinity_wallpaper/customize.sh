# Galaxy S9 Infinity Wallpapers (5 colors) + donor S24 FE static wallpapers
# Videos are NOT committed to git; provide them via INFINITY_VIDEOS_DIR or local prebuilts.
VIDEOS_DIR="${INFINITY_VIDEOS_DIR:-}"
if [ -z "$VIDEOS_DIR" ]; then
    for cand in         "$SRC_DIR/prebuilts/infinity_wallpaper"         "$HOME/Unofficial-Un1ca-9810/unica/mods/s9_infinity_Wallpaper/source/videos"         "$HOME/.cache/a17/inf/videos"; do
        if [ -f "$cand/video_001.mp4" ]; then
            VIDEOS_DIR="$cand"
            break
        fi
    done
fi

if [ -n "$VIDEOS_DIR" ] && [ -f "$VIDEOS_DIR/video_001.mp4" ]; then
    LOG_STEP_IN "- Adding Galaxy S9 Infinity wallpapers to wallpaper-res.apk"
    DECODE_APK "system" "system/priv-app/wallpaper-res/wallpaper-res.apk"
    WRES_DEC="$APKTOOL_DIR/system/priv-app/wallpaper-res/wallpaper-res.apk"

    for i in 001 002 003 004 005; do
        if [ -f "$VIDEOS_DIR/video_${i}.mp4" ]; then
            cp -f "$VIDEOS_DIR/video_${i}.mp4" "$WRES_DEC/res/raw/video_${i}.mp4"
        fi
    done

    # Keep MP4 videos uncompressed in APK so MediaExtractor can seek directly
    if ! grep -q -- "- mp4" "$WRES_DEC/apktool.yml"; then
        sed -i '/doNotCompress:/a\- mp4' "$WRES_DEC/apktool.yml"
    fi

    python3 "$MODPATH/merge_catalog.py" "$WRES_DEC/res/raw/resources_info.json"         || ABORT "Failed to merge Infinity wallpaper catalog"

    # Enable INFINITY wallpaper style in floating_feature.xml
    CUR_STYLE="$(GET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_LOCKSCREEN_CONFIG_WALLPAPER_STYLE" 2>/dev/null || true)"
    if [[ "$CUR_STYLE" != *"INFINITY"* ]]; then
        if [ -n "$CUR_STYLE" ]; then
            SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_LOCKSCREEN_CONFIG_WALLPAPER_STYLE" "${CUR_STYLE},INFINITY"
        else
            SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_LOCKSCREEN_CONFIG_WALLPAPER_STYLE" "MOTION,INFINITY,VIDEO"
        fi
    fi
    SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_LOCKSCREEN_CONFIG_DEFAULT_WALLPAPER_STYLE" "INFINITY"
    LOG_STEP_OUT
else
    LOGW "Infinity wallpaper videos (video_001..005.mp4) not found; keeping donor S24 FE wallpaper-res.apk"
fi

unset VIDEOS_DIR WRES_DEC CUR_STYLE
