#!/usr/bin/env python3
"""Append a CIL rule block to system_ext_sepolicy.cil (idempotent).

init compiles the split policy on boot whenever system_ext no longer matches the
vendor's precompiled_sepolicy hashes, so rules added here take effect without
touching vendor.
Usage: add_sepolicy_rules.py <system_ext/etc/selinux dir> <rules.cil>
"""
import sys
from pathlib import Path


def main(selinux: Path, rules: Path):
    policy = selinux / "system_ext_sepolicy.cil"
    text = policy.read_text()
    block = rules.read_text()
    if not block.endswith("\n"):
        block += "\n"
    if block in text:
        print(f"{rules.name}: already present")
        return
    for line in block.splitlines():
        if line.startswith("(") and line in text:
            raise ValueError(f"{rules.name}: partial rules already present: {line}")
    policy.write_text(text + ("" if text.endswith("\n") else "\n") + block)
    print(f"{rules.name}: rules added")


if __name__ == "__main__":
    main(Path(sys.argv[1]), Path(sys.argv[2]))
