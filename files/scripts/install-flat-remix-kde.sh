#!/usr/bin/bash
set -euo pipefail

# Flat Remix for KDE Plasma, from the same author as the GTK and icon themes.
#
# flat-remix-kde ships three finished trees, so the build copies them instead of
# running make or a theme compiler:
#
#   color-schemes/        FlatRemixBlue.colors (Plasma 6 colour scheme)
#   aurorae/themes/       window decorations, Flat-Remix through -Darkest
#   plasma/look-and-feel/ complete look-and-feel packages, one per accent
#
# The look-and-feel packages are what makes the theme selectable in System
# Settings; the colour scheme alone would only show up in Colours. The GTK and
# icon halves come from install-flat-remix-themes.sh, which the Deckstation
# recipe runs before this one, so a GTK app opens in the same palette.
#
# A failed download is a warning, like the GTK script: Papirus and Breeze stay
# as the fallback rather than a failed build. Only a completely empty install
# is an error, because that is not a themed desktop.
#
# Overridable for testing: KDE_SHA, WORK_DIR, COLOUR_SCHEME_DIR, AURORAE_DIR,
# LOOKANDFEEL_DIR.
KDE_SHA="${KDE_SHA:-18ac464d5b77dd140aeb6c6b98d687c086959247}"
WORK_DIR="${WORK_DIR:-$(mktemp -d)}"
COLOUR_SCHEME_DIR="${COLOUR_SCHEME_DIR:-/usr/share/color-schemes}"
AURORAE_DIR="${AURORAE_DIR:-/usr/share/aurorae/themes}"
LOOKANDFEEL_DIR="${LOOKANDFEEL_DIR:-/usr/share/plasma/look-and-feel}"

cleanup() {
    [[ -n "${KEEP_WORK_DIR:-}" ]] || rm -rf "$WORK_DIR"
}
trap cleanup EXIT

warn() {
    printf 'warning: %s\n' "$*" >&2
}

installed=0

install -d -m 755 "$COLOUR_SCHEME_DIR" "$AURORAE_DIR" "$LOOKANDFEEL_DIR"

url="https://codeload.github.com/daniruiz/flat-remix-kde/tar.gz/${KDE_SHA}"
if curl -fsSL --retry 3 --retry-delay 2 -o "$WORK_DIR/kde.tar.gz" "$url" \
    && tar -xzf "$WORK_DIR/kde.tar.gz" -C "$WORK_DIR" --strip-components=1; then
    for entry in "$WORK_DIR"/color-schemes/*.colors; do
        [[ -f "$entry" ]] || continue
        install -m 644 "$entry" "$COLOUR_SCHEME_DIR/"
        installed=$((installed + 1))
    done
    if [[ -d "$WORK_DIR/aurorae/themes" ]]; then
        cp -a "$WORK_DIR/aurorae/themes/." "$AURORAE_DIR/"
        installed=$((installed + 1))
    fi
    if [[ -d "$WORK_DIR/plasma/look-and-feel" ]]; then
        cp -a "$WORK_DIR/plasma/look-and-feel/." "$LOOKANDFEEL_DIR/"
        installed=$((installed + 1))
    fi
else
    warn "could not download flat-remix-kde at $KDE_SHA"
fi

if (( installed == 0 )); then
    printf 'error: Flat Remix for KDE installed nothing; the Deckstation theme is missing\n' >&2
    exit 1
fi

printf 'Flat Remix for KDE: %s colour scheme, aurorae and look-and-feel trees in place.\n' \
    "$(find "$COLOUR_SCHEME_DIR" -maxdepth 1 -name 'FlatRemix*.colors' | wc -l)"
