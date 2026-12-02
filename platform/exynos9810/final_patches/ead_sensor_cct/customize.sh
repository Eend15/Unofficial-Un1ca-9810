if [ -f "$WORK_DIR/system/system/priv-app/EnvironmentAdaptiveDisplay/EnvironmentAdaptiveDisplay.apk" ]; then
    APPLY_PATCH "system" "system/priv-app/EnvironmentAdaptiveDisplay/EnvironmentAdaptiveDisplay.apk" \
        "$MODPATH/EnvironmentAdaptiveDisplay.apk/0001-Use-light-sensor-CCT-instead-of-front-camera.patch"
fi
