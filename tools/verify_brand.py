"""Check the exact display name in the built iOS application and widget."""
import argparse
import json
from pathlib import Path
import plistlib
import re
import subprocess
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
NAME = "Uni Calbet"
NAME_BYTES = b"Uni Calbet"
BUNDLE = "com.analyticsschool.app"


def plist(path):
    if path.suffix == ".strings":
        return plistlib.loads(subprocess.check_output(["plutil", "-convert", "xml1", "-o", "-", str(path)]))
    return plistlib.loads(path.read_bytes())


def check_name(value, source):
    assert isinstance(value, str) and value.encode("utf-8") == NAME_BYTES, (str(source), value)


def check_bundle(bundle, identifier, locales):
    info = plist(bundle / "Info.plist")
    assert info["CFBundleIdentifier"] == identifier
    check_name(info.get("CFBundleDisplayName"), bundle / "Info.plist")
    for locale in locales:
        resources = bundle / (locale + ".lproj")
        strings = resources / "InfoPlist.strings"
        check_name(plist(strings).get("CFBundleDisplayName"), strings)
        course = json.loads((resources / "academy.json").read_text())
        certificate = course["ui"]["certBody"]
        assert certificate.count(NAME) == 1, (resources, certificate)
        assert not re.search(r"analytics[ -]school", certificate, flags=re.IGNORECASE)
        print(f"PASS {identifier} {locale}: {NAME!r}")
    return info


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("app", type=Path)
    args = parser.parse_args()
    catalog = json.loads((ROOT / "Support/InfoPlist.xcstrings").read_text())
    variants = catalog["strings"]["CFBundleDisplayName"]["localizations"]
    for locale, entry in variants.items():
        check_name(entry["stringUnit"]["value"], locale)
    assert {"en-GB", "en-US", "ar-SA", "zh-Hant"} <= variants.keys()
    info = check_bundle(args.app, BUNDLE, sorted(variants))
    assert set(info["UIDeviceFamily"]) == {1, 2}
    assert info["UILaunchStoryboardName"] == "LaunchScreen"
    storyboards = list(args.app.rglob("LaunchScreen.storyboardc"))
    assert any(NAME_BYTES in compiled.read_bytes() for storyboard in storyboards
               for compiled in storyboard.glob("*.nib") if compiled.is_file())
    source = ET.parse(ROOT / "Support/LaunchScreen.storyboard")
    check_name(source.find(".//label").attrib["text"], "LaunchScreen.storyboard")
    widget = args.app / "PlugIns/AsterCards.appex"
    check_bundle(widget, BUNDLE + ".cards", sorted(variants))
    assert not (args.app / "Watch").exists()
    store = json.loads((ROOT / "Support/StoreMetadata.json").read_text())
    for locale, entry in store.items():
        check_name(entry["name"], f"StoreMetadata.json {locale}")
    for path in [*ROOT.glob("Aster/*.swift"), *ROOT.glob("Cards/*.swift")]:
        for match in re.finditer(r'(?i)analytics[ -]school|uni calbet', path.read_text()):
            check_name(match.group(0), path)
    print("PASS launch screen, iPhone/iPad targets, exact UTF-8 bytes and local store metadata")
    print("Notifications use the system application name; this project has no watchOS bundle.")


if __name__ == "__main__":
    main()
