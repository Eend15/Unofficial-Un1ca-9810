#!/usr/bin/env python3
"""Stage a private 32-bit runtime for the Exynos9810 vendor on a 64-bit-only system.

Missing 32-bit vendor dependencies are copied into <vendor>/lib/runtime32. Vendor
executables use a private linker and DT_RUNPATH. The legacy OMX service additionally
uses a VNDK33 libui and target-compatible libnativewindow under runtime32/omx; the
vendor linker namespace is extended at boot to search these directories.

usage: stage_runtime32.py <vendor_dir> <linker32> <search_dir>...
       [--omx-compat <libui.so> <libnativewindow.so>]
Prints managed paths relative to vendor for metadata generation.
"""
import os
import shutil
import subprocess
import sys

RUNTIME = "lib/runtime32"
OMX_RUNTIME = f"{RUNTIME}/omx"
RUNPATH = f"/vendor/{RUNTIME}"
OMX_RUNPATH = f"/vendor/{OMX_RUNTIME}:{RUNPATH}"
INTERP = "/vendor/bin/linker32"
OMX_SERVICE = "bin/hw/android.hardware.media.omx@1.0-service"
LINKER_INTERNAL = {"ld-android.so"}
KNOWN_ABSENT = {"libgralloctypes-v33.so"}


def is_elf32(path):
    try:
        with open(path, "rb") as f:
            head = f.read(5)
    except OSError:
        return False
    return head[:4] == b"\x7fELF" and head[4] == 1


def needed(path):
    out = subprocess.run(["readelf", "-dW", path], capture_output=True, text=True).stdout
    return [line.split("[", 1)[1].rstrip("]") for line in out.splitlines()
            if "(NEEDED)" in line and "[" in line]


def is_exec(path):
    out = subprocess.run(["readelf", "-lW", path], capture_output=True, text=True).stdout
    return "INTERP" in out


def main():
    args = sys.argv[1:]
    if len(args) < 3:
        sys.exit(__doc__)
    vendor, linker32 = args[:2]
    rest = args[2:]
    compat_sources = None
    if "--omx-compat" in rest:
        index = rest.index("--omx-compat")
        if index + 3 != len(rest):
            sys.exit("--omx-compat requires exactly libui.so and libnativewindow.so")
        compat_sources = rest[index + 1:index + 3]
        search = rest[:index]
    else:
        search = rest
    if not search:
        sys.exit("at least one 32-bit library search directory is required")

    vendor = os.path.abspath(vendor)
    elfs = []
    have_links = set()
    for root, _, files in os.walk(vendor):
        for name in files:
            path = os.path.join(root, name)
            rel = os.path.relpath(path, vendor)
            if rel == RUNTIME or rel.startswith(RUNTIME + os.sep):
                continue
            if os.path.islink(path):
                if os.path.dirname(path) == os.path.join(vendor, "lib"):
                    have_links.add(name)
            elif is_elf32(path):
                elfs.append(path)

    have = set(have_links)
    for path in elfs:
        rel = os.path.relpath(path, vendor)
        if rel.startswith("lib/") and rel.count("/") == 1:
            have.add(os.path.basename(path))
    for sub in ("lib/hw", "lib/egl"):
        directory = os.path.join(vendor, sub)
        if os.path.isdir(directory):
            have.update(os.listdir(directory))

    dest = os.path.join(vendor, RUNTIME)
    os.makedirs(dest, exist_ok=True)
    staged = set()
    if compat_sources:
        compat_dest = os.path.join(vendor, OMX_RUNTIME)
        os.makedirs(compat_dest, exist_ok=True)
        for source, name in zip(compat_sources, ("libui.so", "libnativewindow.so")):
            if not os.path.isfile(source) or not is_elf32(source):
                sys.exit(f"invalid 32-bit OMX compatibility library: {source}")
            output = os.path.join(compat_dest, name)
            shutil.copyfile(source, output)
            os.chmod(output, 0o644)
            elfs.append(output)

    pending = [lib for path in elfs for lib in needed(path)]
    missing = set()
    while pending:
        lib = pending.pop()
        if lib in have or lib in staged or lib in LINKER_INTERNAL or lib in KNOWN_ABSENT:
            continue
        source = next((os.path.join(directory, lib) for directory in search
                       if os.path.isfile(os.path.join(directory, lib))
                       and is_elf32(os.path.join(directory, lib))), None)
        if not source:
            missing.add(lib)
            continue
        output = os.path.join(dest, lib)
        shutil.copyfile(source, output)
        os.chmod(output, 0o644)
        staged.add(lib)
        elfs.append(output)
        pending.extend(needed(output))

    if missing:
        sys.exit("missing 32-bit libraries: " + " ".join(sorted(missing)))

    linker_out = os.path.join(vendor, "bin/linker32")
    shutil.copyfile(linker32, linker_out)
    os.chmod(linker_out, 0o755)

    for path in elfs:
        if not needed(path):
            continue
        rel = os.path.relpath(path, vendor)
        use_omx = (
            rel == OMX_SERVICE
            or rel.startswith(OMX_RUNTIME + os.sep)
            or rel.startswith("lib/omx" + os.sep)
            or rel == "lib/libexynosgraphicbuffer.so"
            or rel.startswith("lib/libstagefright")
            or rel.startswith(RUNTIME + "/libstagefright")
        )
        runpath = OMX_RUNPATH if use_omx else RUNPATH
        subprocess.run(["patchelf", "--set-rpath", runpath, path], check=True)
        if is_exec(path):
            subprocess.run(["patchelf", "--set-interpreter", INTERP, path], check=True)

    managed = {"bin/linker32", RUNTIME}
    if compat_sources:
        managed.add(OMX_RUNTIME)
    for root, dirs, files in os.walk(dest):
        for name in dirs + files:
            managed.add(os.path.relpath(os.path.join(root, name), vendor))
    print("\n".join(sorted(managed)))
    print(f"staged {len(staged)} libraries, patched {len(elfs)} ELF files", file=sys.stderr)


if __name__ == "__main__":
    main()
