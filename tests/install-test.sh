#!/usr/bin/env bash
# Install and uninstall in a temporary home and check that the user's settings survive.
# The X11 checks change the active keyboard layout, so they only run with KU_TEST_X11=1
# (CI runs them on a virtual display: KU_TEST_X11=1 xvfb-run tests/install-test.sh).
# Never touches your real home folder.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FAKE_HOME="$(mktemp -d)"
trap 'rm -rf "$FAKE_HOME"' EXIT

failures=0
check() {  # check DESCRIPTION EXPECTED ACTUAL
    if [[ "$2" == "$3" ]]; then
        echo "ok    $1"
    else
        echo "FAIL  $1: expected '$2', got '$3'"
        failures=$((failures + 1))
    fi
}
run() {  # run SESSION SCRIPT
    env -u XDG_CONFIG_HOME -u XDG_DATA_HOME -u BASE_LAYOUT -u TOGGLE \
        HOME="$FAKE_HOME" XDG_SESSION_TYPE="$1" XDG_CURRENT_DESKTOP=test "$ROOT/$2" > /dev/null
}
query() { setxkbmap -query | awk -v key="$1:" '$1 == key { print $2 }'; }
registry_layouts() {
    python3 - "$FAKE_HOME/.config/xkb/rules/evdev.xml" <<'EOF'
import sys, xml.etree.ElementTree as ET
print(",".join(n.text for n in ET.parse(sys.argv[1]).getroot().iter("name") if n.text))
EOF
}

# --- Registry: an existing user file is merged, not replaced -----------------------------
mkdir -p "$FAKE_HOME/.config/xkb/rules"
cat > "$FAKE_HOME/.config/xkb/rules/evdev.xml" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<xkbConfigRegistry version="1.1">
  <layoutList>
    <layout><configItem><name>my_layout</name><description>Mine</description></configItem></layout>
  </layoutList>
</xkbConfigRegistry>
EOF

run wayland install.sh
run wayland install.sh
check "registry keeps other layouts, adds Kurdish once" "my_layout,ku_custom,qwertz" "$(registry_layouts)"
check "layout file installed" "yes" "$([[ -f "$FAKE_HOME/.config/xkb/symbols/ku_custom" ]] && echo yes || echo no)"
run wayland uninstall.sh
check "uninstall keeps other layouts in registry" "my_layout" "$(registry_layouts)"
rm -f "$FAKE_HOME/.config/xkb/rules/evdev.xml"
run wayland install.sh
run wayland uninstall.sh
check "uninstall deletes a registry file it created" "no" \
    "$([[ -e "$FAKE_HOME/.config/xkb/rules/evdev.xml" ]] && echo yes || echo no)"

# --- X11: other layouts and options are kept, and restored on uninstall ------------------
if [[ "${KU_TEST_X11:-}" == 1 && -n "${DISPLAY:-}" ]]; then
    setxkbmap -layout us,fr -variant ",azerty" -option "" -option caps:escape

    run x11 install.sh
    run x11 install.sh
    check "X11 layouts after install" "us,fr,ku_custom" "$(query layout)"
    check "X11 variants after install" ",azerty,basic" "$(query variant)"
    check "X11 options after install" "caps:escape,grp:alt_shift_toggle" "$(query options)"

    run x11 uninstall.sh
    check "X11 layouts restored" "us,fr" "$(query layout)"
    check "X11 variants restored" ",azerty" "$(query variant)"
    check "X11 options restored" "caps:escape" "$(query options)"
else
    echo "skip  X11 checks (set KU_TEST_X11=1 and run under xvfb-run)"
fi

leftovers="$(find "$FAKE_HOME" -type f | sed "s|$FAKE_HOME/||")"
check "no files left after uninstall" "" "$leftovers"

[[ $failures -eq 0 ]] || { echo "$failures check(s) failed"; exit 1; }
echo "All install checks passed."
