#!/usr/bin/env bash
# Install the Unified Kurdish Keyboard layout for the current user (X11 and Wayland, no root needed).
# Safe to run again: it updates the installed files and keeps your other layouts and options.
set -euo pipefail

SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
DATA_DIR="${XDG_DATA_HOME:-$HOME/.local/share}"
XKB_DIR="$CONFIG_DIR/xkb"
BIN_DIR="$HOME/.local/bin"
AUTOSTART_DIR="$CONFIG_DIR/autostart"
TOOLS_DIR="$DATA_DIR/ku-keyboard"
STATE_FILE="$TOOLS_DIR/x11-state"
SESSION="${XDG_SESSION_TYPE:-x11}"
DESKTOP="${XDG_CURRENT_DESKTOP:-}"
LAYOUT="ku_custom"

die() { echo "Error: $*" >&2; exit 1; }
need() { command -v "$1" > /dev/null || die "'$1' is not installed. $2"; }

# Kurdish variant that matches the letter positions of a base layout.
variant_for() {
    case "$1" in
        de|at|ch|cz|sk|hu|si|hr) echo "qwertz" ;;
        *)                       echo "basic" ;;
    esac
}

# --- Pre-flight checks -------------------------------------------------------------------
need python3 "Install python3 with your package manager."
if [[ "$SESSION" != "wayland" ]]; then
    need setxkbmap "See 'Requirements' in README.md."
    need xkbcomp "See 'Requirements' in README.md."
    [[ -n "${DISPLAY:-}" ]] || die "no X display found. Run this script inside your desktop session."
fi

# --- Files (all sessions) ----------------------------------------------------------------
install -Dm644 "$SRC_DIR/symbols/$LAYOUT" "$XKB_DIR/symbols/$LAYOUT"
install -Dm755 -t "$TOOLS_DIR" "$SRC_DIR"/tools/*.py

# "Ku" icon: application icon, and the flag shown by the XFCE keyboard layout plugin.
install -Dm644 "$SRC_DIR/icons/ku-keyboard.svg" "$DATA_DIR/icons/hicolor/scalable/apps/ku-keyboard.svg"
install -Dm644 "$SRC_DIR/icons/ku-flag.svg" "$DATA_DIR/xfce4/xkb/flags/ku.svg"
install -Dm644 "$SRC_DIR/icons/ku-flag.svg" "$DATA_DIR/xfce4/xkb/flags/$LAYOUT.svg"

# Registry entry, so desktop settings list the layout. Merged into an existing file if there is one.
python3 "$TOOLS_DIR/rules-registry.py" add "$SRC_DIR/rules/evdev.xml" "$XKB_DIR/rules/evdev.xml"

# Remove files left by older versions that used the name "ckb_custom".
rm -f "$XKB_DIR/symbols/ckb_custom" "$BIN_DIR/ckb-keyboard" "$AUTOSTART_DIR/ckb-keyboard.desktop"

# --- Wayland -----------------------------------------------------------------------------
if [[ "$SESSION" == "wayland" ]]; then
    if [[ "$DESKTOP" == *GNOME* ]] && command -v gsettings > /dev/null; then
        # An empty GNOME list means "use the system layout"; keep it when adding Kurdish.
        system_layout="$(localectl status 2> /dev/null | awk '/X11 Layout:/ { split($3, a, ","); print a[1] }')"
        base="$(python3 "$TOOLS_DIR/gnome-input-sources.py" first-layout)"
        base="${base:-${system_layout:-us}}"
        python3 "$TOOLS_DIR/gnome-input-sources.py" add "$(variant_for "$base")" "$base"
        echo "Done. Unified Kurdish Keyboard was added to your input sources. Switch with Super + Space."
        echo "If it does not type Kurdish yet, log out and back in once."
    else
        echo "Done. Log out and back in, then add the layout in your keyboard settings:"
        echo "  KDE:   System Settings > Keyboard > Layouts > Add > Unified Kurdish Keyboard"
        echo "  Other: add the layout \"$LAYOUT\" in your desktop's keyboard settings"
    fi
    exit 0
fi

# --- X11 ---------------------------------------------------------------------------------
# Current settings, with the Kurdish layout taken out (it is there when the script runs again).
query() { setxkbmap -query | awk -v key="$1:" '$1 == key { print $2 }'; }
IFS=, read -r -a cur_layouts <<< "$(query layout)"
IFS=, read -r -a cur_variants <<< "$(query variant)"
base_layouts=()
base_variants=()
for i in "${!cur_layouts[@]}"; do
    [[ "${cur_layouts[$i]}" == "$LAYOUT" ]] && continue
    base_layouts+=("${cur_layouts[$i]}")
    base_variants+=("${cur_variants[$i]:-}")
done
model="$(query model)"
options="$(query options)"

# Remember the settings from before the first install, so uninstall.sh can restore them.
if [[ ! -f "$STATE_FILE" ]]; then
    base_layout_list="$(IFS=,; echo "${base_layouts[*]}")"
    base_variant_list="$(IFS=,; echo "${base_variants[*]}")"
    printf 'layout=%s\nvariant=%s\noptions=%s\nmodel=%s\n' \
        "${base_layout_list:-us}" "$base_variant_list" "$options" "$model" > "$STATE_FILE"
fi

# BASE_LAYOUT overrides the detected layouts, e.g. BASE_LAYOUT=us or BASE_LAYOUT=de,us.
if [[ -n "${BASE_LAYOUT:-}" ]]; then
    IFS=, read -r -a base_layouts <<< "$BASE_LAYOUT"
    base_variants=()
fi
[[ ${#base_layouts[@]} -gt 0 ]] || base_layouts=(us)
[[ ${#base_layouts[@]} -le 3 ]] || die "X11 supports at most 4 layouts. Remove one, then run this script again."

VARIANT="$(variant_for "${base_layouts[0]}")"
layouts="$(IFS=,; echo "${base_layouts[*]}"),$LAYOUT"
variants=""
for i in "${!base_layouts[@]}"; do variants+="${base_variants[$i]:-},"; done
variants+="$VARIANT"

# Keep the user's options. Add a layout switch shortcut only if there is none,
# or replace the existing one when TOGGLE is given.
IFS=, read -r -a option_list <<< "$options"
kept=()
for opt in "${option_list[@]}"; do
    [[ -n "${TOGGLE:-}" && "$opt" == grp:* ]] || kept+=("$opt")
done
if [[ -n "${TOGGLE:-}" ]] || ! printf '%s\n' "${kept[@]}" | grep -q '^grp:'; then
    kept+=("${TOGGLE:-grp:alt_shift_toggle}")
fi
options="$(IFS=,; echo "${kept[*]}")"
toggle="$(printf '%s\n' "${kept[@]}" | grep -m1 '^grp:')"

echo "Layouts: $layouts | Kurdish variant: $VARIANT | Options: $options"

# Loader script: compiles the keymap with the user's XKB directory and loads it into the X server.
install -d "$BIN_DIR"
{
    echo '#!/usr/bin/env bash'
    echo '# Generated by install.sh: load the Unified Kurdish Keyboard into the running X server.'
    printf 'setxkbmap -layout %q -variant %q -option "" -option %q -print \\\n' "$layouts" "$variants" "$options"
    # shellcheck disable=SC2016 # $DISPLAY is expanded by the generated script, not here.
    printf '    | xkbcomp -I%q -w 0 - "$DISPLAY"\n' "$XKB_DIR"
    echo '# Publish the layout names, so panel indicators show the Ku icon.'
    printf 'python3 %q evdev %q %q %q %q 2> /dev/null || true\n' \
        "$TOOLS_DIR/set-layout-names.py" "${model:-pc105}" "$layouts" "$variants" "$options"
} > "$BIN_DIR/ku-keyboard"
chmod 755 "$BIN_DIR/ku-keyboard"

install -d "$AUTOSTART_DIR"
cat > "$AUTOSTART_DIR/ku-keyboard.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Unified Kurdish Keyboard
Comment=Load the Unified Kurdish Keyboard layout
Icon=ku-keyboard
Exec=sh -c "sleep 3 && $BIN_DIR/ku-keyboard"
X-GNOME-Autostart-enabled=true
EOF

"$BIN_DIR/ku-keyboard"

# XFCE: add the keyboard layout indicator to the panel, so the Ku icon is visible.
if [[ "$DESKTOP" == *XFCE* ]] && command -v xfconf-query > /dev/null; then
    if xfconf-query -c xfce4-panel -p /plugins -lv 2> /dev/null | grep -qE '[[:space:]]xkb$'; then
        :   # Indicator already on the panel.
    elif [[ -f /usr/share/xfce4/panel/plugins/xkb.desktop ]]; then
        xfce4-panel --add=xkb && echo "Added the keyboard layout indicator to the XFCE panel."
    else
        echo "Tip: install xfce4-xkb-plugin to show the Ku icon in the XFCE panel."
    fi
fi

case "$toggle" in
    grp:alt_shift_toggle)  shortcut="Alt+Shift" ;;
    grp:win_space_toggle)  shortcut="Super+Space" ;;
    grp:ctrl_shift_toggle) shortcut="Ctrl+Shift" ;;
    *)                     shortcut="your layout switch shortcut ($toggle)" ;;
esac
echo "Done. Press $shortcut to switch to Kurdish."
