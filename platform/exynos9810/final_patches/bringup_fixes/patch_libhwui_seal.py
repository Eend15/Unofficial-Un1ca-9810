#!/usr/bin/env python3
"""Patch Android 17 libhwui.so F_ADD_SEALS(0x16) -> 0x06 for Linux 4.9 (no F_SEAL_FUTURE_WRITE)."""
from pathlib import Path
import struct, sys

# ARM64 sequence at 0x79e784..0x79e798:
#   tst  w27, #0x1        -> 7200037f
#   mov  w8, #0x16        -> 528002c8
#   mov  w9, #0x6         -> 528000c9
#   mov  w1, #0x409       -> 52808121
#   csel w2, w9, w8, ne   -> 1a881122
OLD_ARM64 = bytes.fromhex("7f030072 c8028052 c9008052 21818052 2211881a")
NEW_ARM64 = bytes.fromhex("7f030072 c8008052 c9008052 21818052 2211881a")

def patch_file(src: Path, dst: Path) -> None:
    data = bytearray(src.read_bytes())
    count = data.count(OLD_ARM64)
    if count == 0:
        if data.count(NEW_ARM64) > 0:
            print(f"Already patched: {src}")
            if dst != src:
                dst.write_bytes(data)
            return
        raise RuntimeError(f"Pattern not found in {src}")
    if count != 1:
        raise RuntimeError(f"Expected 1 occurrence in {src}, found {count}")
    idx = data.index(OLD_ARM64)
    data[idx:idx+len(OLD_ARM64)] = NEW_ARM64
    dst.write_bytes(data)
    print(f"Patched F_SEAL_FUTURE_WRITE (0x16 -> 0x06) at {hex(idx)} in {dst}")

if __name__ == "__main__":
    src = Path(sys.argv[1])
    dst = Path(sys.argv[2]) if len(sys.argv) > 2 else src
    patch_file(src, dst)
