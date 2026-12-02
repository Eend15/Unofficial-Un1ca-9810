#!/usr/bin/env python3
"""Make the dynamic-resolution boot default density idempotent (Exynos9810).

WindowManagerService.applyForcedPropertiesForDefaultDisplay() computes the "high performance" default
(WQHD -> FHD, baseScreenRatio 0.75) as  forced_density * 0.75  when a forced density exists, otherwise
initial_density * 0.75. With FW_MULTI_RESOLUTION_POLICY on a panel without HWC display modes (Exynos9810),
DisplayManager never has a loaded user-preferred resolution, so the forced size is cleared on every boot
and the already-scaled density is scaled again: 560 -> 420 -> 315 -> ... -> 41 after 8 boots.
Always scale the initial density instead: 560 * 0.75 = 420 on every boot.
"""
import re
import sys

MARK = "# UN1CA Exynos9810: scale the initial density"
path = sys.argv[1]
s = open(path).read()
sig = ".method public final applyForcedPropertiesForDefaultDisplay()V"
a = s.index(sig)
e = s.index(".end method", a)
body = s[a:e]
if MARK in body:
    sys.exit(0)

ydpi = re.search(r"\n    iget v\d+, v\d+, Lcom/android/server/wm/DisplayContent;->mInitialPhysicalYDpi:F\n", body)
if not ydpi:
    sys.exit("applyForcedPropertiesForDefaultDisplay: mInitialPhysicalYDpi anchor not found")
br = re.compile(r"\n    if-lez (v\d+), (:cond_\w+)\n").search(body, ydpi.end())
if not br:
    sys.exit("applyForcedPropertiesForDefaultDisplay: forced density branch not found")
reg, label = br.group(1), br.group(2)
# the branch target must load the initial density into the same register
target = re.search(rf"\n    {re.escape(label)}\n    iget {reg}, v\d+, Lcom/android/server/wm/DisplayContent;->mInitialDisplayDensity:I\n", body)
if not target:
    sys.exit(f"applyForcedPropertiesForDefaultDisplay: {label} does not load mInitialDisplayDensity into {reg}")
if "dpi baseScreenRatio: 0.75" not in body:
    sys.exit("applyForcedPropertiesForDefaultDisplay: not the 0.75 screen ratio code")

body = body[:br.start()] + f"\n    {MARK}\n    goto {label}\n" + body[br.end():]
open(path, "w").write(s[:a] + body + s[e:])
print(f"patched: {reg} branch -> goto {label}")
