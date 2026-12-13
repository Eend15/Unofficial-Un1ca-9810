# Copyright (c) 2026 UN1CA
# SPDX-License-Identifier: GPL-3.0-or-later

# Exynos9810 (Galaxy S9/S9+/Note9) conservative background cleanup.
#
# Keep services that participate in Wi-Fi diagnostics, Bluetooth/wearable
# discovery, Knox/Secure Folder, setup and Samsung account/cloud contracts.
# Only telemetry-only components and optional user apps belong here. All paths
# use the double-"system/" work-dir layout ($WORK_DIR/system/system/...),
# matching the existing entries in unica/debloat.sh.

# --- AR stickers / Sticker Center (user opted to remove) ---
# com.samsung.android.stickercenter -- Sticker Center (~150MB RSS when active)
# com.samsung.android.app.camera.sticker.facearavatar.preload -- AR avatar stickers
SYSTEM_DEBLOAT+="
system/app/StickerCenter
system/priv-app/StickerFaceARAvatar
"

# --- Pure telemetry / analytics (no user-facing feature) ---
# Keep Knox, Wi-Fi and BLE services: Secure Folder, Wi-Fi stability and
# Galaxy Watch/accessory discovery depend on parts of those stacks.
SYSTEM_DEBLOAT+="
system/system_ext/priv-app/GoogleFeedback
"

# --- Additional telemetry / diagnostics agents and idle apps (user-selected) ---
# (DAAgent kept: it is the Dual Messenger service, restored deliberately)
# com.samsung.oda.service                 -- Samsung diagnostics agent
# com.samsung.android.scpm                -- Samsung Cloud shared-UID anchor (keep)
# com.samsung.gpuwatchapp                 -- GPU usage telemetry
# com.samsung.android.app.sketchbook      -- Samsung SketchBook drawing app
SYSTEM_DEBLOAT+="
system/priv-app/OdaService
system/priv-app/GpuWatchApp
system/app/SketchBook
"

# --- Components for hardware the Exynos 9810 does not have ---
# com.samsung.sec.android.teegris.tui_service -- Trusted UI for Samsung's TEEgris TEE.
#     The 9810 runs Trustonic (/dev/mobicore, /dev/t-base-tui); with no TEEgris
#     socket the always-running service retried its connection every second.
# com.samsung.pregpudriver.ex2200, com.samsung.gamedriver.ex2200 -- updatable GPU
#     drivers for the Exynos 2200 (Xclipse); ro.gfx.driver.0 names the Mali G72 one.
# com.samsung.android.app.telephonyui.esimclient -- eSIM profiles; none of these phones has an eSIM.
SYSTEM_DEBLOAT+="
system/app/TEEgrisTuiService
system/priv-app/EsimClient
system/etc/permissions/privapp-permissions-com.samsung.android.app.telephonyui.esimclient.xml
system/etc/sysconfig/preinstalled-packages-com.samsung.sec.android.teegris.tui_service.xml
system/priv-app/DevGPUDriver-EX2200
system/priv-app/GameDriver-EX2200
"

# --- Samsung telemetry, OTA & carrier agents (confirmed ~450 MB RSS + background wakeups) ---
# com.sec.android.diagmonagent            -- Samsung diagnostics/analytics uploader (~120 MB RSS)
# com.sec.android.soagent                 -- Samsung OTA software update agent (unused on custom ROM)
# com.samsung.android.app.omcagent        -- Carrier OMC bloat installer (~125 MB RSS)
# com.samsung.android.sdm.config          -- Samsung Device Management carrier config (~122 MB RSS)
# com.samsung.android.rubin.app           -- Customization Service telemetry daemon
SYSTEM_DEBLOAT+="
system/priv-app/DiagMonAgent97
system/priv-app/SOAgent77
system/priv-app/OMCAgent5
system/priv-app/SDMConfig
system/priv-app/RubinVersion38
"

# --- Telemetry, promo and hardware-specific extras (no user-facing feature) ---
# com.samsung.android.dqagent             -- Device Quality Agent telemetry (unica lists the v36 folder)
# com.samsung.android.knox.analytics.uploader -- Knox analytics uploader only, Knox itself stays
# com.samsung.oda.agent                   -- companion of the OdaService diagnostics agent above
# com.samsung.android.warrantycare        -- warranty promo app
# com.samsung.android.app.paynow          -- Samsung Wallet quick pay, Wallet cannot run here
SYSTEM_DEBLOAT+="
system/priv-app/DeviceQualityAgent38
system/priv-app/knoxanalyticsagent
system/priv-app/OdaAgent
system/priv-app/WarrantyCare
system/priv-app/PayNow
"
# com.google.android.apps.aiwallpapers    -- Google generative wallpapers, needs on-device AI the 9810 lacks
# com.google.android.glasses.core         -- Android XR glasses companion core
# com.android.hotwordenrollment.*         -- "Hey Google" enrollment for the donor's Cortex-M55 DSP
# product is merged into system on the 9810, so these use the system path.
SYSTEM_DEBLOAT+="
system/product/priv-app/AiWallpaper
system/product/priv-app/AndroidGlassesCore
system/product/priv-app/HotwordEnrollmentOKGoogleEx4CORTEXM55
system/product/priv-app/HotwordEnrollmentXGoogleEx4CORTEXM55
"
