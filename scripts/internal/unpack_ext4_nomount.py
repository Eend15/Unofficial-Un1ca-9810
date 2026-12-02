#!/usr/bin/env python3
"""Unpack an ext4 image without mounting it (WSL1 has no loop mounts).

Writes the tree to <out_dir> and fs_config/file_context in the same format the
mount-based path produces: entries relative to the image root, root entry " ",
file_context root "/".

usage: unpack_ext4_nomount.py <image> <out_dir> <fs_config> <file_context>
"""
import os
import re
import subprocess
import sys
import tempfile


def debugfs(img, cmds):
    with tempfile.NamedTemporaryFile("w", delete=False) as f:
        f.write("\n".join(cmds) + "\n")
        name = f.name
    try:
        return subprocess.run(["debugfs", "-f", name, img], capture_output=True, text=True).stdout
    finally:
        os.unlink(name)


def esc(path):
    return re.sub(r"([.+\[\]*])", r"\\\1", path)


def main():
    img, out, fs_config, file_context = sys.argv[1:5]
    os.makedirs(out, exist_ok=True)
    subprocess.run(["debugfs", "-R", f"rdump / {out}", img], check=True, capture_output=True)
    for junk in ("lost+found",):
        p = os.path.join(out, junk)
        if os.path.isdir(p):
            subprocess.run(["rm", "-rf", p], check=True)

    paths = [""]
    for root, dirs, files in os.walk(out):
        for n in dirs + files:
            paths.append(os.path.relpath(os.path.join(root, n), out))
    stats = debugfs(img, [f'stat "/{p}"' for p in paths])
    blocks = stats.split("Inode: ")[1:]
    if len(blocks) != len(paths):
        sys.exit(f"debugfs returned {len(blocks)} entries for {len(paths)} paths")

    fs, ctx = [], []
    for rel, b in zip(paths, blocks):
        mode = re.search(r"Mode:\s+0?([0-7]+)", b).group(1)
        uid = re.search(r"User:\s+(\d+)", b).group(1)
        gid = re.search(r"Group:\s+(\d+)", b).group(1)
        label = re.search(r'security\.selinux \(\d+\) = "([^"\\]+)', b)
        label = label.group(1) if label else "u:object_r:system_file:s0"
        fs.append(f"{rel} {uid} {gid} {mode.lstrip('0') or '0'} capabilities=0x0")
        ctx.append(f"{esc('/' + rel)} {label}")
    open(fs_config, "w").write("\n".join(sorted(fs)) + "\n")
    open(file_context, "w").write("\n".join(sorted(ctx)) + "\n")


if __name__ == "__main__":
    main()
