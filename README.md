<p align="center"><img src="icons/ku-keyboard.svg" width="96" alt="Ku"></p>

# Unified Kurdish Keyboard for Linux

[![CI](https://github.com/Jirlee/kurdish-keyboard/actions/workflows/ci.yml/badge.svg)](https://github.com/Jirlee/kurdish-keyboard/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/Jirlee/kurdish-keyboard)](https://github.com/Jirlee/kurdish-keyboard/releases/latest)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue)](LICENSE)

A phonetic **Unified Kurdish Keyboard** layout for Linux (XKB) for **zza, kmr, ckb, hac, sdh, luri, lak**,
including the extended letters `ڎ ڕ ڤ ڵ ڼ ۋ ۊ ۆ ۇ ە ێ ې` and `ع غ ح`, with Latin letters on `AltGr`.

Works on any Linux distribution, on both **X11** and **Wayland**. No root access required.
Tested on **Debian 13 (trixie)** with **XFCE on X11**.

## Features

- Phonetic mapping: each letter sits on the Latin key that sounds like it (`b` → `ب`, `l` → `ل`, …)
- Two variants: `basic` for US QWERTY, `qwertz` for German QWERTZ keyboards
- Per-user install in `~/.config/xkb`, so no `sudo` and no changes to system files
- Shows up as **Unified Kurdish Keyboard** in GNOME and KDE keyboard settings
- On X11: loaded automatically at login, switch layouts with **Alt + Shift**
- "Ku" icon with a yellow shadow, shown in the XFCE keyboard layout indicator

## Layout

`Shift` gives the second Kurdish letter on a key. `AltGr` (the right Alt key) and `Shift` + `AltGr` give
Latin letters used to write Kurdish.

| Key | Normal | Shift | AltGr | Shift + AltGr |   | Key | Normal | Shift | AltGr | Shift + AltGr |
|:---:|:---:|:---:|:---:|:---:|---|:---:|:---:|:---:|:---:|:---:|
| `q` | ق | ظ | – | q |   | `g` | گ | غ | ġ | Ġ |
| `w` | و | ۇ | ẅ | w |   | `h` | ه | ح | ħ | Ħ |
| `e` | ە | ة | ə | Ə |   | `j` | ج | أ | j | J |
| `r` | ر | ڕ | ŗ | Ŗ |   | `k` | ک | ك | k | K |
| `t` | ت | ط | t | T |   | `l` | ل | ڵ | ľ | – |
| `y` | ی | ێ | î | ê |   | `z` | ز | ژ | ẑ | Ẑ |
| `u` | ئ | ع | ƹ | Ƹ |   | `x` | خ | ض | x | X |
| `i` | ې | ؤ | ᴉ | ě |   | `c` | چ | ص | ç | Ç |
| `o` | ۊ | ۆ | ü | û |   | `v` | ۋ | ڤ | ṿ | Ṿ |
| `p` | پ | ث | p | P |   | `b` | ب | ي | b | B |
| `a` | ا | آ | a | A |   | `n` | ن | ڼ | ŋ | – |
| `s` | س | ش | ŝ | Ŝ |   | `m` | م | ـ | ş | Ş |
| `d` | د | ڎ | đ | d |   | `,` | ، | > | , | – |
| `f` | ف | إ | f | F |   | `Space` | space | ZWNJ | space | ZWNJ |

– means that no letter is assigned. On QWERTZ, `q`, `l` and `n` keep the character of the German layout there
(for example `AltGr` + `q` = `@`).

### Digits and Symbols

The number row types Kurdish digits. `Shift` keeps the symbols of your base layout (`us` or `de`).

| Key | `1` | `2` | `3` | `4` | `5` | `6` | `7` | `8` | `9` | `0` |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| Normal | ١ | ٢ | ٣ | ٤ | ٥ | ٦ | ٧ | ٨ | ٩ | ٠ |

Kurdish punctuation:

| Key | QWERTY (`basic`) | QWERTZ (`qwertz`) |
|:---:|:----------------:|:-----------------:|
| ؟ | `Shift` + `/` | `Shift` + `ß` |
| ؛ | `;` | `ö` |
| ; | `AltGr` + `;` | `AltGr` + `ö` |
| ، | `,` | `,` |
| , | `AltGr` + `,` | `AltGr` + `,` |

Brackets `( ) [ ] { } < >` are swapped, so in right-to-left text they look the same as the label on the key.

On the QWERTZ variant the German letters `ü ö ä ß` and the dead keys `^ ´` are replaced
by symbols:

| Key | Normal | Shift |   | Key | Normal | Shift |
|:---:|:------:|:-----:|---|:---:|:------:|:-----:|
| `^` | ^ | ° |   | `ä` | ' | " |
| `ß` | # | ؟ |   | `#` | \\ | \| |
| `´` | + | * |   | `<` | > | < |
| `ü` | ] | } |   | `,` | ، | > |
| `+` | [ | { |   | `.` | . | < |
| `ö` | ؛ | : |   | `-` | - | _ |

All other punctuation is inherited from the base layout.

## Hawrami Alphabet (ئەلفابێتی هۆرامی)

Kurdish letters with their Latin equivalents. The [layout table](#layout) shows which Latin letters
the keyboard types with `AltGr`.

| Letter | Latin |   | Letter | Latin |
|:------:|:-----:|---|:------:|:-----:|
| ئـ | Əə |   | ف | Ff |
| ا | Aa |   | ڤ | Vv |
| ب | Bb |   | ق | Qq |
| پ | Pp |   | ک | Kk |
| ت | Tt |   | ل | Ll |
| ج | Jj |   | ڵ | ľ |
| چ | Çç |   | م | Mm |
| ح | Ħħ |   | ن | Nn |
| خ | Xx |   | ڼ | ŋ |
| د | Dd |   | هـ | Hh |
| ڎ | đ |   | ۋ | Ṿṿ |
| ر | Rr |   | و | w, u |
| ڕ | Ŗŗ |   | ۊ | ü |
| ز | Zz |   | ۇ / وو | ẅ |
| ژ | Jj, Ẑẑ |   | ۆ | o |
| س | Ss |   | ە | e |
| ش | Şş, Ŝŝ |   | ی | y, i |
| ع | Ƹƹ |   | ێ | ê |
| غ | Ġġ |   | ې | ᴉ |

## Requirements

- Any Linux distribution with an X11 or Wayland session
- `python3` (preinstalled on almost every desktop distribution)
- On **X11** only, `setxkbmap` and `xkbcomp`:

| Distribution           | Command                                        |
|------------------------|------------------------------------------------|
| Debian / Ubuntu / Mint | `sudo apt install x11-xkb-utils`               |
| Fedora                 | `sudo dnf install setxkbmap xkbcomp`           |
| Arch / Manjaro         | `sudo pacman -S xorg-setxkbmap xorg-xkbcomp`   |
| openSUSE               | `sudo zypper install setxkbmap xkbcomp`        |

Check your session type with `echo $XDG_SESSION_TYPE`.

## Installation

```bash
git clone --branch v1.0.0 https://github.com/Jirlee/kurdish-keyboard.git
cd kurdish-keyboard
./install.sh
```

Or download the archive from the [latest release](https://github.com/Jirlee/kurdish-keyboard/releases/latest),
check it against `SHA256SUMS`, unpack it and run `./install.sh`.

The installer keeps your other keyboard layouts and options, and you can run it again at any time
(for example after updating to a new release). On every session it:

1. Copies `symbols/ku_custom` to `~/.config/xkb/symbols/`
2. Adds the layout to `~/.config/xkb/rules/evdev.xml`, so desktop settings list it under Kurdish,
   Central Kurdish, Northern Kurdish, Southern Kurdish, Laki, Gurani and Zazaki.
   An existing file is merged, not replaced.
3. Copies the "Ku" icon to `~/.local/share/icons/` and `~/.local/share/xfce4/xkb/flags/`

### Wayland (GNOME, KDE Plasma, …)

- **GNOME:** the installer adds **Unified Kurdish Keyboard** to your input sources next to your current
  layouts. Switch with **Super + Space**. If it does not type Kurdish right away, log out and back in once.
- **KDE Plasma:** log out and back in, then System Settings → Keyboard → Layouts → Add → **Unified Kurdish Keyboard**

The QWERTZ variant is picked automatically when your first layout is German, Austrian, Swiss, Czech,
Slovak, Hungarian, Slovenian or Croatian.

### X11 (XFCE, MATE, Cinnamon, LXQt, …)

The installer also:

1. Adds Kurdish after your current layouts (e.g. `de,fa` becomes `de,fa,ku_custom`) and keeps your
   XKB options such as `caps:escape`. It picks the variant (`qwertz` or `basic`) that matches your first layout
2. Saves your previous settings, so `uninstall.sh` can restore them exactly
3. Creates the loader script `~/.local/bin/ku-keyboard`
4. Adds `~/.config/autostart/ku-keyboard.desktop` so the layout is loaded at every login
5. Loads the layout right away
6. On XFCE, adds the keyboard layout indicator to the panel (if `xfce4-xkb-plugin` is installed),
   so the **Ku** icon shows while the Kurdish layout is active

GNOME and KDE on X11 may reset the layout at login. There, add **Unified Kurdish Keyboard** in the keyboard settings instead.

#### Options

Set these environment variables to override the X11 defaults:

```bash
BASE_LAYOUT=us TOGGLE=grp:win_space_toggle ./install.sh
```

| Variable      | Default                 | Description                         |
|---------------|-------------------------|-------------------------------------|
| `BASE_LAYOUT` | your current layouts    | Layouts to keep next to Kurdish, e.g. `us` or `de,us` |
| `TOGGLE`      | your current shortcut, or `grp:alt_shift_toggle` | XKB option for switching layouts |

## Usage

- Press **Alt + Shift** (X11) or your desktop's shortcut (Wayland) to switch to Kurdish
- Press **Shift + Space** to insert a zero-width non-joiner (ZWNJ)
- On X11, if the layout is lost (for example after XFCE resets it), run `ku-keyboard` again

To try it once on X11 without installing anything:

```bash
setxkbmap -layout de,ku_custom -variant ,qwertz -option grp:alt_shift_toggle -print \
    | xkbcomp -I"$PWD" -w 0 - "$DISPLAY"
```

## Uninstall

```bash
./uninstall.sh
```

Removes every installed file and the Kurdish entry from `evdev.xml` and from GNOME's input sources.
On X11 it restores the layouts and options you had before the first install.

## Development

Check that every variant compiles before opening a pull request:

```bash
tests/validate.sh
```

It compiles the layout with `xkbcomp` (X11) and, if installed, `xkbcli` from `libxkbcommon` (Wayland).

`tests/install-test.sh` installs and uninstalls in a temporary home folder and checks that other layouts,
options and `evdev.xml` entries survive. Its X11 part changes the active layout, so it only runs with
`KU_TEST_X11=1`, on a virtual display:

```bash
KU_TEST_X11=1 xvfb-run -a -s "-noreset" tests/install-test.sh
```

Both tests, ShellCheck and an XML check run on every pull request.

## How It Works

Linux handles keyboard layouts with **XKB**. A layout is a *symbols* file that maps physical key codes
(`<AD01>` is the key labelled `Q` on QWERTY) to characters:

```xkb
key <AC01> { [ U0627, U0622, a, A ] }; // a: ا / آ / a / A
```

Each key has a list of levels: the first entry is typed normally, the second with `Shift`, the third
with `AltGr` and the fourth with `Shift` + `AltGr`.
Characters are written as Unicode code points (`U0627` = `ا`).

- **Wayland:** the compositor uses `libxkbcommon`, which also searches `~/.config/xkb/`.
  `rules/evdev.xml` registers the layout name so GNOME and KDE list it in their settings.
- **X11:** `setxkbmap -print` builds a full keymap that uses both your base layout and `ku_custom`,
  and `xkbcomp -I~/.config/xkb` compiles it into the running X server.

## Project Structure

```
.
├── symbols/
│   └── ku_custom   # XKB layout definition
├── rules/
│   └── evdev.xml    # Registers the layout for desktop settings
├── icons/
│   ├── ku-keyboard.svg  # "Ku" icon
│   └── ku-flag.svg      # Same icon, shaped for the XFCE layout indicator
├── tools/
│   ├── rules-registry.py        # Adds/removes the layout in evdev.xml
│   ├── gnome-input-sources.py   # Adds/removes the layout in GNOME input sources
│   └── set-layout-names.py      # Tells panel indicators which layouts are loaded (X11)
├── tests/
│   ├── validate.sh      # Compiles every variant
│   └── install-test.sh  # Install/uninstall round trip
├── install.sh       # Per-user installer
├── uninstall.sh     # Removes everything installed
└── README.md
```

## Contributing

Bug reports and layout requests are welcome, see [CONTRIBUTING.md](CONTRIBUTING.md).
Security problems are reported privately, see [SECURITY.md](SECURITY.md).
Changes are listed in [CHANGELOG.md](CHANGELOG.md).

## License

[MIT](LICENSE) © 2026 Jirlee Team

## Author

Made by **[Jirlee Team](https://github.com/Jirlee)**.

🌐 Website: [jirlee.com](https://jirlee.com)
