#!/usr/bin/env python3
"""Patch One UI 9 AODService_v80.apk and SpriteWallpaper.apk for S9 Infinity AOD stars."""
from pathlib import Path
import re, shutil, sys

def hook_method_entry(text: str, sig: str, call: str) -> str:
    idx = text.find(sig)
    if idx < 0:
        raise RuntimeError(f"Method signature not found: {sig}")
    if call in text[idx:idx + 400]:
        return text
    locals_idx = text.find(".locals ", idx)
    if locals_idx < 0:
        raise RuntimeError(f".locals not found after {sig}")
    eol = text.index("\n", locals_idx)
    return text[:eol + 1] + "\n    " + call + "\n" + text[eol + 1:]

def patch_aod(dec: Path, bridge_src: Path) -> None:
    matches = list(dec.glob("smali*/com/samsung/android/app/aodservice/plugin/PluginAODImpl.smali"))
    if len(matches) != 1:
        raise RuntimeError(f"Expected 1 PluginAODImpl.smali, found {matches}")
    plugin_p = matches[0]
    shutil.copy2(bridge_src, plugin_p.parent / "InfinityAodBridge.smali")
    t = plugin_p.read_text()
    t = hook_method_entry(
        t,
        ".method public onDestroy()V",
        "invoke-static {}, Lcom/samsung/android/app/aodservice/plugin/InfinityAodBridge;->unbind()V",
    )
    t = hook_method_entry(
        t,
        ".method public onDozeAmountChanged(FF)V",
        "invoke-static {p1}, Lcom/samsung/android/app/aodservice/plugin/InfinityAodBridge;->amount(F)V",
    )
    t = hook_method_entry(
        t,
        ".method public onDreamingStarted(Landroid/view/ViewGroup;Lcom/android/systemui/plugins/aod/PluginAODSystemUIConfiguration;)Z",
        "invoke-static {p1}, Lcom/samsung/android/app/aodservice/plugin/InfinityAodBridge;->bind(Landroid/view/View;)V",
    )
    plugin_p.write_text(t)
    print(f"Injected InfinityAodBridge + 3 PluginAODImpl hooks in {plugin_p.parent}")
    use_light_sensor(dec)
    pin_version(dec)


BRIGHTNESS_CONTROL_LOG = "registerLightSensor - need not register light sensor because of SUPPORT_BRIGHTNESS_CONTROL"


def use_light_sensor(dec: Path) -> None:
    """Drive the AOD brightness from the light sensor, as the S9 did.

    The donor framework lists config_aodBrightnessValues, so the AOD assumes the display
    sets its own AOD brightness from a sensorhub index and never sends a doze brightness.
    The S9's display HAL ignores that index: the panel picked its AOD level from the last
    normal brightness, so a bright room before locking left a bright AOD all night (burn-in,
    battery drain). Clear the SUPPORT_BRIGHTNESS_CONTROL flag so the AOD reads the light
    sensor and sends a low doze brightness in the dark.
    """
    users = [p for p in dec.glob("smali*/**/*.smali") if BRIGHTNESS_CONTROL_LOG in p.read_text(errors="ignore")]
    if len(users) != 1:
        raise RuntimeError(f"Expected 1 smali with the brightness control log, found {users}")
    text = users[0].read_text()
    before = text[: text.index(BRIGHTNESS_CONTROL_LOG)]
    flags = re.findall(r"sget-boolean v\d+, (L[^;]+;->\w+:Z)", before[-600:])
    if not flags:
        raise RuntimeError("SUPPORT_BRIGHTNESS_CONTROL flag read not found")
    flag = flags[0]
    marker = "# UN1CA: no display-side AOD brightness control"
    # Every store to the flag gets a false value right before it.
    pattern = re.compile(r"^([ \t]*)sput-boolean ([vp]\d+), " + re.escape(flag) + r"$", re.M)
    stores = 0
    for p in dec.glob("smali*/**/*.smali"):
        t = p.read_text(errors="ignore")
        if f", {flag}" not in t:
            continue
        found = pattern.findall(t)
        if not found:
            continue
        stores += len(found)
        if marker in t:
            continue
        t = pattern.sub(lambda m: f"{m.group(1)}{marker}\n{m.group(1)}const/4 {m.group(2)}, 0x0\n\n{m.group(0)}", t)
        p.write_text(t)
        print(f"AOD light sensor brightness: {flag} forced false in {p.name} ({len(found)} store(s))")
    if not stores:
        raise RuntimeError(f"No store to {flag} found")


# Above any versionCode Samsung ships (8.9.65.90 is 896590000) and below the int limit.
PINNED_VERSION_CODE = 2100000000


def pin_version(dec: Path) -> None:
    """Keep Galaxy Store from replacing the patched app.

    A Store update has none of the InfinityAodBridge hooks, so the Infinity stars stopped
    after the AOD app updated itself. With a higher versionCode the Store offers no update,
    and PackageManager drops an already installed one at boot because the system app is newer.
    """
    yml = dec / "apktool.yml"
    lines = yml.read_text().splitlines(keepends=True)
    hits = [i for i, line in enumerate(lines) if line.strip().startswith("versionCode:")]
    if len(hits) != 1:
        raise RuntimeError(f"Expected 1 versionCode in {yml}, found {len(hits)}")
    i = hits[0]
    indent = lines[i][: len(lines[i]) - len(lines[i].lstrip())]
    current = int(lines[i].split(":", 1)[1].strip().strip("'\""))
    if current == PINNED_VERSION_CODE:
        print("AODService versionCode already pinned")
        return
    if current > PINNED_VERSION_CODE:
        raise RuntimeError(f"AODService versionCode {current} is not below the pin {PINNED_VERSION_CODE}")
    lines[i] = f"{indent}versionCode: {PINNED_VERSION_CODE}\n"
    yml.write_text("".join(lines))
    print(f"Pinned AODService versionCode {current} -> {PINNED_VERSION_CODE}")

def patch_sprite(dec: Path) -> None:
    matches = list(dec.glob("smali*/com/samsung/android/wallpaper/live/infinity/stock/GalaxyWallpaperService$InfinityWallpaperEngine.smali"))
    if not matches:
        # Also allow direct smali dir (baksmali output)
        direct = dec / "com/samsung/android/wallpaper/live/infinity/stock/GalaxyWallpaperService$InfinityWallpaperEngine.smali"
        if direct.is_file():
            matches = [direct]
    if len(matches) != 1:
        raise RuntimeError(f"Expected 1 GalaxyWallpaperService$InfinityWallpaperEngine.smali, found {matches}")
    p = matches[0]
    t = p.read_text()
    marker = ":oneui9_unlock_guard_ok"
    if marker in t:
        print(f"SpriteWallpaper ACTION_UNLOCK interactive guard already present in {p}")
        return
    anchor = "    invoke-static {}, Lcom/samsung/android/wallpaper/live/infinity/stock/GalaxyWallpaperService;->access$000()Ljava/lang/String;\n"
    if anchor not in t:
        raise RuntimeError(f"Anchor {anchor!r} not found in {p}")
    # One UI 9 UnlockedScreenOffAnimation sends ACTION_UNLOCK (android.wallpaper.keyguardgoingaway)
    # ~330ms after AOD_START while the screen is already non-interactive, which flipped InfinityWallpaper
    # from Mode 1 (AOD stars) back to Mode 3 (bright Home wallpaper) and prevented setAodBgOff fade-out.
    guard = (
        "    const-string v0, \"ACTION_UNLOCK\"\n"
        "    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z\n"
        "    move-result v0\n"
        "    if-eqz v0, :oneui9_unlock_guard_ok\n"
        "    iget-object v0, p0, Lcom/samsung/android/wallpaper/live/infinity/stock/GalaxyWallpaperService$InfinityWallpaperEngine;->this$0:Lcom/samsung/android/wallpaper/live/infinity/stock/GalaxyWallpaperService;\n"
        "    invoke-static {v0}, Lcom/samsung/android/wallpaper/live/infinity/stock/GalaxyWallpaperService;->access$300(Lcom/samsung/android/wallpaper/live/infinity/stock/GalaxyWallpaperService;)Landroid/os/PowerManager;\n"
        "    move-result-object v0\n"
        "    if-eqz v0, :oneui9_unlock_guard_ok\n"
        "    invoke-virtual {v0}, Landroid/os/PowerManager;->isInteractive()Z\n"
        "    move-result v0\n"
        "    if-nez v0, :oneui9_unlock_guard_ok\n"
        "    invoke-super/range {p0 .. p6}, Lcom/samsung/android/wallpaper/live/sdk/service/LiveWallpaperService$BaseEngine;->onCommand(Ljava/lang/String;IIILandroid/os/Bundle;Z)Landroid/os/Bundle;\n"
        "    move-result-object p0\n"
        "    return-object p0\n"
        "    :oneui9_unlock_guard_ok\n\n"
        + anchor
    )
    t = t.replace(anchor, guard, 1)
    p.write_text(t)
    print(f"Patched ACTION_UNLOCK non-interactive guard in {p}")

def main() -> None:
    if len(sys.argv) == 3 and sys.argv[1] == "--sprite":
        patch_sprite(Path(sys.argv[2]))
    elif len(sys.argv) == 3:
        patch_aod(Path(sys.argv[1]), Path(sys.argv[2]))
    else:
        raise SystemExit(
            f"Usage:\n"
            f"  {sys.argv[0]} <decoded_AODService_v80_dir> <InfinityAodBridge.smali>\n"
            f"  {sys.argv[0]} --sprite <decoded_SpriteWallpaper_dir>"
        )

if __name__ == "__main__":
    main()
