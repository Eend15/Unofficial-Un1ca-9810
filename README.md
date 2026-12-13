<h1 align="center">
  <img loading="lazy" src="readme-res/unofficial-un1ca-9810-oneui9-banner.webp" alt="Unofficial UN1CA One UI 9.0 for the Galaxy S9, S9+ and Note9"/>
</h1>
<p align="center">
  <a href="LICENSE"><img loading="lazy" src="https://img.shields.io/github/license/Eend15/Unofficial-Un1ca-9810?style=for-the-badge&logo=github"/></a>
  <a href="https://github.com/Eend15/Unofficial-Un1ca-9810/commits/Seventeen"><img loading="lazy" src="https://img.shields.io/github/last-commit/Eend15/Unofficial-Un1ca-9810/Seventeen?style=for-the-badge"/></a>
  <a href="https://github.com/Eend15/Unofficial-Un1ca-9810/stargazers"><img loading="lazy" src="https://img.shields.io/github/stars/Eend15/Unofficial-Un1ca-9810?style=for-the-badge"/></a>
  <img loading="lazy" src="https://img.shields.io/badge/Android-17-3DDC84?style=for-the-badge&logo=android&logoColor=white"/>
  <img loading="lazy" src="https://img.shields.io/badge/One%20UI-9.0-1428A0?style=for-the-badge&logo=samsung&logoColor=white"/>
</p>
<p align="center">One UI 9.0 (Android 17) for the Exynos Galaxy S9, S9+ and Note9, built with the UN1CA build system.</p>

<p align="center">
  <a href="https://t.me/+sE1dIX31j5w1OWRk">💬 Telegram</a>
  •
  <a href="https://github.com/Eend15/Unofficial-Un1ca-9810/issues">🐞 Issues</a>
</p>

# What is Unofficial UN1CA 9810?
Unofficial UN1CA 9810 is a community port of [UN1CA](https://github.com/salvogiangri/UN1CA) to the Exynos 9810 Galaxy S9, Galaxy S9+ and Galaxy Note9. This branch (`Seventeen`) brings **One UI 9.0 on Android 17 QPR1** to these phones, using the Galaxy S24 FE firmware as the base.

The UN1CA build system downloads and extracts the Samsung firmware, applies the patches, adds the Exynos 9810 device support and produces a flashable recovery zip, all in one command.

This is an unofficial port. It is not affiliated with Samsung or with the upstream UN1CA maintainers.

> [!WARNING]
> **Work in progress.** One UI 9 on Exynos 9810 is still being brought up. Expect bugs.

# Supported devices
| Device | Codename | Models |
|---|---|---|
| Galaxy S9 (Exynos) | `starlte` | SM-G960F, SM-G960FD, SM-G960N |
| Galaxy S9+ (Exynos) | `star2lte` | SM-G965F, SM-G965FD, SM-G965N |
| Galaxy Note9 (Exynos) | `crownlte` | SM-N960F, SM-N960FD, SM-N960N |

**Snapdragon models are not supported.**

# Base
- **One UI 9.0 / Android 17 QPR1**, from the Galaxy S24 FE (`SM-S721B/EUX`, S721BXXSGEZK1)
- Extra parts (dynamic resolution, Adaptive colour tone) from the Galaxy S24+ (`SM-S926B/EUX`, S926BXXSJEZK1)
- Stock S9/S9+/Note9 firmware for the device-specific files
- DS-ACK V1.14 kernel with KernelSU Next and SuSFS
- EROFS by default, EXT4 optional

# Features
### From UN1CA
- High-end animations, native/live blur
- AOD clock transition, outdoor mode, extra brightness
- Adaptive colour tone (fully ported, using the light sensor's colour temperature)
- Dual Messenger for all apps, custom FlipFont fonts, multi-user
- Extra CSC features (call recording, network speed in the status bar)
- [KnoxPatch](https://github.com/salvogiangri/KnoxPatch) and [BluetoothLibraryPatcher](https://github.com/3arthur6/BluetoothLibraryPatcher) integrated
- UN1CA settings: Play Integrity fix, key attestation spoof\*, hide installed apps, hide developer options, allow app downgrade, allow old targetSdk apps, allow secure screenshots, games FPS unlock and more

\* Requires a valid keybox

### Exynos 9810 port
- Dedicated `exynos9810` platform with S9, S9+ and Note9 targets
- Automatic repartitioning built in the Installer 
- Installer that flashes the matching DS-ACK kernel for EROFS or EXT4
- **KernelSU Next** manager preinstalled
- Rear fingerprint sensor with swipe enrollment support ported from stock
- Face unlock and iris scanner from the stock firmware, Intelligent Scan fully ported for one ui 9 compatibility 
- working Bluetooth, including audio
- Smart View and wireless DeX working (hardware video encoder)
- Adaptive colour tone working with the S9's own light sensor
- One UI 9 camera adapted for the S9/S9+/Note9 sensors and HAL
- Built-in **Dynamic Island** in SystemUI, configurable in UN1CA settings, no root needed
- 5 original Galaxy S9 **Infinity** live wallpapers with 3D gyro motion and AOD transition stars
- SELinux **Enforcing** by default, Permissive kernel still available
- Hard press Home button support and Unlock with Home button ported from stock
- Proper carrier CSC and OMC support (APN, carrier features, VoLTE/IMS)


  

Report bugs in the [Telegram group](https://t.me/+sE1dIX31j5w1OWRk) or as a [GitHub issue](https://github.com/Eend15/Unofficial-Un1ca-9810/issues), with a logcat if you can.

# Building
Use **Ubuntu 24.04**, natively or in WSL. In WSL, keep the source on the Linux filesystem (under `~`, not `/mnt/c`). Plan for about **100 GB of free space**.

### 1. Install the dependencies
```bash
sudo apt update
sudo apt install -y git git-lfs build-essential clang lld llvm cmake ninja-build \
  pkg-config golang-go openjdk-21-jdk-headless python3 python3-venv python3-pip \
  python3-cryptography p7zip-full bc brotli cpio curl webp ffmpeg file attr lz4 \
  zstd zip unzip xxd rsync perl secilc protobuf-compiler libprotobuf-dev \
  libbrotli-dev liblz4-dev libzstd-dev liblzma-dev libpcre2-dev libgtest-dev \
  libunwind-dev zlib1g-dev
```
The first build also compiles the project's own tools (apktool, android-tools, erofs-utils, samloader, signapk) into `out/tools`. This happens automatically, once.

### 2. Get the source
```bash
git clone --recurse-submodules -b Seventeen https://github.com/Eend15/Unofficial-Un1ca-9810.git
cd Unofficial-Un1ca-9810
```
Everything needed is in the clone, including the Exynos 9810 vendor blobs (`platform/exynos9810/blobs`) and the DS-ACK kernels (`platform/exynos9810/prebuilt`), so the download is a few GB.

### 3. Firmware
The build **downloads and extracts the firmware itself** from Samsung's servers:
- Base: Galaxy S24 FE `SM-S721B/EUX` and Galaxy S24+ `SM-S926B/EUX`
- Device: `SM-G960F`, `SM-G965F` or `SM-N960F` (`PHN`)

To use your own copies instead, put the **extracted** firmware in `out/fw/` (for example `out/fw/SM-S721B_EUX`, `out/fw/SM-G965F_PHN`), each with an `.extracted` marker. A firmware zip alone is not enough.

### 4. Build the ROM
Choose your device, then build the flashable zip:
```bash
# Galaxy S9
source buildenv.sh starlte
# Galaxy S9+
source buildenv.sh star2lte
# Galaxy Note9
source buildenv.sh crownlte

unica make_rom -z
```
The zip is written to `out/`. If a build stops halfway, `unica make_rom -z -r` continues at the step that failed instead of starting over.

**Options** (export before `unica make_rom`):
| Variable | Default | Use |
|---|---|---|
| `EXYNOS9810_TARGET_OS_FILE_SYSTEM_TYPE` | `erofs` | `ext4` for an EXT4 build (uses a 10.8 GB system partition: installing it repartitions and erases data) |
| `EXYNOS9810_KERNEL_VARIANT` | `Enforcing-KernelSU` | `Permissive-KernelSU` for SELinux permissive |

For example, an EXT4 build with the permissive kernel:
```bash
source buildenv.sh star2lte
export EXYNOS9810_TARGET_OS_FILE_SYSTEM_TYPE=ext4
export EXYNOS9810_KERNEL_VARIANT=Permissive-KernelSU
unica make_rom -z
```

# Installing
### Before you start
- Only for the [supported Exynos models](#supported-devices). **Snapdragon models are not supported.**
- **Back up your files, EFS and modem.** The first install repartitions the phone, which **erases all data and internal storage**. Updating to a newer build of this ROM keeps your data.
- Flash the [custom TWRP](https://drive.google.com/drive/u/1/folders/1fHC1F6aZkXxVGCHYRtzU_RQqX51rYGtk) for your device in Download Mode. It supports **EROFS** and **ROM zips larger than 5 GB**.

### Flash the ROM
1. Copy the ROM zip for your device to a **microSD card or USB OTG drive** (internal storage is erased on the first install).
2. Boot into TWRP, tap **Install**, select the zip and swipe to flash. The installer checks the battery (at least 15% or charging) and the zip first, then repartitions if needed and installs the matching kernel.
3. If it stops with a partition or recovery refresh error, reboot to TWRP, go to **Wipe > Format Data**, type `yes`, and flash again.
4. Coming from One UI 8 or older, or seeing encryption/mount errors: **Wipe > Format Data**, type `yes`.
5. **Reboot > System**. The first boot can take several minutes.

### Clean install and storage
Phones that were repartitioned by an older build can have up to 20 GB that no partition uses; Settings counts it as "System". A clean install gives it back automatically: put the ROM zip on a microSD card or USB OTG drive, go to **Wipe > Format Data** in TWRP (**this erases all data and internal storage**), type `yes`, and flash the zip. An update without Format Data keeps your data and only tells you how much storage is unused.

### Disclaimer
Flashing a custom ROM is at your own risk. It can void your warranty, erase your data or make your phone unusable. The maintainers are not responsible for any damage.

# Branches
| Branch | Content |
|---|---|
| `Seventeen` | **One UI 9.0 / Android 17** (this branch, in development) |
| `Android-16` | One UI 8.0 / Android 16 |

# Credits
- [salvogiangri](https://github.com/salvogiangri) and all [UN1CA contributors](https://github.com/salvogiangri/UN1CA/graphs/contributors) for UN1CA and its build system
- Big thanks to [duhansysl](https://github.com/duhansysl) for the Exynos9810 kernel this ROM's DS-ACK kernel is built on,
- The whole Exynos9810 community and everyone who made this possible, including all kernel and device-port contributors for the Galaxy S9, Galaxy S9+ and Galaxy Note9
- Full credits go to [sampple-korea](https://github.com/sampple-korea) for [Dynamic Island](https://github.com/sampple-korea/dynamicisland)
- The Galaxy S9, S9+ and Note9 kernel and development community
- Everyone who tests builds and reports bugs ❤️

# License
This project is licensed under the [GNU General Public License v3.0](LICENSE). External dependencies may use a different license:
- [android-tools](https://github.com/nmeum/android-tools), [Apache License 2.0](https://github.com/nmeum/android-tools/blob/master/LICENSE)
- [apktool](https://github.com/iBotPeaches/Apktool), [Apache License 2.0](https://github.com/iBotPeaches/Apktool/blob/master/LICENSE.md)
- [erofs-utils](https://github.com/sekaiacg/erofs-utils/), dual license ([GPL-2.0](https://github.com/sekaiacg/erofs-utils/blob/dev/LICENSES/GPL-2.0), [Apache-2.0](https://github.com/sekaiacg/erofs-utils/blob/dev/LICENSES/Apache-2.0))
- [img2sdat](https://github.com/xpirt/img2sdat), [MIT License](https://github.com/xpirt/img2sdat/blob/master/LICENSE)
- [platform_build](https://android.googlesource.com/platform/build/) (ext4_utils, f2fs_utils, signapk), [Apache License 2.0](https://source.android.com/docs/setup/about/licenses)
