#!/system/bin/sh
# Infinity wallpaper defaults. Runs as the shell user.
# Do not override a user who has disabled home-screen motion.
if [ "$(settings get system infinity_motion_effect)" = null ]; then
    settings put system infinity_motion_effect 1
fi
settings put system support_aod_infinity 1
# Fullscreen AOD is off (the 9810 panel flickers or goes black with a fullscreen AOD);
# the Infinity stars play as a screen-off transition only. Clear the AOD wallpaper
# switch older builds turned on, or the AOD would keep drawing the wallpaper.
settings put system aod_show_lockscreen_wallpaper 0
