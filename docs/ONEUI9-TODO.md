# One UI 9 / Android 17 QPR1 on Exynos 9810 — owner's task list

Source: owner, 2026-11-30. Work patch by patch, fix in source, verify live on the S9+ (no full build unless the
owner asks). Status: `[ ]` open, `[~]` in progress, `[x]` done (verified live), `[s]` fixed in source, needs build.

## Base
- [~] Re-adapt all official UN1CA patches + mods for 9810 (S9/S9+/Note9) on Android 17 QPR1 — inventory and
      device-wide verify sweep done (see `docs/UPSTREAM-DELTA.md`, `docs/DEFERRED.md`)
- [~] Fix all background crashes / everything broken in the background
  - [s] SDHMS crash loop (`OverheatComplexType.DEX`): `<DEX>` removed from `unica/patches/dvfs/assets/siop_default.xml` (live verified: 0 crashes)
  - [s] `sead` (EAD) crash loop (`NumberFormatException "0.98"`): paradigm takes the Android 17 S24+ EAD apk (live verified: 0 crashes)
  - [x] `smartsuggestions:moneta` crash (`migration from 106 to 61`): `knowledge-basicdomain.db` was created by the donor's
        newer SmartSuggestions on an earlier test build (Room identity hash only in the S24 FE apk); upstream paradigm pins
        7.1.05.0 (schema 61) on purpose. Not a ROM bug, a clean flash never hits it; stale DB removed live, 0 crashes after reboot
  - [ ] dropbox `system_app_crash` backlog, 1 ANR, `system_server_native_crash` (5)
  - [s] SecSettings `SecAdaptiveDisplaySettings.onResume()` verifier error (`v3 ... expected Boolean`): the paradigm EAD
        patch passed `v3` as `notifyForDescendants`, but on Android 17 `v3` holds the blue-light observer → `const/4 v3, 0x0`
        added in `unica/mods/paradigm/ead_resolution` (live verified: 0 verify errors, Screen mode page opens)
- [~] Battery drain — the two crash loops above were the main cause (system_server 76% → 7% CPU, discharging on USB → charging); re-measure idle drain
- [ ] RAM usage + performance, debloat more without losing functionality
  - [s] Google Meet (`product/app/Duo`) debloated in `target/{starlte,star2lte,crownlte}/debloat.sh` (live verified)
- [ ] Smooth like UN1CA One UI 8 (9810)

## Settings / UI
- [s] Disable the 120 Hz option ("Vloeiende beweging") in Settings (panel is 60 Hz): the regenerated resolution
      SecSettings patch imported the S24+ HFR values (`"3"`, `"24,…,120"`) into `SecDisplayUtils`, which blocked the
      `HFR_MODE` → `"0"` patch; those 4 hunks dropped (live verified: option gone from Display settings)
- [s] Parental controls ("Ouderlijk toezicht") crash: `ParentalCare` was debloated in `target/*/debloat.sh` but Settings binds
      to it (`NameNotFoundException com.samsung.android.app.parentalcare`) → kept (live verified: page opens)
- [x] Opening "Schermvergrendeling en biometrie" lags/freezes ~1 s — gone after the SDHMS + sead crash-loop fixes (system
      load); page opens in ~0.5 s. Side note: FaceService polls the S24 FE face HAL `vendor.samsung.hardware.biometrics.face@3.0`
      that the 9810 vendor doesn't have (`Face daemon was null, reconnecting`) → part of the face unlock port
- [s] Display density shrinking to 41 dpi after reboots (`platform/exynos9810/patches/display_density`, verified live)

## Connectivity
- [ ] Full mobile data — waiting for a SIM in the test phone (`gsm.sim.state=ABSENT`)
- [~] Bluetooth — turned itself off after enabling: Android 17 stack sends Broadcom DBFW+ vendor commands (0xFDF1) the
      BCM4361 never answers → HCI timeout → abort. Two hex patches in `unica/patches/bluetooth` (exynos9810), live
      verified via a temporary bind mount (`/system/etc/init/zz_un1ca_bt_livetest.rc` — remove after the next build):
      stays on, no restarts. Scan + pairing work (JBL Flip 7)
  - [ ] Bluetooth AUDIO (A2DP) crashes the stack on connect: `Check failed: btAudio != nullptr`. With a paired speaker in
        range this is a crash loop every ~13 s (battery!). Android 17 stack only
        speaks AOSP AIDL BluetoothAudio or Samsung HIDL `vendor.samsung.hardware.bluetooth.audio@2.1`; the N770F-based
        vendor only has Samsung AIDL `ISehBluetoothAudioProviderFactory` (loaded in the 32-bit audio HAL). Needs a bridge.
        Also needed: A2DP offload off — donor `product/etc/build.prop` sets `persist.bluetooth.samsung.a2dp_offload.cap`
        (remove) + `ro.bluetooth.a2dp_offload.supported=false` (live-tested, not yet in source)
- [~] NFC — `mState=on`, HAL running; tag/payment test pending

## Ports from the One UI 8 tree (`~/Unofficial-Un1ca-9810`), adapted for Android 17
- [ ] Fingerprint registration + swipe-to-enroll
- [ ] Iris scanner, face unlock, Intelligent Scan
- [ ] Wallpaper res (S9 infinity wallpapers) shipped with the ROM
- [ ] Modern One UI boot animation
- [ ] Camera: verify (Gemini port looks good)
