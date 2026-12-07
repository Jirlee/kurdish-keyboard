#!/usr/bin/env python3
"""Publish the active XKB layout names on the X root window.

Usage: set-layout-names.py RULES MODEL LAYOUT VARIANT OPTIONS

Loading a keymap with xkbcomp does not update the _XKB_RULES_NAMES property,
so panel indicators (for example the XFCE keyboard layout plugin) would not
know that the Kurdish layout is active. setxkbmap normally sets this property;
this script does the same after xkbcomp has loaded the keymap.
"""
import ctypes
import ctypes.util
import sys

XA_STRING = 31
PROP_MODE_REPLACE = 0


def main() -> int:
    if len(sys.argv) != 6:
        print(__doc__.strip().splitlines()[2], file=sys.stderr)
        return 2

    libx11 = ctypes.util.find_library("X11") or "libX11.so.6"
    x = ctypes.cdll.LoadLibrary(libx11)
    x.XOpenDisplay.restype = ctypes.c_void_p
    x.XOpenDisplay.argtypes = [ctypes.c_char_p]
    x.XDefaultRootWindow.restype = ctypes.c_ulong
    x.XDefaultRootWindow.argtypes = [ctypes.c_void_p]
    x.XInternAtom.restype = ctypes.c_ulong
    x.XInternAtom.argtypes = [ctypes.c_void_p, ctypes.c_char_p, ctypes.c_int]
    x.XChangeProperty.argtypes = [ctypes.c_void_p, ctypes.c_ulong, ctypes.c_ulong, ctypes.c_ulong,
                                  ctypes.c_int, ctypes.c_int, ctypes.c_char_p, ctypes.c_int]
    x.XCloseDisplay.argtypes = [ctypes.c_void_p]

    display = x.XOpenDisplay(None)
    if not display:
        print("set-layout-names: cannot open display", file=sys.stderr)
        return 1

    data = b"\0".join(arg.encode() for arg in sys.argv[1:]) + b"\0"
    atom = x.XInternAtom(display, b"_XKB_RULES_NAMES", 0)
    x.XChangeProperty(display, x.XDefaultRootWindow(display), atom, XA_STRING, 8,
                      PROP_MODE_REPLACE, data, len(data))
    x.XCloseDisplay(display)
    return 0


if __name__ == "__main__":
    sys.exit(main())
