#!/system/bin/sh
# Infinity wallpaper defaults. Runs as the shell user; the AOD wallpaper policy itself
# lives in system_server (UnicaAodWallpaperPolicy).
# Do not override a user who has disabled home-screen motion.
if [ "$(settings get system infinity_motion_effect)" = null ]; then
    settings put system infinity_motion_effect 1
fi
settings put system support_aod_infinity 1
