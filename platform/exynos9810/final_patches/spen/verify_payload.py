#!/usr/bin/env python3
"""Check the staged Note9 S Pen payload in WORK_DIR.

AirCommand degrades without an error when a piece of its stack is missing
(no remote buttons, no Create note, no eject events), so the build stops
here instead of producing an image that only looks complete.

Usage: verify_payload.py WORK_DIR
"""
import re
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

PACKAGE = "com.samsung.android.service.aircommand"
REQUIRED = (
    "priv-app/AirCommand/AirCommand.apk",
    "app/FactoryAirCommandManager/FactoryAirCommandManager.apk",
    "app/SamsungNotes/SamsungNotes.apk",
    "etc/default-permissions/default-permissions-com.samsung.android.service.aircommand.xml",
    "etc/permissions/privapp-permissions-com.samsung.android.service.aircommand.xml",
    "etc/permissions/com.sec.feature.spen_usp_level40.xml",
    "etc/public.libraries-smps.samsung.txt",
    "lib/libsmpsft.smps.samsung.so",
    "lib64/libsmpsft.smps.samsung.so",
    "etc/floating_feature.xml",
)
FLOATING = {
    "SEC_FLOATING_FEATURE_FRAMEWORK_CONFIG_SPEN_VERSION": "40",
    "SEC_FLOATING_FEATURE_FRAMEWORK_CONFIG_SPEN_GARAGE_SPEC": "type=insert, bundled=true",
    "SEC_FLOATING_FEATURE_COMMON_SUPPORT_BLE_SPEN": "TRUE",
    "SEC_FLOATING_FEATURE_COMMON_CONFIG_BLE_SPEN_SPEC": "builtin,button",
    "SEC_FLOATING_FEATURE_COMMON_SUPPORT_SPEN_ALERT": "TRUE",
    "SEC_FLOATING_FEATURE_SETTINGS_CONFIG_SPEN_FCC_ID": "A3LEJPN960",
}
RUNTIME_BLE = {
    "android.permission.BLUETOOTH_SCAN",
    "android.permission.BLUETOOTH_CONNECT",
    "android.permission.BLUETOOTH_ADVERTISE",
}
CHARGE_NODE = "/sys/class/sec/sec_epen/epen_ble_charging_mode"


def fail(message):
    raise SystemExit(f"Note9 S Pen: {message}")


def main(work):
    system = work / "system/system"

    missing = [p for p in REQUIRED if not (system / p).is_file() or (system / p).stat().st_size == 0]
    if missing:
        fail("missing " + ", ".join(f"system/{p}" for p in missing))

    permissions = system / "etc/permissions"
    found = sorted(p.name for p in permissions.glob("com.sec.feature.spen_usp*.xml"))
    if found != ["com.sec.feature.spen_usp_level40.xml"]:
        fail(f"expected only the USP40 declaration, found {found}")
    feature = ET.parse(permissions / found[0]).getroot()
    if not any(f.attrib == {"name": "com.sec.feature.spen_usp", "version": "40"} for f in feature.iter("feature")):
        fail("invalid USP40 feature declaration")

    floating = ET.parse(system / "etc/floating_feature.xml").getroot()
    for name, value in FLOATING.items():
        if floating.findtext(name) != value:
            fail(f"floating feature {name} is {floating.findtext(name)!r}, expected {value!r}")

    priv = ET.parse(system / REQUIRED[4]).getroot()
    grants = {p.get("name") for g in priv.iter("privapp-permissions") if g.get("package") == PACKAGE
              for p in g.iter("permission")}
    if "android.permission.BLUETOOTH_PRIVILEGED" not in grants:
        fail("AirCommand lacks BLUETOOTH_PRIVILEGED")
    defaults = ET.parse(system / REQUIRED[3]).getroot()
    runtime = {p.get("name") for g in defaults.iter("exception") if g.get("package") == PACKAGE
               for p in g.iter("permission")}
    if not RUNTIME_BLE <= runtime:
        fail("AirCommand lacks default grants for " + ", ".join(sorted(RUNTIME_BLE - runtime)))

    system_prop = (system / "build.prop").read_text(errors="replace")
    if re.findall(r"(?m)^ro\.smps\.enable=(.*)$", system_prop) != ["true"]:
        fail("system build.prop needs exactly one ro.smps.enable=true")
    vendor_prop = work / "vendor/build.prop"
    if vendor_prop.is_file() and re.search(r"(?m)^ro\.smps\.enable=", vendor_prop.read_text(errors="replace")):
        fail("ro.smps.enable must not be set by vendor")

    init = work / "vendor/etc/init"
    if not init.is_dir() or not any(f"chown system radio {CHARGE_NODE}" in rc.read_text(errors="replace")
                                    for rc in init.rglob("*.rc")):
        fail(f"no vendor init gives {CHARGE_NODE} to system:radio")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        raise SystemExit(__doc__)
    main(Path(sys.argv[1]))
