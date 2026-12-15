"""Rebuild the self-contained Studio model. Requires only Python 3.9+."""
from pathlib import Path
import argparse
import xml.etree.ElementTree as ET
from uuid import NAMESPACE_URL, uuid5

ROOT = Path(__file__).resolve().parents[1]
MODULES = ("AirHUD", "InterfaceAudio", "RiftIcons", "RiftMotion", "RiftEmotes", "RiftDock", "RiftArena")


def item(parent, kind, name, source=None):
    ref = uuid5(NAMESPACE_URL, "izmarit-ultimate-ui/RIFT/" + name)
    node = ET.SubElement(parent, "Item", {"class": kind, "referent": "RBX" + ref.hex.upper()})
    props = ET.SubElement(node, "Properties")
    ET.SubElement(props, "string", name="Name").text = name
    if source:
        code = (ROOT / "templates" / source).read_text(encoding="utf-8")
        ET.SubElement(props, "ProtectedString", name="Source").text = code
    return node


def build():
    doc = ET.Element("roblox", version="4")
    for value in ("null", "nil"):
        ET.SubElement(doc, "External").text = value
    gui = item(doc, "ScreenGui", "RIFT")
    props = gui.find("Properties")
    ET.SubElement(props, "bool", name="ResetOnSpawn").text = "false"
    ET.SubElement(props, "bool", name="IgnoreGuiInset").text = "true"
    ET.SubElement(props, "token", name="ScreenInsets").text = "0"
    ET.SubElement(props, "token", name="ZIndexBehavior").text = "1"
    client = item(gui, "LocalScript", "RiftDemo", "RiftDemo.client.luau")
    for name in MODULES:
        item(client, "ModuleScript", name, name + ".luau")
    ET.indent(doc)
    return ET.tostring(doc, encoding="utf-8", xml_declaration=True) + b"\n"


def build_icons():
    doc = ET.Element("roblox", version="4")
    for value in ("null", "nil"):
        ET.SubElement(doc, "External").text = value
    item(doc, "ModuleScript", "RiftIcons", "RiftIcons.luau")
    ET.indent(doc)
    return ET.tostring(doc, encoding="utf-8", xml_declaration=True) + b"\n"


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="verify the committed model")
    args = parser.parse_args()
    for name, data in (("RIFT.rbxmx", build()), ("RiftIcons.rbxmx", build_icons())):
        target = ROOT / name
        if args.check:
            if target.read_bytes().replace(b"\r\n", b"\n") != data:
                raise SystemExit(f"Stale {name}. Run python tools/build_rift.py")
        else:
            target.write_bytes(data)
        print(target.name, len(data), "bytes")
