#!/usr/bin/env python3
"""Port LedCoverService off the NfcAdapter.sem* methods removed in One UI 8.

LedCoverService talks to the LED View Cover over NFC with
NfcAdapter.semStartLedCoverMode/semTransceiveDataWithLedCover/
semStopLedCoverMode and pauses NFC wireless charging meanwhile. None of these
exist on One UI 9, where the LED protocol moved to the samsungnfc cover service
(INfcCoverAdapter). Route every callsite through the same NfcLegacyBridge the
LED Icon Editor uses; it is built from ledcover/bridge-src.

Usage: patch_led_cover_service.py <decoded-apk-dir> <bridge-assets-dir>
"""
import re
import shutil
import sys
from pathlib import Path

BRIDGE = "Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge;"
# NfcAdapter method -> (bridge method, bridge descriptor, callsites in LedCoverService 15.2.30)
METHODS = {
    "semStartLedCoverMode()[B": ("start", "(Landroid/nfc/NfcAdapter;)[B", 16),
    "semStopLedCoverMode()Z": ("stop", "(Landroid/nfc/NfcAdapter;)Z", 46),
    "semTransceiveDataWithLedCover([B)[B": ("transceive", "(Landroid/nfc/NfcAdapter;[B)[B", 29),
    "semSetWirelessChargeEnabled(Z)Z": ("wirelessCharge", "(Landroid/nfc/NfcAdapter;Z)Z", 25),
    "semEnableReaderMode()Z": ("restore", "(Landroid/nfc/NfcAdapter;)Z", 1),
    "semEnableNdefPush()Z": ("restore", "(Landroid/nfc/NfcAdapter;)Z", 1),
}


def main(apk_dir, assets):
    roots = sorted(d for d in apk_dir.iterdir() if d.is_dir() and d.name.startswith("smali"))
    if not roots or not (apk_dir / "apktool.yml").is_file():
        sys.exit(f"not a decoded APK: {apk_dir}")
    found = {m: 0 for m in METHODS}
    changed = {}
    for root in roots:
        for path in root.rglob("*.smali"):
            src = path.read_text(encoding="utf-8")
            out = src
            for old, (new, desc, _) in METHODS.items():
                pattern = re.compile(r"invoke-virtual\s+\{([^{}]*)\},\s+" + re.escape("Landroid/nfc/NfcAdapter;->" + old))
                out, n = pattern.subn(lambda m: f"invoke-static {{{m.group(1)}}}, {BRIDGE}->{new}{desc}", out)
                found[old] += n
            if out != src:
                changed[path] = out
    expected = {m: spec[2] for m, spec in METHODS.items()}
    bridged = (roots[0] / "com/samsung/android/app/ledcover/common/NfcLegacyBridge.smali").is_file()
    if found != expected and not (bridged and not any(found.values())):
        sys.exit(f"LedCoverService NFC callsites changed: found={found}, expected={expected}")
    for path, text in changed.items():
        path.write_text(text, encoding="utf-8")
    dest = roots[0] / "com/samsung/android/app/ledcover/common"
    dest.mkdir(parents=True, exist_ok=True)
    for src in sorted(assets.glob("NfcLegacyBridge*.smali")):
        shutil.copyfile(src, dest / src.name)
    patch_active_sessions(apk_dir)
    print(f"LedCoverService: bridged {sum(found.values())} Samsung NFC callsites")


# The media wrapper calls MediaSessionManager.getActiveSessionsForUser(ComponentName, int)
# by reflection. Android 17 no longer has that overload, so it returned null and the
# service crashed iterating it on every notification. Use the public getActiveSessions.
SESSIONS_CLASS = "com/sec/android/cover/ledcover/b/f/b.smali"
SESSIONS_METHOD = ".method public a(Ljava/lang/Object;Landroid/content/ComponentName;I)Ljava/util/List;"
SESSIONS_BODY = """
    .locals 1

    # UN1CA: Android 17 dropped getActiveSessionsForUser(ComponentName, int)
    :try_start_0
    check-cast p1, Landroid/media/session/MediaSessionManager;

    invoke-virtual {p1, p2}, Landroid/media/session/MediaSessionManager;->getActiveSessions(Landroid/content/ComponentName;)Ljava/util/List;

    move-result-object v0
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    if-nez v0, :cond_0

    :catch_0
    new-instance v0, Ljava/util/ArrayList;

    invoke-direct {v0}, Ljava/util/ArrayList;-><init>()V

    :cond_0
    return-object v0
"""


def patch_active_sessions(apk_dir):
    files = list(apk_dir.glob("smali*/" + SESSIONS_CLASS))
    if len(files) != 1:
        sys.exit(f"expected one media session wrapper, found {len(files)}")
    text = files[0].read_text(encoding="utf-8")
    if text.count(SESSIONS_METHOD) != 1:
        sys.exit("media session wrapper method not found")
    before, rest = text.split(SESSIONS_METHOD, 1)
    body, after = rest.split(".end method", 1)
    if "UN1CA: Android 17 dropped getActiveSessionsForUser" in body:
        return
    if '"getActiveSessionsForUser"' not in body:
        sys.exit("unexpected media session wrapper body")
    files[0].write_text(before + SESSIONS_METHOD + SESSIONS_BODY + ".end method" + after, encoding="utf-8")


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    main(Path(sys.argv[1]), Path(sys.argv[2]))
