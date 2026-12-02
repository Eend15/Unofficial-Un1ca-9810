#!/usr/bin/env python3
"""Finish UN1CA's extract_fw on WSL1 (no FUSE/erofs mount): unpack the OS partition
images with extract.erofs and write fs_config-*/file_context-* in upstream's format.

usage: extract_wsl1.py <fw_dir> <extract.erofs> <firmware-version>
"""
import os
import re
import shutil
import subprocess
import sys
import tempfile

PARTS = ["system", "vendor", "product", "system_ext", "odm", "vendor_dlkm", "odm_dlkm", "system_dlkm"]


def esc(path):
    return re.sub(r"([.+\[\]*])", r"\\\1", path)


def main():
    fw, tool, version = sys.argv[1:4]
    for part in PARTS:
        img = os.path.join(fw, part + ".img")
        if not os.path.isfile(img):
            continue
        print(f"- Unpacking {part}.img", flush=True)
        tmp = tempfile.mkdtemp(dir=fw)
        subprocess.run([tool, "-i", img, "-x", "-s", "-o", tmp], check=True,
                       stdout=subprocess.DEVNULL)
        dest = os.path.join(fw, part)
        shutil.rmtree(dest, ignore_errors=True)
        os.rename(os.path.join(tmp, part), dest)
        shutil.rmtree(os.path.join(dest, "lost+found"), ignore_errors=True)
        sar = part == "system" and os.path.isdir(os.path.join(dest, "system"))

        def rel(p):
            p = p.strip("/")
            if p == part:
                return ""
            return p[len(part) + 1:] if p.startswith(part + "/") else p

        fs, ctx = [], []
        for line in open(os.path.join(tmp, "config", f"{part}_fs_config")):
            f = line.split()
            if len(f) < 4:
                continue
            r = rel(f[0])
            if r == "lost+found" or r.startswith("lost+found/"):
                continue
            entry = r if sar else (part + "/" + r if r else "")
            mode = f[3].lstrip("0") or "0"
            fs.append(f"{entry} {f[1]} {f[2]} {mode} capabilities=0x0")
        for line in open(os.path.join(tmp, "config", f"{part}_file_contexts")):
            f = line.split()
            if len(f) != 2:
                continue
            r = rel(f[0].replace("\\", ""))
            if r == "lost+found" or r.startswith("lost+found/"):
                continue
            path = ("/" + r) if sar else ("/" + part + ("/" + r if r else ""))
            ctx.append(f"{esc(path)} {f[1]}")
        fs = sorted(set(fs))
        if part == "system":
            fs = [re.sub(r"0x0$", "0xc0", l) if ("run-as" in l.split()[0] or "simpleperf_app_runner" in l.split()[0]) else l for l in fs]
        open(os.path.join(fw, f"fs_config-{part}"), "w").write("\n".join(fs) + "\n")
        open(os.path.join(fw, f"file_context-{part}"), "w").write("\n".join(sorted(set(ctx))) + "\n")
        shutil.rmtree(tmp)
        os.remove(img)
        print(f"  {len(fs)} entries", flush=True)
    for leftover in ("super.img", "super.img.lz4"):
        p = os.path.join(fw, leftover)
        if os.path.exists(p):
            os.remove(p)
    with open(os.path.join(fw, ".extracted"), "w") as f:
        f.write(version)
    print("EXTRACT_WSL1_DONE")


if __name__ == "__main__":
    main()
