#!/usr/bin/env python3
"""Merge the 5 native S9 Infinity wallpapers (indices 0-4) + donor S24 FE wallpapers (indices 5+)."""
import json
import sys
from pathlib import Path

TRANSITION_FRAME_INFO = (
    "AOD AOD 0 150 1200 0.17 0.17 0.1 1\n"
    "AOD LOCK 0 350 1000 0.33 0 0.1 1\n"
    "AOD HOME 0 1020 2500 0.33 0 0.1 1\n"
    "LOCK HOME 350 1020 1500 0.17 0.17 0.1 1\n"
    "LOCK TOUCH 350 875 1500 0.17 0.17 0.1 1"
)

INFINITY_ITEMS = [
    ("video_001.mp4", "str_id_blue", True),
    ("video_002.mp4", "str_id_gold", False),
    ("video_003.mp4", "str_id_pink", False),
    ("video_004.mp4", "str_id_purple", False),
    ("video_005.mp4", "str_id_gray", False),
]

def merge_catalog(catalog_path: Path) -> None:
    data = json.loads(catalog_path.read_text(encoding="utf-8"))
    orig_phone = [
        item for item in data.get("phone", [])
        if not str(item.get("filename", "")).startswith("video_00")
    ]

    merged = []
    idx = 0
    for fname, desc_id, is_default in INFINITY_ITEMS:
        merged.append({
            "isDefault": is_default,
            "index": idx,
            "which": 7,
            "screen": 0,
            "target_screen_only": True,
            "type": 10,
            "type_params": {
                "content_type": "infinity",
                "service_package_name": "com.samsung.android.wallpaper.live",
                "service_class_name": "com.samsung.android.wallpaper.live.infinity.InfinityWallpaper",
                "service_settings": {
                    "filename": fname,
                    "thumbnail_system_frame_no": 1021,
                    "thumbnail_lock_frame_no": 350,
                    "thumbnail_frame_no": 350,
                    "transition_frame_info": TRANSITION_FRAME_INFO,
                },
            },
            "filename": fname,
            "frame_no": 350,
            "desc_str_id": desc_id,
            "cmf_info": [""],
        })
        idx += 1

    for item in orig_phone:
        entry = dict(item)
        entry["index"] = idx
        entry["isDefault"] = False
        merged.append(entry)
        idx += 1

    data["phone"] = merged
    data["types"] = [
        {"which": 2, "screen": 0, "type": 10},
        {"which": 1, "screen": 0, "type": 10},
    ]
    catalog_path.write_text(json.dumps(data, indent=2) + "\n", encoding="utf-8")
    print(f"Merged {len(INFINITY_ITEMS)} S9 Infinity + {len(orig_phone)} S24 FE entries -> {len(merged)} total in {catalog_path.name}")

def ensure_uncompressed_mp4(apktool_yml: Path) -> None:
    if not apktool_yml.is_file():
        return
    text = apktool_yml.read_text(encoding="utf-8")
    if "\n- mp4\n" in text or "  - mp4\n" in text:
        return
    if "doNotCompress:\n" in text:
        text = text.replace("doNotCompress:\n", "doNotCompress:\n- mp4\n", 1)
    else:
        text = text.rstrip() + "\ndoNotCompress:\n- mp4\n"
    apktool_yml.write_text(text, encoding="utf-8")
    print(f"Added mp4 to doNotCompress in {apktool_yml}")

if __name__ == "__main__":
    for arg in sys.argv[1:]:
        p = Path(arg)
        if p.name == "apktool.yml":
            ensure_uncompressed_mp4(p)
        elif p.is_file():
            merge_catalog(p)
