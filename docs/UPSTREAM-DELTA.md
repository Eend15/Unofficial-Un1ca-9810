# Changes to upstream UN1CA files

Everything Exynos9810-specific lives in `platform/exynos9810` and `target/{starlte,star2lte,crownlte}`.
Upstream files are only changed where unavoidable; each change is listed here so rebasing is easy.

| File | Change | Why |
|---|---|---|
| `unica/patches/bluetooth/customize.sh` | `EXTRACT_PAYLOAD`: when `/dev/loop-control` is missing, unpack with `scripts/internal/unpack_ext4_nomount.py` (debugfs) | WSL1 has no loop devices; the mount path is unchanged elsewhere |
| `unica/patches/bluetooth/customize.sh` | Bluetooth app folder found at build time (`$BT_APP_DIR`) instead of `Bluetooth@BP2A.250605.031.A3` | Android 17 bt apex uses `Bluetooth@CP2A.260605.016` |
| `unica/patches/bluetooth/customize.sh` | VaultKeeper hex patch `8856523948050037` -> `885652392a000014` | Same `tbnz` before `VaultKeeperManager::getInstance()`, new `ldrb` offset in the Android 17 `libbluetooth_jni.so` |

| `unica/patches/bluetooth/customize.sh` | Exynos9810 only: two `libbluetooth_jni.so` hex patches — vendor capabilities copied up to field 6 (DBFW/DBFW+ off) and the unconditional DBFW+ "LE connection fail debug" command (0xFDF1) skipped | BCM4361 never answers DBFW+ (0xFDF1) commands → HCI timeout → stack abort (error 225), Bluetooth turns itself off |
| `unica/patches/camera/customize.sh` | 32-bit `lib/libstagefright.so` model hex patch only when the file exists | Android 17 donor is 64-bit only |
| `unica/configs/essi.sh` | Now the Galaxy S24 FE (r12s) One UI 9 donor (`SM-S721B/EUX`, S721BXXSGEZK1) | This branch is Android 17; patches key on `essi` |
| `unica/patches/dvfs/assets/siop_default.xml` | Removed `<DEX formula="SKIN" temp="470" />` | Android 17 SDHMS dropped `OverheatComplexType.DEX` → `IllegalArgumentException: No enum constant …DEX` crash loop (~2/s, system_server CPU, battery drain) |
| `unica/patches/dvfs/customize.sh` | SDHMS Feature smali found by the source policy name instead of `smali/U1/w.smali` | Obfuscated name changes per build (`n5/i0` on S721BXXSGEZK1) |
| `unica/patches/ese/customize.sh` | `supportEseHal()` replace also matches `", eSE_COS: <name>"` | Android 17 keeps the COS name only in that log string |
| `unica/configs/essi.sh` | `SOURCE_EXTRA_FIRMWARES=("SM-S926B/EUX/35562236")` (Galaxy S24+, S926BXXSJEZK1) | Android 17 dynamic-resolution surfaceflinger/bootanimation source (see next row) |
| `unica/patches/product_feature/customize.sh` | DYN_RESOLUTION_CONTROL: on API 37+ take `surfaceflinger`/`bootanimation` from the first `SOURCE_EXTRA_FIRMWARES` entry instead of `b0sxxx`/`b0qxxx` | The b0s/b0q prebuilts are Android 16: their SF needs `configstore@1.1`, Android 16 `libprotobuf-cpp-lite.so` and has 34 symbols (libgui `ConsumerBase`, fmt v11, tracing_perfetto) Android 17 does not export → SF cannot link, zygote restart loop, RescueParty |
| `unica/patches/product_feature/customize.sh` | HFR mode on API 37+: replace in `VrrManager` constructor (`<init>(DisplayManager;ActionLogger;Map;List)V`) | Android 17 parses the HFR mode string once into `mHfrMode`; `isVariableRefreshRateSupported()` only reads the field |
| `unica/mods/paradigm/customize.sh` | Adaptive colour tone: on API 37+ `EnvironmentAdaptiveDisplay.apk` + privapp permissions from the first `SOURCE_EXTRA_FIRMWARES` entry (S24+) instead of `pa2qxxx` | The Android 16 apk reads `config_EadWhiteRGB_Offset*` via hard-coded framework-res IDs that are other arrays on Android 17 → `NumberFormatException "0.98"` → `sead` crash loop (~1.5/s) |
| `unica/mods/paradigm/customize.sh` | Semantic search version patch only when `Rune.smali` has an empty version string | One UI 9 donors with the feature already ship it (S24 FE: `"522"`) |
| `unica/mods/settings/port_target_sdk_android17.py` | Target-SDK bypass check rewritten register-safe: only `v0`, `p0` and three new registers (`invoke-static/range`) | The previous version overwrote live `v14` (and assumed `v1`=`this`) → `type Conflict` VerifyError in `InstallPackageHelper.preparePackage` → system_server crash loop |
| `unica/mods/paradigm/port_ead_settings_android17.py` | EAD default inserted with the System `SettingsState` in `v3` and only `v1`/`v4`–`v8` as scratch, scoped to `initAdvancedFeature()` | The previous version used `v2` (a String on Android 17) as the `SettingsState` and clobbered live `v9` → VerifyError in `SecUpgradeController` → system_server crash loop |
| `unica/mods/paradigm/ead_resolution/SecSettings.apk/0001-Add-Adaptive-color-tone-feature.patch` | `const/4 v3, 0x0` before the `ead_enabled` `registerContentObserver` in `SecAdaptiveDisplaySettings.onResume()` | The hunk relied on `v3` being a boolean; on Android 17 it holds `mBluelightFilterObserver` → dex2oat verification error in `onResume()` |
| `unica/mods/keybox/.../0001-Introduce-KeyboxImitationHooks.patch` | `IKeystoreService$Stub$Proxy` and `IKeystoreSecurityLevel$Stub$Proxy` hunks regenerated against the Android 17 donor (`--no-debug-info` decode); every hook placed in its method by name, unique labels `:unica_keybox_<method>` | Android 17 added AIDL methods, so the line-context hunks applied one method early (e.g. `onListEntriesBatched` inside `ungrant()V`) → `VerifyError` in zygote preload → zygote restart loop → RescueParty |
| `scripts/make_rom.sh`, `scripts/internal/apply_modules.sh` | `make_rom --resume` (`-r`): keep the work dir, skip modules with a success marker in `$WORK_DIR/.applied` | Restart at the failed module instead of a full rebuild |
| `scripts/internal/apply_modules.sh` | Skip modules listed in `platform/<platform>/skip_modules` or `target/<target>/skip_modules` | Lets a platform opt out of an upstream module without deleting it (9810: `unica/patches/fs`) |
| `unica/patches/legacy/customize.sh` | SamsungCamera.apk backports only warn in `--debug` builds (`APPLY_CAMERA_APP_PATCH`) | Bring-up: the Android 17 camera app no longer has the patched classes |
| `scripts/utils/module_utils.sh` | `APPLY_PATCH` returns early when the patch is already applied | Makes `make_rom --resume` safe inside a half-finished module |
| `unica/patches/legacy/customize.sh` | Every `APPLY_PATCH`/`SMALI_PATCH` runs through `DEBUG_TRY`: in `--debug` a non-fitting step warns and is listed in `$WORK_DIR/.deferred_patches` | Bring-up of the Android 17 donor; release builds still stop |
| `unica/patches/miscs/customize.sh` | Without `RescueParty.smali` (Android 17: CrashRecovery apex) set `persist.sys.disable_rescue=true` | Same goal, new location |
| `scripts/utils/smali_utils.sh` | On a resumed build (`UNICA_RESUME=true`) a `replace`/`replaceall` whose result is already present counts as applied | Resume inside a half-finished module |
| `unica/patches/miscs/smali/system/framework/services.jar/0001-Disable-vendor-mismatch-warning.patch` | Rebased on Android 17 (`ActivityManagerService$$ExternalSyntheticLambda7`), only drops the dialog post | Lambda numbering and construction changed |
| `scripts/utils/module_utils.sh` | New `DEBUG_TRY`: in `--debug` a failing patch step warns + is listed in `$WORK_DIR/.deferred_patches` | Shared by legacy and product_feature during the bring-up |
| `unica/patches/product_feature/customize.sh` | All `APPLY_PATCH`/`SMALI_PATCH` calls wrapped in `DEBUG_TRY` | Bring-up; release builds unchanged |
| `unica/patches/product_feature/customize.sh` | Rear fingerprint sensors use the side-sensor path without the JDM BiometricSetting (as in the One UI 8 tree); `SIDE_FP_FITS` skips the whole block in `--debug` when it does not fit | Galaxy S9 rear sensor; protects against half-applied removals |
| `scripts/utils/module_utils.sh`, `scripts/utils/smali_utils.sh` | `APPLY_PATCH` applies a copy remapped by `scripts/internal/remap_patch_dex.py`; `SMALI_PATCH` and new `SMALI_PATH` find a class in any `smali_classesN` folder | Donor builds move unchanged classes between dex files |
| `unica/patches/product_feature/resolution`, `audio/virtual_vib` | Android 17 patches from OneROM (DaDevMikey/OneROM `seventeen`, GPL-3.0): resolution framework/gamemanager/SecSettings, virtual vibration SecSettings + SecSoundPicker; Android 16-only follow-up steps removed | One UI 9 smali; credited |
| `unica/patches/product_feature/resolution/SecSettings.apk/0001-Enable-dynamic-resolution-control.patch` | Dropped the 4 `SecDisplayUtils` hunks that set `getHighRefreshRateSeamlessType`/`isSupportMaxHS60RefreshRate` to `"3"` and `getHighRefreshRateSupportedValues` to `"24,10,30,48,60,80,120"` | The patch was regenerated S24+ vs S24 FE and carried the S24+ adaptive-HFR values; they blocked the `HFR_MODE` `"2"`→`"0"` SMALI_PATCH, so Settings showed "Motion smoothness" on the 60 Hz panel (live verified: option gone) |
| `scripts/utils/module_utils.sh` | New `SMALI_SET_BOOL` (+ `scripts/internal/smali_set_bool.py`): sets a compiled-in boolean via a fresh register | CoreRune resolution flags without register-dependent patches |
| `unica/patches/saiv/customize.sh` | Image tagger `aig*` model folders copied only when the donor has them | Android 17 donors use a different SAIV model layout |
| `unica/patches/signature` | Android 17 patch: custom platform signatures handled inside `ScanPackageUtils` (getter + applyPolicy start/end), placeholder now in `getCustomPlatformSignatures()` | `InstallPackageHelper` was restructured in Android 17 |
| `unica/mods/blocklist` | services.jar patch replaced by `patch_blocklist.py` (name-based: block list path, always active, no shopdemo toggle) | Android 17 moved the LDU code; same behaviour |
| `unica/mods/csc` | Remote management tile hidden only when present; SecSettings network-speed CSC check patched via `patch_network_speed.py`; SystemUI `QpRune.QUICK_TILE_HIDE_FROM_BAR` set via `SMALI_SET_BOOL`; dropped obsolete SystemUI `BasicRune` patch; rebased Secure Folder quick-switch patch onto `SecureFolderAction.smali` | One UI 9 removed `STATUS_REAL_TIME_NETWORK_SPEED`, moved `hasPackage("com.samsung.android.aliveprivacy")` to `SecureFolderAction`, and changed SecSettings switch/register layouts |
| `unica/mods/daagent` | Rebased `0001-Allow-all-apps-in-Dual-Messenger.patch` onto One UI 9 `DAAgent.apk` (`DualAppProvider`, `WhiteListApps`, `DualAppIntentReceiver`, `DAUtility`) | One UI 9 register/label layout changes in `DAAgent.apk` |
| `unica/mods/deknox` | Ported to Android 17: dropped Android 16 `a54xnsxx` binary swaps and obsolete Knox SDP patches (removed upstream in One UI 9); adopted OneROM (`DaDevMikey/OneROM` `seventeen`, GPL-3.0, by ExtremeXT/Louis Poier/Ocin4ever) MDF/DualDAR/HDM/Blockchain/KnoxGuard/MPOS/SemService patches while keeping `KnoxCore`/`KPECore`/`knoxvpnproxyhandler`/`KmxService`/`WSM` intact for `knoxpatch` & Secure Folder; nullified `PermissionDataController` via `SMALI_PATCH` | Android 17 native binary compatibility + 0 missing-file warnings |
| `scripts/internal/create_target_files_zip.sh`, `gen_config_file.sh` | `TARGET_OS_BUILD_PRODUCT_PARTITION=false` merges product into /system/product before the images are built (`merge_product_into_system.sh`) | 9810 has no product partition |
| `unica/mods/deknox/customize.sh` | keeps `libdualdar.so` | stock installd and libepm.so link against it |
| `scripts/build_fs_image.sh` | ext4 images are built raw, then converted to sparse | e2fsdroid segfaults (OOM) on WSL1 with a 9 GB sparse system |

New helper files (not upstream):

- `scripts/internal/unpack_ext4_nomount.py` — ext4 image -> tree + fs_config/file_context without mounting.
- `scripts/internal/extract_fw_nomount.py` — finishes `extract_fw` on WSL1 (no FUSE/erofs mount):
  `python3 scripts/internal/extract_fw_nomount.py out/fw/<MODEL>_<CSC> out/tools/bin/extract.erofs "$(cat out/odin/<MODEL>_<CSC>/.downloaded)"`
  after `run_cmd extract_fw` stopped at "Unpacking system.img".

Third-party files in the 9810 platform (not upstream changes):

- `platform/exynos9810/patches/graphics/gralloc2/system/lib64/{libui.so,libui_shim.so}` and `gralloc2/libui_shim.S` — gralloc2-capable
  libui + Android 17 symbol shim from OneROM by DaDevMikey (`DaDevMikey/OneROM` `seventeen`,
  `target/beyond2lte/patches/product_abilist/gralloc2`, GPL-3.0).
