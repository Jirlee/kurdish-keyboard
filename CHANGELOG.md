# Changelog

All notable changes to this project are documented in this file.
The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project uses [Semantic Versioning](https://semver.org/).

## [1.0.0] - 2026-12-07

First public release.

### Layout

- Phonetic Kurdish United Keyboard layout for zza, kmr, ckb, hac, sdh, luri and lak,
  including `ڎ ڕ ڤ ڵ ڼ ۋ ۊ ۆ ۇ ە ێ ې` and `ع غ ح`
- Two variants: `basic` for US QWERTY and `qwertz` for German QWERTZ keyboards
- Kurdish digits `٠-٩` on the number row
- Kurdish punctuation `؟ ؛ ،`, and paired brackets that match the key labels in right-to-left text
- QWERTZ variant types no German letters or dead keys
- `Shift` + `Space` types a zero-width non-joiner (ZWNJ)

### Installer

- Per-user install without root, for X11 and Wayland
- Keeps the user's other layouts and XKB options; `uninstall.sh` restores the previous settings exactly
- Merges the layout into an existing `~/.config/xkb/rules/evdev.xml`
- GNOME on Wayland: adds the layout to the input sources automatically
- X11: loads the layout at login; on XFCE, adds the keyboard layout indicator with the "Ku" icon
- Desktop settings list the layout under each Kurdish language (ckb, kmr, sdh, lki, hac, zza)

### Quality

- CI compiles every variant with `xkbcomp` and `libxkbcommon`, tests install and uninstall
  on a virtual X display, and runs ShellCheck and an XML check

[1.0.0]: https://github.com/Jirlee/kurdish-keyboard/releases/tag/v1.0.0
