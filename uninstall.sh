#!/usr/bin/env bash
# Remove the Unified Kurdish Keyboard layout and restore the keyboard settings from before the install.
set -euo pipefail

CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
DATA_DIR="${XDG_DATA_HOME:-$HOME/.local/share}"
TOOLS_DIR="$DATA_DIR/ku-keyboard"
STATE_FILE="$TOOLS_DIR/x11-state"
SESSION="${XDG_SESSION_TYPE:-x11}"
DESKTOP="${XDG_CURRENT_DESKTOP:-}"
LAYOUT="ku_custom"

# Desktop settings first, while the helper scripts are still installed.
if [[ "$SESSION" == "wayland" && "$DESKTOP" == *GNOME* ]] && command -v gsettings > /dev/null \
    && [[ -f "$TOOLS_DIR/gnome-input-sources.py" ]]; then
    python3 "$TOOLS_DIR/gnome-input-sources.py" remove
fi
if [[ -f "$TOOLS_DIR/rules-registry.py" ]]; then
    python3 "$TOOLS_DIR/rules-registry.py" remove "$CONFIG_DIR/xkb/rules/evdev.xml"
fi

# X11: restore the layouts and options saved by install.sh.
restored=""
if [[ "$SESSION" != "wayland" ]] && command -v setxkbmap > /dev/null && [[ -n "${DISPLAY:-}" ]]; then
    layout="" variant="" options="" model=""
    if [[ -f "$STATE_FILE" ]]; then
        while IFS='=' read -r key value; do
            case "$key" in
                layout)  layout="$value" ;;
                variant) variant="$value" ;;
                options) options="$value" ;;
                model)   model="$value" ;;
            esac
        done < "$STATE_FILE"
    else
        # No saved state (installed by an older version): drop the Kurdish layout from the current settings.
        query() { setxkbmap -query | awk -v key="$1:" '$1 == key { print $2 }'; }
        IFS=, read -r -a layouts <<< "$(query layout)"
        IFS=, read -r -a variants <<< "$(query variant)"
        for i in "${!layouts[@]}"; do
            [[ "${layouts[$i]}" == "$LAYOUT" ]] && continue
            layout+="${layouts[$i]},"
            variant+="${variants[$i]:-},"
        done
        layout="${layout%,}" variant="${variant%,}"
        options="$(query options)"
    fi
    args=(-layout "${layout:-us}" -variant "$variant" -option "")
    [[ -n "$options" ]] && args+=(-option "$options")
    [[ -n "$model" ]] && args+=(-model "$model")
    setxkbmap "${args[@]}"
    restored="${layout:-us}"
fi

rm -f "$CONFIG_DIR/xkb/symbols/$LAYOUT" \
      "$HOME/.local/bin/ku-keyboard" \
      "$CONFIG_DIR/autostart/ku-keyboard.desktop" \
      "$DATA_DIR/icons/hicolor/scalable/apps/ku-keyboard.svg" \
      "$DATA_DIR/xfce4/xkb/flags/ku.svg" \
      "$DATA_DIR/xfce4/xkb/flags/$LAYOUT.svg"
rm -rf "$TOOLS_DIR"

if [[ -n "$restored" ]]; then
    echo "Removed. Keyboard layouts restored to: $restored"
elif [[ "$SESSION" == "wayland" && "$DESKTOP" != *GNOME* ]]; then
    echo "Removed. Also remove \"Unified Kurdish Keyboard\" from your keyboard settings."
else
    echo "Removed."
fi
