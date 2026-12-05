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

# Infinity wallpapers: blue Infinity as the default wallpaper and the fullscreen AOD
# needed for the stars transition (patches/infinity_wallpaper)
SEC_FLOATING_FEATURE_LCD_CONFIG_AOD_FULLSCREEN=1
SEC_FLOATING_FEATURE_LOCKSCREEN_CONFIG_WALLPAPER_STYLE=MOTION,INFINITY,VIDEO,INCONSISTENCY
SEC_FLOATING_FEATURE_LOCKSCREEN_CONFIG_DEFAULT_WALLPAPER_STYLE=INFINITY
