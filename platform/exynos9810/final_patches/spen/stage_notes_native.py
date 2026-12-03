#!/usr/bin/env python3
"""Stage app-local ARM64 libraries for the preinstalled Samsung Notes 4.4.45.37.

PackageManager does not extract native libraries from APKs on /system, and
this Notes build sets extractNativeLibs=true, so its libraries go next to the
APK. Two of them are fixed on the way:
- libSPenRecognizer.so: two result-printing routines crash on the Note9;
  they only format debug output, so they return immediately.
- libSPenEngine.so: front-buffer rendering shows ink only on pen-up on the
  Exynos9810 display, so it is turned off (see spen_engine_fbr.py).

Usage: stage_notes_native.py --apk Notes.apk --output DIR
"""
import argparse
import hashlib
import re
import struct
import sys
import zipfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from spen_engine_fbr import patch as engine_fbr_off  # noqa: E402

APK_SHA = "daed1eff8c8ee9dfb8afe2771e39e893a8808f3230d6d522a8aa647db09b8667"
LIB_COUNT = 107
RECOGNIZER_SHA = "7dd25522867bb182893d29e3101becf2df75787b3046de137c94c463c7abb363"
RECOGNIZER_ENTRIES = ((0x7aba8, bytes.fromhex("ff8302d1")), (0x74a24, bytes.fromhex("ffc307d1")))
RET = bytes.fromhex("c0035fd6")


def recognizer(data):
    if hashlib.sha256(data).hexdigest() != RECOGNIZER_SHA:
        raise ValueError("unexpected libSPenRecognizer.so")
    out = bytearray(data)
    for offset, expected in RECOGNIZER_ENTRIES:
        if data[offset:offset + 4] != expected:
            raise ValueError("libSPenRecognizer.so entry mismatch")
        out[offset:offset + 4] = RET
    return bytes(out)


def libraries(apk):
    with open(apk, "rb") as f:
        if hashlib.file_digest(f, "sha256").hexdigest() != APK_SHA:
            raise ValueError("unexpected Samsung Notes APK")
    libs = {}
    with zipfile.ZipFile(apk) as z:
        for entry in z.infolist():
            if not entry.filename.startswith("lib/arm64-v8a/"):
                continue
            name = entry.filename.removeprefix("lib/arm64-v8a/")
            if not re.fullmatch(r"lib[A-Za-z0-9_+.\-]+\.so", name) or name in libs:
                raise ValueError("unexpected native entry " + entry.filename)
            data = z.read(entry)
            if data[:6] != b"\x7fELF\x02\x01" or struct.unpack_from("<H", data, 18)[0] != 183:
                raise ValueError("not an AArch64 ELF: " + name)
            libs[name] = data
    if len(libs) != LIB_COUNT:
        raise ValueError(f"expected {LIB_COUNT} libraries, found {len(libs)}")
    libs["libSPenRecognizer.so"] = recognizer(libs["libSPenRecognizer.so"])
    libs["libSPenEngine.so"] = engine_fbr_off(libs["libSPenEngine.so"])
    return libs


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--apk", type=Path, required=True)
    ap.add_argument("--output", type=Path, required=True)
    args = ap.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    for name, data in libraries(args.apk).items():
        (args.output / name).write_bytes(data)
    print(f"staged {LIB_COUNT} Samsung Notes libraries")
