#!/usr/bin/env python3
"""Add or remove the Kurdish layout in GNOME's input sources.

Usage:
    gnome-input-sources.py add VARIANT [SYSTEM_LAYOUT]
                                          append ('xkb', 'ku_custom+VARIANT') if missing.
                                          An empty list means GNOME uses the system layout,
                                          so SYSTEM_LAYOUT is added first to keep it.
    gnome-input-sources.py remove         remove every ku_custom entry
    gnome-input-sources.py first-layout   print the first xkb layout, e.g. "de"

The user's other input sources are kept in their order.
"""
import ast
import subprocess
import sys

SCHEMA, KEY = "org.gnome.desktop.input-sources", "sources"
LAYOUT = "ku_custom"


def get_sources():
    out = subprocess.run(["gsettings", "get", SCHEMA, KEY],
                         check=True, capture_output=True, text=True).stdout.strip()
    if out.startswith("@"):  # empty list is printed with a type prefix: "@a(ss) []"
        out = out.split(" ", 1)[1]
    return [tuple(item) for item in ast.literal_eval(out)]


def set_sources(sources):
    value = "[" + ", ".join(f"('{kind}', '{name}')" for kind, name in sources) + "]"
    subprocess.run(["gsettings", "set", SCHEMA, KEY, value], check=True)


def is_ours(source):
    kind, name = source
    return kind == "xkb" and name.split("+", 1)[0] == LAYOUT


def main():
    command = sys.argv[1] if len(sys.argv) > 1 else ""
    sources = get_sources()
    if command == "add" and len(sys.argv) in (3, 4):
        if not any(is_ours(s) for s in sources):
            if not sources and len(sys.argv) == 4 and sys.argv[3]:
                sources = [("xkb", sys.argv[3])]
            set_sources(sources + [("xkb", f"{LAYOUT}+{sys.argv[2]}")])
    elif command == "remove":
        kept = [s for s in sources if not is_ours(s)]
        if kept != sources:
            set_sources(kept)
    elif command == "first-layout":
        for kind, name in sources:
            if kind == "xkb" and not is_ours((kind, name)):
                print(name.split("+", 1)[0])
                break
    else:
        print(__doc__.strip(), file=sys.stderr)
        return 2
    return 0


if __name__ == "__main__":
    sys.exit(main())
