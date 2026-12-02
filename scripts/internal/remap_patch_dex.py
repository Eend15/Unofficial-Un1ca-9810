#!/usr/bin/env python3
"""Rewrite smali paths in a unified diff to the dex folder (smali, smali_classes2, ...) where
each class actually lives in the decoded APK/JAR.

Donor updates often move classes between dex files without changing them, so a patch made
for smali_classes4/com/foo/Bar.smali must apply to smali_classes5/com/foo/Bar.smali.

usage: remap_patch_dex.py <patch> <decoded_dir>   (writes the remapped patch to stdout)
"""
import os
import re
import sys


def main():
    patch, root = sys.argv[1:3]
    text = open(patch, encoding="utf-8", errors="surrogateescape").read()
    dex_dirs = sorted(d for d in os.listdir(root) if re.fullmatch(r"smali(_classes\d+)?", d)) if os.path.isdir(root) else []
    cache = {}

    def resolve(path):
        if path in cache:
            return cache[path]
        new = path
        m = re.match(r"(smali(?:_classes\d+)?)/(.+)", path)
        if m and not os.path.exists(os.path.join(root, path)):
            hits = [d for d in dex_dirs if os.path.exists(os.path.join(root, d, m.group(2)))]
            if len(hits) == 1:
                new = f"{hits[0]}/{m.group(2)}"
        cache[path] = new
        return new

    def fix_line(line):
        m = re.match(r"^diff --git a/(\S+) b/(\S+)$", line)
        if m:
            return f"diff --git a/{resolve(m.group(1))} b/{resolve(m.group(2))}"
        m = re.match(r"^(---|\+\+\+) ([ab])/(\S+)(.*)$", line)
        if m:
            return f"{m.group(1)} {m.group(2)}/{resolve(m.group(3))}{m.group(4)}"
        return line

    out = "\n".join(fix_line(l) for l in text.split("\n"))
    sys.stdout.write(out)
    moved = {k: v for k, v in cache.items() if k != v}
    for k, v in moved.items():
        print(f"remapped {k} -> {v}", file=sys.stderr)


if __name__ == "__main__":
    main()
