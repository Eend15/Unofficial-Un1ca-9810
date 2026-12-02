#!/usr/bin/env python3
"""Patch One UI 9 AODService_v80.apk and SpriteWallpaper.apk for S9 Infinity AOD stars."""
from pathlib import Path
import shutil, sys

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
