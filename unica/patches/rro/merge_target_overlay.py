#!/usr/bin/env python3
"""Merge device values into the donor framework resource overlay without losing resources."""
from pathlib import Path
import re
import sys
import xml.etree.ElementTree as ET
from xml.sax.saxutils import escape


def destination_file(tag: str) -> str:
    if tag == "string":
        return "strings.xml"
    if tag == "bool":
        return "bools.xml"
    if tag in {"string-array", "integer-array", "array"}:
        return "arrays.xml"
    if tag == "dimen":
        return "dimens.xml"
    if tag in {"integer", "fraction"}:
        return "integers.xml" if tag == "integer" else "fractions.xml"
    return f"{tag}s.xml"


def merge_value(destination: Path, tag: str, name: str, value: str, attrs: dict[str, str]) -> None:
    if destination.exists():
        text = destination.read_text()
    else:
        destination.parent.mkdir(parents=True, exist_ok=True)
        text = '<?xml version="1.0" encoding="utf-8"?>\n<resources>\n</resources>\n'
    pattern = re.compile(
        rf'(<{re.escape(tag)}\b(?=[^>]*\bname=["\']{re.escape(name)}["\'])[^>]*>)(.*?)(</{re.escape(tag)}>)',
        re.DOTALL,
    )
    if pattern.search(text):
        text = pattern.sub(lambda m: m.group(1) + escape(value) + m.group(3), text, count=1)
    else:
        attr_text = " ".join(f'{key}="{escape(val)}"' for key, val in attrs.items())
        attr_text = (" " + attr_text) if attr_text else ""
        entry = f"    <{tag}{attr_text}>{escape(value)}</{tag}>\n"
        text = text.replace("</resources>", entry + "</resources>", 1)
    destination.write_text(text)


def main(destination_root: Path, source_root: Path) -> None:
    files = sorted((source_root / "values").glob("*.xml"))
    merged = 0
    for source in files:
        tree = ET.parse(source)
        for item in tree.getroot():
            tag = item.tag
            name = item.attrib.get("name")
            if not name:
                continue
            merge_value(
                destination_root / "values" / destination_file(tag),
                tag,
                name,
                item.text or "",
                item.attrib,
            )
            merged += 1
    if not merged:
        raise SystemExit(f"No named resource entries found under {source_root / 'values'}")
    print(f"Merged {merged} target resource entries into {destination_root}")


if __name__ == "__main__":
    if len(sys.argv) != 3:
        raise SystemExit("usage: merge_target_overlay.py <decoded-res-dir> <target-overlay-dir>")
    main(Path(sys.argv[1]), Path(sys.argv[2]))
