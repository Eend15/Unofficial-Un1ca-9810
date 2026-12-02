# Patches deferred during the One UI 9 bring-up

Each entry is skipped only to reach a first boot and must be ported to Android 17 afterwards.

| Patch | Why it does not apply | Temporary setting |
|---|---|---|
| `unica/patches/bluetooth/a2dp_sink` (Bluetooth.apk + framework-bluetooth.jar) | 2 of 6 hunks fail on the Android 17 `InstantProfile` smali (method bodies rewritten) | `TARGET_BLUETOOTH_SUPPORT_A2DPSINK_PROFILE=true` in `platform/exynos9810/config.sh` |
| `unica/patches/ese` disable-eSE diffs (SecureElement.apk, framework/services SemService) | Only written for an NXP/JCOP6.2U donor; S24 FE is GEMALTO/UT8.2U (only warns in `--debug`) | none — needs Gemalto variants |
| `unica/patches/fmradio` | S24 FE has no FM chip, so no `libfmradio_jni.so` in the donor | `FMRADIO_CONFIG_CHIP_VENDOR` 10 -> 0 in `blobs/target_firmware/.../floating_feature.xml` (real 9810 value: 10, SLSI) |
| `unica/patches/legacy/camera_mass` SamsungCamera.apk backports (Scene detection, SECOND_PICTURE_CONFIG) | `MakerCallbackManager`/`maker/x` smali no longer exist in the Android 17 camera app | warn-only in `--debug` |
| `unica/patches/legacy/face` Face HIDL 2.0 fallback (services.jar) | 7 face classes rewritten in Android 17 | block skipped in `--debug` (`FACE_HIDL_FALLBACK_FITS`) — needed for face unlock |
| `unica/patches/legacy` (all remaining blocks) | ported one by one after first boot | see `out/target/<device>/work_dir/.deferred_patches` |
| `unica/patches/legacy` OMX: lib64/libstagefright.so ACodec HEVC hex patch | Android 16 patterns gone; candidate `0xec1c0` `cbz w0` -> `nop` (`59f5059400470034` -> `59f505941f2003d5`) in `ACodec::setupVideoEncoder`, needs HEVC/HDR10+ recording test | warn-only in `--debug` |
| `unica/patches/nfc` | Would copy Android 10 stock NFC JNI libs (no `libnfc_prop_extn.so` on the S9); Android 17 NFC lives in the `nfcservices` apex | skipped via `platform/exynos9810/skip_modules`; port the 1.7 S3NRN82 stack |

Also to make robust: `unica/patches/_debloat` oat cleanup (`find | xargs -P`) failed once without output on WSL1 (parallel delete race); passed on rerun.
