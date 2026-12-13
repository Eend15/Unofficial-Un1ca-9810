#!/system/bin/sh
# Samsung Health measures heart rate and SpO2 through the phone's HRM sensor
# (via HealthService). On Android 16 it needs the health.* heart rate/SpO2
# permissions, but its own request screen closes without granting them on the
# Exynos9810 port, so the measurement screen closed right after tapping "+".
# Grant them once per boot while Samsung Health is installed.

PKG=com.sec.android.app.shealth

# The package manager can still be busy right after boot (first boot most of all).
N=0
until pm path "$PKG" >/dev/null 2>&1; do
    N=$((N + 1))
    [ "$N" -ge 12 ] && exit 0
    sleep 10
done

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

exit 0
