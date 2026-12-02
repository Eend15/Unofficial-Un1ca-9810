#!/usr/bin/env python3
"""Merge the 5 Galaxy S9 Infinity live wallpapers + donor S24 FE static pairs into resources_info.json."""
import json
import sys
from pathlib import Path

INFINITY_ITEMS = [
    ("video_001.mp4", "str_id_blue", True),
    ("video_002.mp4", "str_id_gold", False),
    ("video_003.mp4", "str_id_pink", False),
    ("video_004.mp4", "str_id_dark_purple", False),
    ("video_005.mp4", "str_id_gray", False),
]

def main(catalog_path: Path) -> None:
    data = json.loads(catalog_path.read_text(encoding="utf-8"))
    orig_phone = data.get("phone", [])

    merged = []
    idx = 0
    for fname, color_id, is_default in INFINITY_ITEMS:
        merged.append({
            "index": idx,
            "isDefault": is_default,
            "which": 7,
            "screen": 0,
            "type": "video",
            "filename": fname,
            "frame_no": -1,
            "cmf_info": [color_id],
            "isBlackFirstFrame": True,
            "typeParams": {
                "servicePkgName": "com.samsung.android.wallpaper.live",
                "serviceClassName": "com.samsung.android.wallpaper.live.infinity.InfinityWallpaper",
            },
        })
        idx += 1

    # Append donor S24 FE static pairs after Infinity, with isDefault=False
    for item in orig_phone:
        entry = dict(item)
        entry["index"] = idx
        entry["isDefault"] = False
        merged.append(entry)
        idx += 1

    data["phone"] = merged
    catalog_path.write_text(json.dumps(data, indent=2) + "\n", encoding="utf-8")
    print(f"Merged {len(INFINITY_ITEMS)} Infinity + {len(orig_phone)} S24 FE entries -> {len(merged)} total")

if __name__ == "__main__":
    main(Path(sys.argv[1]))
