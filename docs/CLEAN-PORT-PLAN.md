# Exynos 9810 → One UI 9.0 / Android 17 QPR1: clean-port plan

Goal: full UN1CA for `starlte` / `star2lte` / `crownlte` on One UI 9.0 (Android 17 QPR1),
with a build tree that looks like an official UN1CA platform: device code only in
`platform/exynos9810` + `target/<device>`, core `scripts/` and `unica/` identical to
upstream (or carrying only small, generic, upstreamable changes), no big binaries in git.

Fixes from the One UI 8 project (`~/Unofficial-Un1ca-9810`, branch `Android-16`) are the
reference; every fix is re-validated against the Android 17 donor (`SM-S721B` `S721BXXSGEZK1`).

## Audit (2026-11-30)

| Area | Official UN1CA | un1ca17 now | Clean target |
|---|---|---|---|
| Core `scripts/` | untouched per platform | 7 modified + 5 new (`*_nomount.py`, `merge_product_into_system.sh`, `remap_patch_dex.py`, `smali_set_bool.py`), `make_rom --resume`, `final_patches` hook | Revert to upstream. Keep only generic changes worth upstreaming (e.g. `--resume`) as separate commits; drop device hooks |
| Module order | platform → target → unica patches → mods | extra `platform/*/final_patches` stage after mods | Move `final_patches/{bringup_fixes,camera,fingerprint}` into `platform/exynos9810/patches/` (they don't depend on mods output); SIOP/feature values via `config.sh` `TARGET_*` where `product_feature` supports it |
| Kernel | `patches/kernel` downloads `boot-$TARGET_CODENAME.img` from a kernel repo's GitHub release | 167 MB of stale DS-ACK zips (no `MADV_WIPEONFORK`, wrong uname) in `platform/exynos9810/prebuilt/` | Publish DS-ACK builds as releases of the kernel repo; `patches/kernel` downloads them like `sm7125` |
| Vendor/blobs | stock target vendor from `TARGET_FIRMWARE` + small patches; large blobs via `prebuilts/samsung/<device>` | ~1.6 GB committed tree (`blobs/vendor` 974 MB, `blobs/device` 580 MB, `prism`, `runtime32-src`) | Derive vendor from `SM-G96xF`/`N960F` stock fw + patches; remaining non-stock blobs (runtime32, camera libs) in a `prebuilts/samsung/exynos9810` branch, consumed with `ADD_TO_WORK_DIR` |
| `unica/mods` | `.patch` smali diffs | upstream patches renamed `*.patch.legacy`, deleted from git, replaced by `port_*_android17.py` scripts (+ `__pycache__`) | Regenerate real `.patch` files against Android 17 smali; delete port scripts and `.legacy` files |
| `unica/patches` | generic | device-specific helpers (`patch_exynos9810_resolution.py`, `rro/merge_target_overlay.py`) | Device bits move to `platform/exynos9810` or `target/*/overlay` |
| Config | no env-override toggles | `EXYNOS9810_*` env overrides, One UI 8 comments, A2DP-sink bring-up hack | Plain values; bring-up toggles removed once fixed |
| Hygiene | — | `__pycache__/` dirs, `tools/*.py` in tree, nothing committed | `.gitignore`, logical commits per area (`Eend15`, no co-author) |

## One UI 8 device stack → One UI 9 status

Ported/working in un1ca17: boot chain (ueventd, zygote64, metadata bind, runtime32), camera
(18 smali patches + dual aperture), SDHMS/SIOP, audio policy, DPI, fingerprint, BPF meminfo.

Still to port and re-validate on Android 17 (from `unica/patches/exynos9810_device_stack`):
`audio6`, `keymaster4` (patch-level pin), `sensors2`, `panel`, `remotedisplay`, `nfc`
(→ `com.android.nfcservices` APEX), `exynos9810_graphics`, `irisscannerfix`, `face`,
`lights`/`ledcover`, `vibrator`, `spen` (crownlte), `native_motionphoto`, `objectcapture`,
`imagetagger`, `power_menu`, `stock_radio_restore_v5`, `radio_update`, `performance`.
The 2.6 GB `embedded/` payload must not be copied as-is: extract only what each module needs.

## Phases

1. **Boot-proof** — flash the `5.10.233` kernel, get `sys.boot_completed=1` with the current mods.
2. **Kernel delivery** — rebuild all DS-ACK variants (WIPEONFORK + 5.10.233 uname + bootlog
   optional), publish as releases, replace `prebuilt/` with a downloading `patches/kernel`.
3. **Core revert** — reset `scripts/` to upstream, move `final_patches` into `patches/`, prove
   `make_rom -z` still boots.
4. **Mods as patches** — regenerate each mod's smali `.patch` for Android 17, drop port scripts.
5. **Blobs out of git** — vendor from stock fw + patches; residual blobs to `prebuilts`.
6. **Feature parity** — port the remaining One UI 8 modules above, one module per commit.
7. **Release** — Enforcing KernelSU-Next, all 3 targets, ext4 + EROFS.
