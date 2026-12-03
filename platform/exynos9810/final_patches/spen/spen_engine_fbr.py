#!/usr/bin/env python3
"""Turn off front-buffer rendering in an app's bundled libSPenEngine.so.

With FBR on, Exynos9810 shows S Pen ink only on pen-up. Make the JNI
SPen::FbrDrawPadGlue::isSupported return false so the SDK uses its normal
drawing path. The function is found through the ELF dynamic symbol table,
so this does not depend on one pinned build.

Usage: spen_engine_fbr.py --apk APP.apk --output DIR [--check]
"""
import argparse
import struct
import zipfile
from pathlib import Path

SYMBOL = b"_ZN4SPen14FbrDrawPadGlue11isSupportedEP7_JNIEnvP7_jclass"
RET_FALSE = bytes.fromhex("00008052c0035fd6")  # mov w0, #0; ret


def symbol_offset(data):
    if data[:6] != b"\x7fELF\x02\x01" or struct.unpack_from("<H", data, 18)[0] != 183:
        raise ValueError("not an AArch64 ELF")
    shoff, = struct.unpack_from("<Q", data, 0x28)
    shentsize, shnum = struct.unpack_from("<HH", data, 0x3A)
    sections = [struct.unpack_from("<IIQQQQIIQQ", data, shoff + i * shentsize) for i in range(shnum)]
    phoff, = struct.unpack_from("<Q", data, 0x20)
    phentsize, phnum = struct.unpack_from("<HH", data, 0x36)
    loads = [struct.unpack_from("<IIQQQQQQ", data, phoff + i * phentsize) for i in range(phnum)]
    for sh in sections:
        if sh[1] != 11:  # SHT_DYNSYM
            continue
        strtab = sections[sh[6]]
        for i in range(sh[5] // 24):
            name, _, _, _, value, _ = struct.unpack_from("<IBBHQQ", data, sh[4] + i * 24)
            start = strtab[4] + name
            if data[start:data.index(b"\0", start)] != SYMBOL:
                continue
            for p_type, _, p_offset, p_vaddr, _, p_filesz, _, _ in loads:
                if p_type == 1 and p_vaddr <= value < p_vaddr + p_filesz:
                    return value - p_vaddr + p_offset
    raise ValueError("FbrDrawPadGlue.isSupported not exported")


def patch(data):
    off = symbol_offset(data)
    if data[off:off + 8] == RET_FALSE:
        return data
    if data[off:off + 4] not in (bytes.fromhex("fd7bbfa9"), bytes.fromhex("3f2303d5")):
        raise ValueError("unexpected isSupported prologue")
    return data[:off] + RET_FALSE + data[off + 8:]


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--apk", type=Path, required=True)
    ap.add_argument("--output", type=Path, required=True)
    ap.add_argument("--check", action="store_true")
    args = ap.parse_args()
    with zipfile.ZipFile(args.apk) as z:
        data = z.read("lib/arm64-v8a/libSPenEngine.so")
    out = patch(data)
    print(f"isSupported at {symbol_offset(data):#x}")
    if not args.check:
        args.output.mkdir(parents=True, exist_ok=True)
        (args.output / "libSPenEngine.so").write_bytes(out)
