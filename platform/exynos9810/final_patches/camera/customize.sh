LOG_STEP_IN "- Adapting One UI 9.0 SamsungCamera & Motion Photo for Exynos9810"

DECODE_APK "system" "system/priv-app/SamsungCamera/SamsungCamera.apk"
python3 "$MODPATH/patch_oneui9_camera.py" \
    "$APKTOOL_DIR/system/priv-app/SamsungCamera/SamsungCamera.apk" "$TARGET_CODENAME" \
    || ABORT "One UI 9 camera patch failed"

python3 "$MODPATH/aperture/patch_oneui9_aperture.py" \
    "$APKTOOL_DIR/system/priv-app/SamsungCamera/SamsungCamera.apk" \
    || ABORT "One UI 9 Dual Aperture patch failed"

python3 "$MODPATH/qhd/patch_oneui9_qhd.py" \
    "$APKTOOL_DIR/system/priv-app/SamsungCamera/SamsungCamera.apk" \
    || ABORT "One UI 9 QHD video size patch failed"

# Ensure Exynos9810 camera floating features (single_bokeh.samsung.v2, image_codec.samsung.v2, etc.)
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_CAMERA_CONFIG_VENDOR_LIB_INFO" \
    "beauty.samsung.v4,face_landmark.arcsoft.v2_1,facial_attribute.samsung.v1,smart_scan.samsung.v2,selfie_correction.samsung.v1,swuwdc.arcsoft.v1,event_detection.samsung.v2,single_bokeh.samsung.v2,dual_bokeh.samsung.v1_1,super_night.mpi.v2,food.samsung.v1,localtm.samsung.v1_1,image_codec.samsung.v2"
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_CAMERA_CONFIG_QRCODE_INTERVAL" "250"
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_CAMERA_CONFIG_PERSONALIZATION" "NaturalBright"
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_CAMERA_CONFIG_LLHDR_PROCESSING_TIMEOUT" "2000"
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_CAMERA_CONFIG_MEMORY_USAGE_LEVEL" "3"
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_CAMERA_SUPPORT_AVATAR" "FALSE"
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_CAMERA_SUPPORT_DOWNLOAD_EFFECT" "FALSE"

# Clean Portrait mode (no dual-lens zoom pills) + SUPPORT_LIVE_BLUR=false
CAM_XML="$WORK_DIR/system/system/cameradata/camera-feature.xml"
if [ -f "$CAM_XML" ]; then
    if ! grep -q "SUPPORT_LIVE_BLUR" "$CAM_XML"; then
        sed -i '/SUPPORT_CONTROL_VIDEO_BOKEH_EFFECT_IN_RECORDING/a\    <local name="SUPPORT_LIVE_BLUR" value="false"/>' "$CAM_XML"
    fi
    for KEY in SUPPORT_LIVE_FOCUS_LENS_TYPE_CHANGE SUPPORT_DUAL_BOKEH_EFFECT SUPPORT_LIVE_FOCUS_BACK_CAMERA_ANGLE_CHANGE_BY_ZOOM SUPPORT_VIDEO_BOKEH_LENS_TYPE_CHANGE; do
        sed -i "s|<local name=\"$KEY\" value=\"true\"/>|<local name=\"$KEY\" value=\"false\"/>|g" "$CAM_XML"
    done
fi

# Keep the donor Android 17 MotionPhoto app and JNI libraries. The N770 payload
# in platform/exynos9810/blobs/motionphoto targets older Android and its JNI
# library imports a BufferItemConsumer symbol removed from Android 17.

LOG_STEP_OUT
