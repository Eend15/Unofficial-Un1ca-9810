#!/usr/bin/env python3
"""Set a static boolean that a smali method assigns with `sput-boolean vN, <field>`.

Samsung compiles feature flags (e.g. CoreRune.FW_DYNAMIC_RESOLUTION_CONTROL) into the class
initializer; the registers used change with every build, so line-based patches break.

The method gets one extra local register that nothing else uses (smali keeps p0.. naming
relative, so this is safe), set right before the sput:
    const/16 vNEW, 0x1
    sput-boolean vNEW, <field>
Running it again on an already-patched file is a no-op.

usage: smali_set_bool.py <file.smali> <Lclass;->FIELD:Z> <true|false>
"""
import re
import sys

MARK = "# set by smali_set_bool"


def main():
    path, field, value = sys.argv[1:4]
    want = "0x1" if value == "true" else "0x0"
    lines = open(path).read().split("\n")
    idx = [i for i, l in enumerate(lines) if re.fullmatch(r"\s*sput-boolean [vp]\d+, " + re.escape(field), l)]
    if len(idx) != 1:
        sys.exit(f"{field}: expected one sput-boolean, found {len(idx)}")
    i = idx[0]
    if i >= 2 and MARK in lines[i - 2] and lines[i - 1].strip().endswith(", " + want):
        print(f"{field}: already {value}")
        return
    start = max(k for k in range(i) if lines[k].startswith(".method"))
    loc = next(k for k in range(start, i) if lines[k].strip().startswith(".locals"))
    n = int(lines[loc].split()[1])
    if n >= 255:
        sys.exit(f"{field}: method has no free register")
    lines[loc] = re.sub(r"\.locals \d+", f".locals {n + 1}", lines[loc])
    reg = f"v{n}"
    indent = re.match(r"\s*", lines[i]).group(0)
    lines[i] = re.sub(r"sput-boolean [vp]\d+,", f"sput-boolean {reg},", lines[i])
    lines[i:i] = [f"{indent}{MARK} ({field.split('->')[-1]}={value})", f"{indent}const/16 {reg}, {want}"]
    open(path, "w").write("\n".join(lines))
    print(f"{field}: -> {value} (new register {reg})")


if __name__ == "__main__":
    main()
