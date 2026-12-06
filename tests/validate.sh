#!/usr/bin/env bash
# Compile every layout variant with xkbcomp (X11) and libxkbcommon (Wayland).
# Exits non-zero if a variant does not compile cleanly.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

VARIANTS=("us basic" "de qwertz")
status=0

pass() { echo "ok    $*"; }
fail() { echo "FAIL  $*"; status=1; }

for spec in "${VARIANTS[@]}"; do
    read -r base variant <<< "$spec"
    keymap="$TMP/$variant.xkb"
    cat > "$keymap" <<KEYMAP
xkb_keymap {
    xkb_keycodes { include "evdev+aliases(qwerty)" };
    xkb_types    { include "complete" };
    xkb_compat   { include "complete" };
    xkb_symbols  { include "pc+$base+ku_custom($variant):2+inet(evdev)" };
};
KEYMAP

    # xkbcomp exits 0 even on syntax errors, so any output counts as a failure.
    out="$(xkbcomp -I"$ROOT" -w 1 -xkm "$keymap" "$TMP/$variant.xkm" 2>&1 || true)"
    if [[ -z "$out" && -s "$TMP/$variant.xkm" ]]; then
        pass "xkbcomp      $base + ku_custom($variant)"
    else
        fail "xkbcomp      $base + ku_custom($variant)"
        echo "$out"
    fi

    if command -v xkbcli > /dev/null; then
        if out="$(xkbcli compile-keymap --include "$ROOT" --include-defaults \
                --layout "$base,ku_custom" --variant ",$variant" 2>&1 > /dev/null)"; then
            pass "libxkbcommon $base + ku_custom($variant)"
        else
            fail "libxkbcommon $base + ku_custom($variant)"
            echo "$out"
        fi
    else
        echo "skip  libxkbcommon (xkbcli not installed)"
    fi
done

exit "$status"
