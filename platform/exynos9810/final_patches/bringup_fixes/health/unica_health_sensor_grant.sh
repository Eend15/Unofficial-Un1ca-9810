#!/system/bin/sh
# Samsung Health measures heart rate and SpO2 through the phone's HRM sensor
# (via HealthService). It still asks for BODY_SENSORS next to the health.*
# heart rate/SpO2 permissions, but Android 17 no longer offers BODY_SENSORS in
# the request dialog, so the dialog closes without granting anything and the
# measurement screen closes right after tapping "+".
# Samsung Health is usually installed from the store after setup, so keep
# watching and grant the permissions whenever it is installed or reinstalled.

PKG=com.sec.android.app.shealth
DONE=""

grant_all()
{
    for PERM in \
        android.permission.BODY_SENSORS \
        android.permission.BODY_SENSORS_BACKGROUND \
        android.permission.ACTIVITY_RECOGNITION \
        android.permission.POST_NOTIFICATIONS \
        android.permission.health.READ_HEART_RATE \
        android.permission.health.WRITE_HEART_RATE \
        android.permission.health.READ_OXYGEN_SATURATION \
        android.permission.health.WRITE_OXYGEN_SATURATION; do
        for TRY in 1 2 3; do
            OUT="$(pm grant "$PKG" "$PERM" 2>&1)" && break
            case "$OUT" in
                # Samsung Health does not ask for every one of these in each version.
                *"has not requested"*|*"not a changeable"*|*"Unknown permission"*) break ;;
            esac
            sleep 5
        done
        log -t unica_health "$PERM: ${OUT:-granted}"
    done
}

# pm is a thin wrapper around "cmd package", so polling it is cheap.
# The APK path changes on every install and update, grant again when it does.
while true; do
    APK="$(pm path "$PKG" 2>/dev/null)"
    if [ -n "$APK" ] && [ "$APK" != "$DONE" ]; then
        grant_all
        DONE="$APK"
    fi
    sleep 60
done
