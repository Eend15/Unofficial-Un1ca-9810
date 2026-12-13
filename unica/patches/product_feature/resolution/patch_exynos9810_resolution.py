#!/usr/bin/env python3
"""Restore working logical resolution changes on single-mode Exynos9810 panels."""
from pathlib import Path
import re
import sys

BRIDGE = r""".method public static setDisplayMode(Ljava/lang/String;Landroid/view/Display;)V
    .locals 14

    # UN1CA Exynos9810: apply logical sizes because the panel exposes one physical mode.
    invoke-static {p0}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I
    move-result v1

    if-nez v1, :unica_check_fhd
    const/16 v2, 0x2d0
    goto :unica_resolution_ready

    :unica_check_fhd
    const/4 v3, 0x1
    if-ne v1, v3, :unica_check_wqhd
    const/16 v2, 0x438
    goto :unica_resolution_ready

    :unica_check_wqhd
    const/4 v3, 0x2
    if-ne v1, v3, :unica_resolution_return
    const/16 v2, 0x5a0

    :unica_resolution_ready
    const/4 v0, 0x0
    new-instance v3, Landroid/graphics/Point;
    invoke-direct {v3}, Landroid/graphics/Point;-><init>()V

    :try_start_0
    invoke-static {}, Landroid/view/WindowManagerGlobal;->getWindowManagerService()Landroid/view/IWindowManager;
    move-result-object v4

    invoke-interface {v4, v0, v3}, Landroid/view/IWindowManager;->getInitialDisplaySize(ILandroid/graphics/Point;)V
    iget v5, v3, Landroid/graphics/Point;->x:I
    iget v6, v3, Landroid/graphics/Point;->y:I
    if-lez v5, :unica_resolution_return
    if-lez v6, :unica_resolution_return

    mul-int v7, v6, v2
    div-int/2addr v7, v5

    invoke-interface {v4, v0}, Landroid/view/IWindowManager;->getInitialDisplayDensity(I)I
    move-result v6
    mul-int/2addr v6, v2
    div-int/2addr v6, v5

    # Size and density in one call, as stock Settings does: two separate calls left the
    # display at the new size with the old density in between (308 dp wide on a Note9).
    move-object v9, v4
    move v10, v0
    move v11, v2
    move v12, v7
    move v13, v6
    const/4 v14, 0x1
    const/4 v15, -0x1
    invoke-interface/range {v9 .. v15}, Landroid/view/IWindowManager;->setForcedDisplaySizeDensity(IIIIZI)V
    :try_end_0
    .catch Landroid/os/RemoteException; {:try_start_0 .. :try_end_0} :catch_0

    :unica_resolution_return
    return-void

    :catch_0
    move-exception v1
    const-string v2, "SecDisplayUtils"
    const-string v3, "Unable to apply Exynos9810 logical display resolution"
    invoke-static {v2, v3, v1}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I
    return-void
.end method"""


def main(root: Path) -> None:
    matches = list(root.glob("smali*/com/samsung/android/settings/display/SecDisplayUtils.smali"))
    if len(matches) != 1:
        raise SystemExit(f"Expected one SecDisplayUtils.smali, found {len(matches)}")
    path = matches[0]
    text = path.read_text()
    signature = ".method public static setDisplayMode(Ljava/lang/String;Landroid/view/Display;)V"
    if signature in text:
        existing = re.search(r"(?ms)^" + re.escape(signature) + r"\n.*?^\.end method", text)
        if not existing:
            raise SystemExit("Could not inspect the existing two-argument setDisplayMode overload")
        overload = existing.group(0)
        if "0x2d0" not in overload or "0x438" not in overload or "0x5a0" not in overload:
            raise SystemExit("Unexpected two-argument resolution overload; refusing to overwrite")
        if "setForcedDisplaySizeDensity" in overload:
            print("Exynos9810 logical resolution overload already present")
        else:
            # Resumed build with the older two-call overload: replace it.
            text = text.replace(overload, BRIDGE, 1)
            path.write_text(text)
            print("Replaced the Exynos9810 logical resolution overload with the one-call version")
    else:
        anchor = ".method public static setDisplayMode(Landroid/content/Context;Ljava/lang/String;Landroid/view/Display;)V"
        if text.count(anchor) != 1:
            raise SystemExit("Expected one three-argument setDisplayMode method")
        text = text.replace(anchor, BRIDGE + "\n\n" + anchor, 1)
        path.write_text(text)
        print("Added Exynos9810 logical resolution selector (1440/1080/720 widths)")

    # Override only the preview calculations with this panel's native dimensions.
    # The device API reports a virtual logical size; use physical 2960x1440 for
    # labels and keep the choice entry values distinct (0, 1, 2).
    fragment = next(root.glob("smali*/com/samsung/android/settings/display/ScreenResolutionFragment.smali"), None)
    if fragment is None:
        raise SystemExit("ScreenResolutionFragment.smali not found")
    source = fragment.read_text()
    marker = "UN1CA Exynos9810: native resolution preview values"
    list_anchor = "    iget-object v5, p0, Lcom/samsung/android/settings/display/ScreenResolutionFragment;->mSubTitleList:Ljava/util/ArrayList;"
    if marker not in source:
        list_index = source.index(list_anchor)
        label_index = source.rfind("    :goto_2", 0, list_index)
        if label_index < 0:
            raise SystemExit("Resolution preview join label not found")
        begin = source.index("\n", label_index) + 1
        preview = """    # UN1CA Exynos9810: native resolution preview values.
    const/16 v2, 0xb90
    const/16 v6, 0x5a0
    const/4 v3, 0x2
    div-int/lit8 p1, v2, 0x2
    div-int/lit8 v4, v6, 0x2
    invoke-static {v5, p1, v4}, Lcom/samsung/android/settings/display/ScreenResolutionFragment;->formatDimensions(Ljava/text/NumberFormat;II)Ljava/lang/String;
    move-result-object p1
    mul-int/lit8 v4, v2, 0x3
    div-int/lit8 v4, v4, 0x4
    mul-int/lit8 v7, v6, 0x3
    div-int/lit8 v7, v7, 0x4
    invoke-static {v5, v4, v7}, Lcom/samsung/android/settings/display/ScreenResolutionFragment;->formatDimensions(Ljava/text/NumberFormat;II)Ljava/lang/String;
    move-result-object v4
    invoke-static {v5, v2, v6}, Lcom/samsung/android/settings/display/ScreenResolutionFragment;->formatDimensions(Ljava/text/NumberFormat;II)Ljava/lang/String;
    move-result-object v2

"""
        source = source[:begin] + preview + source[list_index:]
        fragment.write_text(source)
        print("Corrected Exynos9810 resolution preview dimensions and choice values")
    else:
        print("Exynos9810 resolution preview dimensions already corrected")


if __name__ == "__main__":
    main(Path(sys.argv[1]))
