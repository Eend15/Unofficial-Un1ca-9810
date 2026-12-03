#!/usr/bin/env python3
"""Port LedCoverService off the NfcAdapter.sem* methods removed in One UI 8.

LedCoverService talks to the LED View Cover over NFC with
NfcAdapter.semStartLedCoverMode/semTransceiveDataWithLedCover/
semStopLedCoverMode and pauses NFC wireless charging meanwhile. None of these
exist on One UI 9; the samsungnfc Binder service still implements them. Route
every callsite through the same NfcLegacyBridge the LED Icon Editor uses.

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
PROXIES = ("a.smali", "a$a.smali", "a$a$a.smali")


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
    shutil.copyfile(assets / "NfcLegacyBridge.smali", dest / "NfcLegacyBridge.smali")
    proxy_dir = roots[0] / "a/a/a/a/a"
    proxy_dir.mkdir(parents=True, exist_ok=True)
    for cls in PROXIES:
        shutil.copyfile(assets / "a/a/a/a/a" / cls, proxy_dir / cls)
    print(f"LedCoverService: bridged {sum(found.values())} Samsung NFC callsites")


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    main(Path(sys.argv[1]), Path(sys.argv[2]))
