#!/usr/bin/env python3
"""Add or remove the Kurdish layout in a user XKB registry file (rules/evdev.xml).

Usage:
    rules-registry.py add SOURCE DEST    merge the layouts from SOURCE into DEST
    rules-registry.py remove DEST        remove them again

Other layouts, variants and options in DEST are kept. Running "add" twice is safe.
DEST is deleted by "remove" when nothing else is left in it.
"""
import os
import sys
import tempfile
import xml.etree.ElementTree as ET

OUR_LAYOUTS = {"ku_custom", "ckb_custom"}  # ckb_custom: name used by older versions
HEADER = '<?xml version="1.0" encoding="UTF-8"?>\n<!DOCTYPE xkbConfigRegistry SYSTEM "xkb.dtd">\n'


def parse(path):
    parser = ET.XMLParser(target=ET.TreeBuilder(insert_comments=True))
    return ET.parse(path, parser).getroot()


def layout_name(layout):
    return layout.findtext("configItem/name", default="").strip()


def remove_ours(root):
    layout_list = root.find("layoutList")
    if layout_list is not None:
        for layout in list(layout_list.findall("layout")):
            if layout_name(layout) in OUR_LAYOUTS:
                layout_list.remove(layout)
    return layout_list


def write(root, path):
    ET.indent(root, space="  ")
    directory = os.path.dirname(path) or "."
    os.makedirs(directory, exist_ok=True)
    fd, tmp = tempfile.mkstemp(dir=directory, prefix=".evdev.xml.")
    with os.fdopen(fd, "w", encoding="utf-8") as out:
        out.write(HEADER)
        out.write(ET.tostring(root, encoding="unicode"))
        out.write("\n")
    os.chmod(tmp, 0o644)
    os.replace(tmp, path)  # atomic: the file is never half written


def add(source, dest):
    ours = parse(source).find("layoutList").findall("layout")
    if not os.path.exists(dest):
        root = ET.Element("xkbConfigRegistry", version="1.1")
        ET.SubElement(root, "modelList")
        ET.SubElement(root, "layoutList")
        ET.SubElement(root, "optionList")
    else:
        root = parse(dest)
    layout_list = remove_ours(root)
    if layout_list is None:
        # The DTD orders the lists as modelList, layoutList, optionList.
        layout_list = ET.Element("layoutList")
        position = 1 if root.find("modelList") is not None else 0
        root.insert(position, layout_list)
    layout_list.extend(ours)
    write(root, dest)


def remove(dest):
    if not os.path.exists(dest):
        return
    root = parse(dest)
    remove_ours(root)
    still_used = any(root.find(f".//{tag}") is not None for tag in ("model", "layout", "group", "option"))
    if still_used:
        write(root, dest)
    else:
        os.remove(dest)


def main():
    if len(sys.argv) == 4 and sys.argv[1] == "add":
        add(sys.argv[2], sys.argv[3])
    elif len(sys.argv) == 3 and sys.argv[1] == "remove":
        remove(sys.argv[2])
    else:
        print(__doc__.strip(), file=sys.stderr)
        return 2
    return 0


if __name__ == "__main__":
    sys.exit(main())
