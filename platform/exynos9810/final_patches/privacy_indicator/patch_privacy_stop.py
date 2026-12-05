#!/usr/bin/env python3
"""Clear the camera privacy dot when face unlock stops the camera.

Face unlock starts the camera AppOp with attribution "Biometrics_FaceService" and
stops it with no attribution. AppOpsControllerImpl removes the tracked item, but
notifies the stop with the stop's own (null) attribution, which isUserVisible
hides for "android"; PrivacyItemController never hears the stop and keeps the
green dot. Notify the stop with the attribution of the tracked item instead.
"""
from pathlib import Path
import re
import sys

REL = "com/android/systemui/appops/AppOpsControllerImpl.smali"
METHOD = ".method public final onOpActiveChanged(Ljava/lang/String;ILjava/lang/String;Ljava/lang/String;IZII)V"
MARKER = "    # UN1CA: notify the stop with the attribution of the tracked item"
STOP = re.compile(r"(    if-eqz (v\d+), :cond_\w+\n\n    if-nez p6, :cond_\w+\n)\n")


def transform(text: str) -> str:
    if text.count(METHOD) != 1:
        raise ValueError("AppOpsControllerImpl.onOpActiveChanged not found")
    before, rest = text.split(METHOD, 1)
    body, after = rest.split(".end method", 1)
    if MARKER in body:
        return text
    stops = list(STOP.finditer(body))
    if len(stops) != 1:
        raise ValueError(f"expected one active item stop path, found {len(stops)}")
    # The attribution handed to notifySuscribers must come from p4
    if body.count("move-object v5, p4") != 1 or "->notifySuscribers(IZILjava/lang/String;Ljava/lang/String;)V" not in body:
        raise ValueError("unexpected notifySuscribers call in onOpActiveChanged")
    item = stops[0].group(2)
    hook = (f"{MARKER}\n"
            f"    iget-object p4, {item}, Lcom/android/systemui/appops/AppOpItem;->mAttributionTag:Ljava/lang/String;\n\n")
    pos = stops[0].end()
    body = body[:pos] + hook + body[pos:]
    return before + METHOD + body + ".end method" + after


def main(root: Path):
    files = list(root.glob("smali*/" + REL))
    if len(files) != 1:
        raise ValueError(f"expected one AppOpsControllerImpl, found {len(files)}")
    out = transform(files[0].read_text())
    if transform(out) != out:
        raise ValueError("privacy stop patch not idempotent")
    files[0].write_text(out)
    print("SystemUI: camera privacy dot cleared when face unlock stops the camera")


if __name__ == "__main__":
    main(Path(sys.argv[1]))
