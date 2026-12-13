# Exynos9810 kernel prebuilt

The ROM defaults to the enforcing KernelSU-Next DS-ACK V1.14 release in this
directory (`EXYNOS9810_KERNEL_VARIANT` in `../config.sh`):
- `DS-ACK-V1.14-13.12.2026-Enforcing-KernelSU-erofs-dtb.zip`
  SHA-256 `c057a2314952947e475a01f25dfe16e2455c5ec86f1cf63aaaf6663ad8fd83bf`
- `DS-ACK-V1.14-13.12.2026-Enforcing-KernelSU-ext4-dtb.zip`
  SHA-256 `9c4af1ee043c8b5d4a4cd06615f21141ee00fe2795d5c6d86f3225810c79cef5`
- `DS-ACK-V1.14-13.12.2026-Permissive-KernelSU-erofs-dtb.zip`
  SHA-256 `6e4cb5d0263d3410d8f7d8c368d954dcaf90ba4970dfe32b8b78dbeffc7619dc`
- `DS-ACK-V1.14-13.12.2026-Permissive-KernelSU-ext4-dtb.zip`
  SHA-256 `1cb70dc7b4e716ae04f6e49bd6d1b6a2bcec0a86bfcc6e25a83ae480caad5839`

December13 V1.14 (kernel d14849a): binder freeze notifications with the
`/dev/binderfs/features` files, so sensor, display and audio clients no longer
fail to register with -38. The CPU frequency goes up after 1 ms instead of 5,
and a single tap works next to double tap to wake. The touch booster now gets
the touch events, which halves the janky frames in the notification panel.
Tested on the S9+ only.

December5 V1.14 (kernel 30c8f26): KernelSU-Next sees fstat results again
through the init.rc proxy, so modules activate. The S9/S9+ panel applies the
fixed AOD level (2 nits in the dark, 60 nits otherwise) when it enters LPM; the
AOD sent its mode before that and ran at the last display brightness all night.
On the S9+ the AOD moved to 2 nits at 1 lux and back to the high level in a lit
room under SELinux Enforcing.

November21 V1.14 (kernel a58f635): the November14 V1.14 kernel plus an HBM
request clamp in the panel brightness fixup. One UI 8 sends high-brightness
values above the UI maximum (449-895 on a 448 scale); those were rejected as
out of range, so outdoor/HBM brightness did nothing. They are now clamped to
the panel maximum (720 nits). Same version name, toolchain, KernelSU-Next
v3.4.0-legacy, SuSFS v1.5.5 and six-model family; older archives were
removed from the tree (still in git history).

November14 V1.14: rebuilt on KernelSU-Next v3.4.0-legacy (UAPI 4) so the
kernel matches the bundled v3.4.0 manager and ksud, with SuSFS v1.5.5, EROFS,
the double-tap-to-wake tap window fix and a panel brightness fix: brightness
values above 420 no longer turn the panel black, the maximum now follows the
panel's real ceiling. Built with Google Clang 20 r547379 for six models. Both
archives carry the same kernels; only the DTB fstab type (system, vendor, odm)
differs.

November11 V1.13: the November7 family plus
`exynos9810_finalization/input/patch_dt2w_tap_coords.py` in wake_gestures.c.
While the screen is off sec_ts adds 5000 to X only on MOVE reports, but the
wake backend subtracted it from every X, so a clean tap (PRESS + RELEASE) got a
negative X and was ignored: double-tap wake needed several taps. The offset is
now removed only where it was added. Built from 0f2d01d plus both touch
patches with Google Clang 20 r547379; DTBs/tools unchanged from the
November7/October24 archives. Archive-verified for six models; not yet
physically accepted.

November7 touch freeze fix: the October24 family plus
`exynos9810_finalization/input/patch_touch_lpm_exit.py` in both sec_ts drivers.
With double-tap wake on, a touchscreen reset while the screen was off left the
panel in LPM and input_open skipped TO_TOUCH_MODE, so the screen woke with
touch dead. Built from the `ext4` branch (0f2d01d, all 89 provenance sources
matched) with Google Clang 20 r547379; DTBs/tools unchanged. Archive-verified
for six models; not yet physically accepted.

The packages are built and validated from `Eend15/exynos9810-kernel`
for G960F/G965F/N960F and their Korean G960N/G965N/N960N variants.

Set `EXYNOS9810_KERNEL_ZIP` explicitly to test a different package.

The current six-model family was rebuilt October24 with the Linux4.9 read-ABI
repair, aligned SELinux policy/cache sequence, read-only legacy SuSFS status ABI,
and the preserved package-snapshot, AOT and wake-only key fixes. Existing unrelated kernel/sys.c and SELinux hooks were retained.
`scripts/internal/DSAck/update_kernel_payload.py` transferred the complete
kernel base/delta family into each previous filesystem-specific archive;
DTBs, installer and tools remain byte-identical to their previous versions.
All six reconstructed images/DTBs pass the release verifier. The October24
S9+ acceptance is recorded below; other models still require physical tests.

Permanent manager registration is provided by the source-shipped,
certificate-verified system companion. It no longer replays module boot hooks
when registering the manager at boot-completed/CE unlock; the built-in kernel's
ordered init actions handle module startup. Kernel archives alone do not add
that system service update to older ROMs.

October23 AOT integration: the new enforcing KernelSU family also exposes
Samsung's `aot_enable` command and AOT feature bit using DS-ACK's existing
double-tap wake backend, in both sec_ts driver versions. The original backend
was accepted on the S9+; the newly exposed Samsung setting interface and AOD
coexistence still require physical acceptance after installation. Build source,
tests and limitations are in the finalization `input/` directory. Archives and
default pins are replaced only after the complete six-model family passes
validation; the provenance file records that step. This does not turn the
software wake backend into a firmware-based low-power gesture implementation.

October24 KernelSU Next v3.4.2 (33355) update: all six model kernels were
upgraded to official KernelSU Next legacy v3.4.2 (465490a2, 3.4.2-legacy,
version code 33355) while retaining our buffered complete-snapshot
packages.list parser, verified-APK manager cache guards, once-per-boot
services guard, SuSFS 1.5.5, and the touchscreen/wake-gesture fixes. Previous
v3.4.0 archives remain preserved in this directory.

## KernelSU Next 3.4.2 integration (October24)

The defaults pair the six-model legacy 3.4.2 kernels (33355, UAPI 5) with the
original signed 3.4.2 manager and its embedded arm64 ksud. The finalizer extracts
that daemon into /system/bin/ksud; the boot bootstrap prepares /data/adb/ksud.
A kernel-only upgrade on an older ROM is not sufficient if its system daemon is
still 3.4.0/UAPI 4: the manager update alone cannot repair that early-boot copy,
and the system guardian can copy the old daemon back on reboot. Keep the system
payload and kernel ABI paired when preparing an update for existing installs.

The upstream legacy backports and downstream snapshot, manager identity,
service-once, AOT queue and wake-key guards are recorded in
20261024-kernel-provenance.json. Exact kernel source is published in
Eend15/exynos9810-kernel (the source revisions are recorded in provenance).
A successful build does not certify third-party modules, other models physical
acceptance, or a Strong Integrity verdict.

October24 runtime acceptance: a dedicated S9+ test app retained its grant across
the kernel-update reboot and obtained UID0 again. Its grant file was unchanged;
the audit module executed once for that boot. Enforcing remained active and the
continuous stale-policy warnings disappeared. The user confirmed smooth
scrolling and double-tap wake. This does not certify every third-party module,
Strong Integrity, or physical S9/Note9 behavior.

The Android half of the wake-only key contract is also required on older ROMs:
wg_pwrkey.kl maps 143 to WAKEUP WAKE as well as 116 to POWER WAKE. The source
writer installs this for every target. A native init rule sets only the private
wake-gesture vib_strength to zero after boot; normal Android haptics are not
disabled. The boot contract rejects either missing integration. Kernel-only
archives do not update those system files or the system daemon on older ROMs.

A second S9+ reboot retained the same app grant file and root access. The quiet
wake feedback value remained zero after boot. The temporary audit app, its
grant and the audit module were removed after verification.
