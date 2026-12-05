#!/usr/bin/env python3
"""Add the Dynamic Island switch and settings entry to UN1CA > UI settings.

Usage: settings.py <decoded-SecSettings-dir> <settings-smali-dir>
"""
import shutil
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

ANDROID = "http://schemas.android.com/apk/res/android"
SETTINGS = "http://schemas.android.com/apk/res-auto"
ET.register_namespace("android", ANDROID)
ET.register_namespace("settings", SETTINGS)
A = "{" + ANDROID + "}"
S = "{" + SETTINGS + "}"
KEYS = {"unica_dynamic_island_category", "unica_dynamic_island_enabled", "unica_dynamic_island_settings"}
CONTROLLER = Path("io/mesalabs/unica/settings/ui/DynamicIslandPreferenceController.smali")


def main(apk, smali_src):
    xml = apk / "res/xml/unica_ui_settings.xml"
    if not xml.is_file():
        sys.exit(f"UN1CA UI settings screen missing: {xml}")
    ui_dirs = [p.parent for p in apk.glob("smali*/io/mesalabs/unica/settings/ui/UISettingsFragment.smali")]
    if len(ui_dirs) != 1:
        sys.exit("UN1CA UI settings classes not found")

    root = ET.fromstring(xml.read_text(encoding="utf-8"))
    for child in list(root):
        if child.get(A + "key") in KEYS:
            root.remove(child)
    ET.SubElement(root, "com.samsung.android.settings.widget.SecInsetCategoryPreference",
                  {A + "key": "unica_dynamic_island_category"})
    ET.SubElement(root, "SecSwitchPreference", {
        A + "title": "Dynamic Island",
        A + "summary": "Show Dynamic Island instead of the status bar capsule",
        A + "key": "unica_dynamic_island_enabled",
        S + "controller": "io.mesalabs.unica.settings.ui.DynamicIslandPreferenceController"})
    pref = ET.SubElement(root, "Preference", {A + "title": "Dynamic Island settings",
                                              A + "key": "unica_dynamic_island_settings"})
    ET.SubElement(pref, "intent", {A + "action": "android.intent.action.MAIN",
                                   A + "targetPackage": "io.mesalabs.unica.dynamicisland",
                                   A + "targetClass": "dev.android.dynamicisland.settings.SettingsActivity"})
    ET.indent(root, space="    ")
    xml.write_text('<?xml version="1.0" encoding="utf-8"?>\n' + ET.tostring(root, encoding="unicode") + "\n",
                   encoding="utf-8")

    for old in apk.glob("smali*/" + str(CONTROLLER)):
        old.unlink()
    shutil.copyfile(smali_src / CONTROLLER, ui_dirs[0] / CONTROLLER.name)
    print("Dynamic Island: added to UN1CA UI settings")


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    main(Path(sys.argv[1]), Path(sys.argv[2]))
