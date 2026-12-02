#!/usr/bin/env python3
"""Merge the ported hard-press resources into the decoded SecSettings.

Files that do not exist yet are copied. For res/values* files that already exist,
entries are inserted before </resources>, skipping names the target already defines.
usage: merge_res.py <module res dir> <decoded apk res dir>
"""
import os
import re
import shutil
import sys

src, dst = sys.argv[1:3]
TAG = re.compile(r'^\s*<(\w[\w-]*)\b([^>]*)>', re.M)


def key(match):
    tag, attrs = match.group(1), match.group(2)
    name = re.search(r'\bname="([^"]+)"', attrs)
    if not name:
        return None
    if tag == 'item':
        typ = re.search(r'\btype="([^"]+)"', attrs)
        tag = typ.group(1) if typ else tag
    return tag, name.group(1)

for root, _, files in os.walk(src):
    for name in files:
        s = os.path.join(root, name)
        rel = os.path.relpath(s, src)
        d = os.path.join(dst, rel)
        if not os.path.exists(d) or not rel.startswith('values'):
            os.makedirs(os.path.dirname(d), exist_ok=True)
            shutil.copyfile(s, d)
            continue
        target = open(d, encoding='utf-8').read()
        have = {key(m) for m in TAG.finditer(target)}
        body = open(s, encoding='utf-8').read()
        body = body.split('<resources>', 1)[1].rsplit('</resources>', 1)[0]
        keep = []
        for line in body.splitlines(keepends=True):
            m = TAG.match(line)
            if m and key(m) in have:
                continue
            if line.strip():
                keep.append(line)
        if keep:
            idx = target.rindex('</resources>')
            target = target[:idx] + ''.join(keep) + target[idx:]
            open(d, 'w', encoding='utf-8').write(target)
