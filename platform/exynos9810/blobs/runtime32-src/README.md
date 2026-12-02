# 32-bit vendor runtime sources

`vndk33/libui.so` is the Android 13 VNDK compatibility implementation from the
local Android 17 VNDK33 image. It exports the legacy mapper entry point required
by the Exynos OMX stack.

`omx/libnativewindow.so` is the stock 32-bit Exynos 9810 target implementation
from the SM-G960F Android 10 firmware. It matches the VNDK33 graphics ABI used
by that OMX compatibility path.

The two libraries are installed only in `vendor/lib/runtime32/omx` with a
private runpath. Live Gallery and Samsung Video checks selected
`OMX.Exynos.avc.dec` for AVC playback after applying this runtime path.
