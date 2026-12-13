# Copyright (c) 2026 Eend15
# SPDX-License-Identifier: GPL-3.0-or-later

# SEC Floating Feature configuration file for Exynos9810 devices

# One UI 9 only takes the Power + Volume down screenshot chord on side-key devices
SEC_FLOATING_FEATURE_SETTINGS_SUPPORT_FUNCTION_KEY_MENU=TRUE
SEC_FLOATING_FEATURE_BIXBY_SUPPORT_LONG_KEY_SERVICE=FALSE

# Enable Samsung Accessory / LED Cover menu in Settings
SEC_FLOATING_FEATURE_SETTINGS_SUPPORT_ACCESSORY=TRUE
SEC_FLOATING_FEATURE_FRAMEWORK_CONFIG_NFC_LED_COVER_LEVEL=50

# Enable native pressure-sensitive Home button settings (hard press vibration intensity)
SEC_FLOATING_FEATURE_FRAMEWORK_CONFIG_NAVIGATION_BAR_THEME=SupportLightNavigationBar|SupportCustomBgColor|SupportNaviBarRemoteView|SupportForceTouch

# Iris registration: colour front camera preview with the normal two circle guide
# (without it the scanner shows the monochrome IR preview with the "robotic" mask)
SEC_FLOATING_FEATURE_CAMERA_CONFIG_IRIS_OPERATION=RGB

# Infinity wallpapers: blue Infinity as the default wallpaper. Fullscreen AOD stays off
# as on the stock S9: with it the panel flickers or goes black and the AOD brightness
# does not drop. The stars play as a screen-off transition (patches/infinity_wallpaper).
SEC_FLOATING_FEATURE_LCD_CONFIG_AOD_FULLSCREEN=0
SEC_FLOATING_FEATURE_LOCKSCREEN_CONFIG_WALLPAPER_STYLE=MOTION,INFINITY,VIDEO,INCONSISTENCY
SEC_FLOATING_FEATURE_LOCKSCREEN_CONFIG_DEFAULT_WALLPAPER_STYLE=INFINITY

# Settings > Display > Touch sensitivity (for screen protectors). The S9 stock list has no such key, so the
# donor's TRUE was dropped; sec_ts glove_mode drives it and works on all three models.
SEC_FLOATING_FEATURE_SETTINGS_SUPPORT_TOUCH_SENSTIVITY_MATERIAL=TRUE
