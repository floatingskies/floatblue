#!/usr/bin/bash
set -euo pipefail

# Last check before the image is committed.
#
# The desktop is a set of files across several packages, so a missing stylesheet
# or a typo in the GTK4 app would otherwise only surface at login. This script
# fails the build on anything the user would notice immediately.
#
# Overridable for testing: THEME_DIR, ICONS_DIR, DCONF_DIR, GTK3_FILE, GTK4_FILE,
# APP, CLI, LIBEXEC_DIR, UNIT_DIR.

THEME_DIR="${THEME_DIR:-/usr/share/themes/Flat-Remix-GTK-Blue-Dark}"
ICONS_DIR="${ICONS_DIR:-/usr/share/icons}"
DCONF_DIR="${DCONF_DIR:-/etc/dconf/db/local.d}"
GTK3_FILE="${GTK3_FILE:-/etc/gtk-3.0/settings.ini}"
GTK4_FILE="${GTK4_FILE:-/etc/gtk-4.0/settings.ini}"
GDM_HELPER="${GDM_HELPER:-/usr/libexec/floatblue/gdm-wallpaper}"
GDM_THEME="${GDM_THEME:-/usr/libexec/floatblue/gdm-theme}"
GDM_DCONF="${GDM_DCONF:-/etc/dconf/db/gdm.d/01-floatblue-login}"
GDM_PROFILE="${GDM_PROFILE:-/etc/dconf/profile/gdm}"
GRESOURCE_FILE="${GRESOURCE_FILE:-/usr/share/gnome-shell/gnome-shell-theme.gresource}"
WALLPAPER_FILE="${WALLPAPER_FILE:-/usr/share/backgrounds/floatblue/glitch-signal.jpg}"
WALLPAPER_DIR="${WALLPAPER_DIR:-/usr/share/backgrounds/floatblue}"
BACKGROUNDS_XML="${BACKGROUNDS_XML:-/usr/share/gnome-background-properties/floatblue.xml}"
PIXMAP="${PIXMAP:-/usr/share/pixmaps/floatblue.png}"
ANSI_LOGO="${ANSI_LOGO:-/usr/share/floatblue/logo.ansi}"
KEYBINDS_FILE="${KEYBINDS_FILE:-/usr/share/floatblue/keybinds.txt}"
APP="${APP:-/usr/bin/floatblue-material}"
CENTRE="${CENTRE:-/usr/bin/floatblue-control-centre}"
NEWS="${NEWS:-/usr/bin/floatblue-news}"
TOUR="${TOUR:-/usr/bin/floatblue-tour}"
CALCULATOR="${CALCULATOR:-/usr/bin/floatblue-calculator}"
CLOCKS="${CLOCKS:-/usr/bin/floatblue-clocks}"
CALENDAR="${CALENDAR:-/usr/bin/floatblue-calendar}"
NOTES="${NOTES:-/usr/bin/floatblue-notes}"
WEBAPPS="${WEBAPPS:-/usr/bin/floatblue-webapps}"
WEBAPP_LAUNCH="${WEBAPP_LAUNCH:-/usr/libexec/floatblue/webapp-launch}"
CLI="${CLI:-/usr/bin/floatblue}"
# The CLI is yogurt; /usr/bin/floatblue is the shim that keeps the old name
# working. Both have to be there, or a script written either side of the split
# fails.
YOGURT="${YOGURT:-/usr/bin/yogurt}"
EGO="${EGO:-/usr/bin/ego}"
EPRO="${EPRO:-/usr/bin/epro}"
KITS="${KITS:-/usr/share/floatblue/kits.tsv}"
TOUR_AUTOSTART="${TOUR_AUTOSTART:-/etc/xdg/autostart/io.github.floatblue.Tour.desktop}"
LIBEXEC_DIR="${LIBEXEC_DIR:-/usr/libexec/floatblue}"
UNIT_DIR="${UNIT_DIR:-/usr/lib/systemd/user}"
DESKTOP_DIR="${DESKTOP_DIR:-/usr/share/applications}"
THEMES_DIR="${THEMES_DIR:-/usr/share/themes}"

warnings=0
failures=0

fail() {
    printf 'error: %s\n' "$*" >&2
    failures=$((failures + 1))
}

warn() {
    printf 'warning: %s\n' "$*" >&2
    warnings=$((warnings + 1))
}

# Theme
#
# Flat Remix GTK is the theme, and each installed accent has the light and the
# dark sheet the colour picker writes into gsettings. The sheet libadwaita apps
# read lives in libadwaita/, which is what theme-setup links.
for file in gtk-3.0/gtk.css gtk-4.0/gtk.css libadwaita/gtk.css index.theme; do
    [[ -r "$THEME_DIR/$file" ]] || fail "$THEME_DIR/$file is missing"
done

# Every colour Appearance offers is a name written straight into gsettings, so
# a missing directory is a dead button.
for colour in Blue Cyan Green Orange Red Teal Violet Yellow; do
    [[ -d "$THEMES_DIR/Flat-Remix-GTK-$colour-Dark" ]] \
        || fail "$THEMES_DIR/Flat-Remix-GTK-$colour-Dark is missing; the colour picker would break"
done
# Flat Remix keeps the shell sheet separate from the GTK accent, so both modes
# are checked: yogurt theme mode switches between them.
for shell in Flat-Remix-Dark Flat-Remix-Light; do
    [[ -r "$THEMES_DIR/$shell/gnome-shell/gnome-shell.css" ]] \
        || fail "$THEMES_DIR/$shell/gnome-shell/gnome-shell.css is missing; the shell would fall back"
done

# Icons

[[ -s "$ICONS_DIR/Flat-Remix-Blue-Dark/index.theme" ]] \
    || warn "the Flat Remix icons are not installed; Papirus and then Adwaita are the fallback"
[[ -d "$ICONS_DIR/Papirus-Dark" || -d "$ICONS_DIR/Papirus" ]] \
    || warn "Papirus is not installed either; icons fall back to Adwaita"

# Desktop layouts are extension switches, so the two shapes that need a package
# are only useful when it is installed. A missing one is a warning, not a
# failure: the layout falls back to the dock and says so.
EXTENSIONS_DIR="${EXTENSIONS_DIR:-/usr/share/gnome-shell/extensions}"
for uuid in dash-to-panel@jderose9.github.com tiling-assistant@leleat-on-github; do
    [[ -d "$EXTENSIONS_DIR/$uuid" ]] \
        || warn "the $uuid extension is not installed; that layout falls back"
done

# GTK settings point at something that exists

for file in "$GTK3_FILE" "$GTK4_FILE"; do
    [[ -r "$file" ]] || { fail "$file is missing"; continue; }
    theme="$(sed -n 's/^gtk-theme-name=//p' "$file" | tail -1)"
    icons="$(sed -n 's/^gtk-icon-theme-name=//p' "$file" | tail -1)"
    [[ -n "$theme" && -d "$THEMES_DIR/$theme" ]] \
        || fail "$file names a GTK theme that is not installed ($theme)"
    [[ -n "$icons" && -d "$ICONS_DIR/$icons" ]] \
        || fail "$file names an icon theme that is not installed ($icons)"
done

# dconf defaults

for file in "$DCONF_DIR"/00-floatblue-gnome "$DCONF_DIR"/01-floatblue-extensions; do
    [[ -r "$file" ]] || fail "$file is missing"
done

# The GTK4 app and the command

for file in "$APP" "$CENTRE" "$NEWS" "$TOUR" "$CALCULATOR" "$CLOCKS" \
    "$CALENDAR" "$NOTES" "$WEBAPPS" "$CLI" "$YOGURT" "$EGO" "$EPRO" \
    "$GDM_HELPER" "$GDM_THEME" "$WEBAPP_LAUNCH" \
    "$LIBEXEC_DIR/theme-setup" "$LIBEXEC_DIR/set-default-shell" \
    "$LIBEXEC_DIR/session-refresh" "$LIBEXEC_DIR/waydroid-setup" \
    "$LIBEXEC_DIR/tour-autostart"; do
    [[ -x "$file" ]] || fail "$file is missing or not executable"
done
for file in "$GDM_HELPER" "$GDM_THEME" "$LIBEXEC_DIR/session-refresh" \
    "$LIBEXEC_DIR/waydroid-setup" "$LIBEXEC_DIR/tour-autostart" \
    "$WEBAPP_LAUNCH"; do
    [[ -x "$file" ]] || continue
    bash -n "$file" || fail "$file does not parse"
done
# The wizard is only useful if the session will actually open it once, and only
# Floatblue's: GNOME's own Tour would race it for the first login.
[[ -r "$TOUR_AUTOSTART" ]] || fail "$TOUR_AUTOSTART is missing"
if [[ -r "$TOUR_AUTOSTART" ]] && ! grep -q 'X-GNOME-Autostart' "$TOUR_AUTOSTART"; then
    fail "$TOUR_AUTOSTART is not a GNOME autostart entry"
fi
if [[ -r "$TOUR_AUTOSTART" ]] \
    && ! grep -qx 'Exec=/usr/libexec/floatblue/tour-autostart' "$TOUR_AUTOSTART"; then
    fail "$TOUR_AUTOSTART does not start tour-autostart"
fi
if command -v rpm >/dev/null 2>&1 && rpm -q gnome-tour >/dev/null 2>&1; then
    fail "gnome-tour is installed; Floatblue Setup is the only welcome tour"
fi
for stale in "$DESKTOP_DIR/org.gnome.Tour.desktop" /etc/xdg/autostart/org.gnome.Tour.desktop; do
    [[ -e "$stale" ]] && fail "$stale still offers GNOME's Tour"
done
# The login screen has its own dconf database; without this file the greeter
# falls back to whatever GDM was built with.
[[ -r "$GDM_DCONF" ]] || fail "$GDM_DCONF is missing"
# A system database only reaches the greeter when GDM has its own profile, so
# both the profile and the Flat Remix theme name have to be there or the login
# falls back to Adwaita.
[[ -r "$GDM_PROFILE" ]] || fail "$GDM_PROFILE is missing"
grep -q 'system-db:gdm' "$GDM_PROFILE" \
    || fail "$GDM_PROFILE does not load the gdm system database"
grep -q "gtk-theme='Flat-Remix-GTK-" "$GDM_DCONF" \
    || fail "$GDM_DCONF does not set a Flat Remix GTK theme"
grep -q "icon-theme='Flat-Remix-" "$GDM_DCONF" \
    || fail "$GDM_DCONF does not set the Flat Remix icon theme"
# The greeter's picture and its shell styling are compiled into the shell
# theme, not read from dconf: GNOME 51 draws #lockDialogGroup with a colour.
# The bundle is only healthy if it still carries the wallpaper and every
# resource the shipped one had, which is what the installer checks before it
# installs anything.
if [[ -r "$GRESOURCE_FILE" ]]; then
    # The image installs glib2-devel for these two tools, and its build step is
    # what bakes the theme in. A missing tool here means that step was skipped,
    # which would leave the login screen unthemed without anyone noticing.
    command -v gresource >/dev/null 2>&1 \
        || fail "gresource is missing; the login theme was never built (glib2-devel is skipped)"
    gresource list "$GRESOURCE_FILE" | grep -q '/floatblue-login\.jpg$' \
        || fail "the login theme is not applied: $GRESOURCE_FILE has no login wallpaper"
    [[ -r "$GRESOURCE_FILE.floatblue-orig" ]] \
        || warn "no $GRESOURCE_FILE.floatblue-orig; the login theme cannot be reverted"
else
    warn "$GRESOURCE_FILE is missing; the login screen keeps the shell default"
fi

# Branding: a dconf default that points at a file nobody installed is a black
# desktop, and an empty fastfetch logo is a blank card.
[[ -r "$WALLPAPER_FILE" ]] || fail "$WALLPAPER_FILE is missing"
grep -Fq "file://$WALLPAPER_FILE" "$DCONF_DIR/00-floatblue-gnome" \
    || fail "$DCONF_DIR/00-floatblue-gnome does not use $WALLPAPER_FILE"

# GNOME Settings reads the wallpaper picker from this XML. Every entry has to
# point at a file that exists, or the picker shows a blank tile.
[[ -r "$BACKGROUNDS_XML" ]] || fail "$BACKGROUNDS_XML is missing"
if [[ -r "$BACKGROUNDS_XML" ]]; then
    python3 - "$BACKGROUNDS_XML" "$WALLPAPER_DIR" <<'PY' || fail "$BACKGROUNDS_XML is not a usable wallpaper list"
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

xml, wallpaper_dir = sys.argv[1], Path(sys.argv[2])
entries = ET.parse(xml).getroot().findall("wallpaper")
if not entries:
    raise SystemExit(f"{xml}: no wallpapers")
for entry in entries:
    filename = entry.findtext("filename")
    if not filename:
        raise SystemExit(f"{xml}: a wallpaper has no filename")
    path = Path(filename)
    if not path.is_file() and not (wallpaper_dir / path.name).is_file():
        raise SystemExit(f"{xml}: missing {filename}")
if not any(wallpaper_dir.iterdir()):
    raise SystemExit(f"{wallpaper_dir}: no wallpapers")
PY
fi

# The distribution wallpaper packages would put Fedora and GNOME galleries
# back into Settings, so the image must not contain them.
if command -v rpm >/dev/null 2>&1; then
    if rpm -qa | grep -Eq '^(desktop-backgrounds-gnome|fedora-workstation-backgrounds|gnome-backgrounds|f[0-9]+-backgrounds)'; then
        fail "a Fedora or GNOME wallpaper package is still installed"
    fi
fi

[[ -s "$PIXMAP" ]] || fail "$PIXMAP is missing or empty"
# The card fastfetch actually prints is the coloured one, read as raw text: a
# file without 24-bit colour sequences would show the mark flat, or not at all.
if [[ ! -s "$ANSI_LOGO" ]]; then
    fail "$ANSI_LOGO is missing or empty; the terminal card would be blank"
elif ! grep -q $'\x1b\[38;2;' "$ANSI_LOGO"; then
    fail "$ANSI_LOGO has no 24-bit colour; regenerate it with render-floatblue-art.py"
fi
# `yogurt shortcuts` pages this file; an empty one is a blank help screen.
if [[ ! -s "$KEYBINDS_FILE" ]]; then
    fail "$KEYBINDS_FILE is missing or empty"
elif ! grep -q 'Super' "$KEYBINDS_FILE"; then
    fail "$KEYBINDS_FILE has no shortcuts in it"
fi
# Each Floatblue app needs a 48x48 PNG: the icon name in the desktop entry has
# to resolve, or the dock shows a generic placeholder next to the others. The
# suite is Floatblue's own, the mark plus the app's object; third-party apps
# keep the icons they ship.
for icon in floatblue io.github.floatblue.ControlCentre io.github.floatblue.Material \
    io.github.floatblue.News io.github.floatblue.Tour \
    io.github.floatblue.Notes io.github.floatblue.Calculator \
    io.github.floatblue.Clocks io.github.floatblue.Calendar \
    io.github.floatblue.WebApps; do
    [[ -s "$ICONS_DIR/hicolor/48x48/apps/$icon.png" ]] \
        || fail "the $icon icon is missing"
done
# The boot screen is Floatblue's own script theme, a glitching mark over its
# own background. Fedora's spinner stays installed with the watermark replaced
# by the Floatblue mark, as a quiet-splash fallback. Either can break silently
# at build time: a missing theme, a missing plugin, or a plymouthd.conf that
# names something else.
PLYMOUTH="${PLYMOUTH_DIR:-/usr/share/plymouth/themes}"
SPINNER="$PLYMOUTH/spinner"
[[ -r "$SPINNER/spinner.plymouth" ]] \
    || fail "the spinner theme is missing (install plymouth-theme-spinner)"
# Both names are checked: the theme draws watermark.png, and the Silverblue
# based images look for silverblue-watermark.png first.
for mark in watermark.png silverblue-watermark.png; do
    [[ -s "$SPINNER/$mark" ]] \
        || fail "the spinner theme has no $mark (the Floatblue mark is missing from the splash)"
done
[[ -s "$SPINNER/animation-0001.png" ]] || fail "the spinner theme has no frames"
PLYMOUTH_PLUGIN=""
for candidate in "${PLYMOUTH_PLUGIN_DIR:-/usr/lib64/plymouth}/two-step.so" \
    /usr/lib64/plymouth/two-step.so /usr/lib/plymouth/two-step.so \
    /usr/lib/*-linux-gnu*/plymouth/two-step.so; do
    [[ -e "$candidate" ]] && PLYMOUTH_PLUGIN="$candidate" && break
done
[[ -n "$PLYMOUTH_PLUGIN" ]] \
    || fail "the plymouth two-step plugin is missing (plymouth-plugin-two-step)"

# The selected theme is a script-plugin theme: the mark, the frames and the
# background are ours, and plymouth needs plymouth-plugin-script to read the
# script at all. Without the .so or without frames the boot shows the text
# splash, and nothing in the build notices.
GLITCH="$PLYMOUTH/floatblue-glitch"
[[ -r "$GLITCH/floatblue-glitch.plymouth" ]] \
    || fail "the floatblue-glitch theme is missing"
[[ -r "$GLITCH/floatblue-glitch.script" ]] \
    || fail "the floatblue-glitch theme has no script"
[[ -s "$GLITCH/background.png" ]] \
    || fail "the floatblue-glitch theme has no background"
shopt -s nullglob
glitch_frames=("$GLITCH"/frames/glitch-*.png)
shopt -u nullglob
(( ${#glitch_frames[@]} >= 12 )) \
    || fail "the floatblue-glitch theme has ${#glitch_frames[@]} frames, expected 12"
PLYMOUTH_SCRIPT_PLUGIN=""
for candidate in "${PLYMOUTH_PLUGIN_DIR:-/usr/lib64/plymouth}/script.so" \
    /usr/lib64/plymouth/script.so /usr/lib/plymouth/script.so \
    /usr/lib/*-linux-gnu*/plymouth/script.so; do
    [[ -e "$candidate" ]] && PLYMOUTH_SCRIPT_PLUGIN="$candidate" && break
done
[[ -n "$PLYMOUTH_SCRIPT_PLUGIN" ]] \
    || fail "the plymouth script plugin is missing (plymouth-plugin-script)"
grep -q '^Theme=floatblue-glitch' "${PLYMOUTHD_CONF:-/etc/plymouth/plymouthd.conf}" \
    || fail "/etc/plymouth/plymouthd.conf does not select the floatblue-glitch theme"

# These entries are installed for their commands, not for the app grid.
for entry in qt6ct.desktop Helix.desktop; do
    file="/usr/share/applications/$entry"
    if [[ -f "$file" ]] && ! grep -qx 'NoDisplay=true' "$file"; then
        fail "$file is not hidden from the app grid"
    fi
done
# The desktop defaults name Inter and JetBrains Mono; if fontconfig cannot
# resolve them, every app silently falls back to another face.
for family in Inter "JetBrains Mono"; do
    matched="$(fc-match -f '%{family}' "$family" 2>/dev/null || true)"
    [[ "$matched" == "$family"* ]] \
        || warn "fontconfig has no $family (matched '${matched:-nothing}'); apps substitute it"
done

for file in "$APP" "$CENTRE" "$NEWS" "$TOUR" "$CALCULATOR" "$CLOCKS" \
    "$CALENDAR" "$NOTES" "$WEBAPPS" "${I18N_FILE:-/usr/share/floatblue/i18n.py}" \
    /usr/share/floatblue/i18n_extra.py /usr/share/floatblue/i18n_extra_ru_uk.py \
    /usr/share/floatblue/i18n_extra_dialogs.py \
    /usr/share/floatblue/i18n_extra_dialogs_ru_uk.py; do
    [[ -x "$file" ]] || continue
    python3 -m py_compile "$file" || fail "$file does not compile"
done
for file in "$CLI" "$YOGURT" "$EGO" "$EPRO"; do
    [[ -x "$file" ]] || continue
    bash -n "$file" || fail "$file does not parse"
done

# The kit list is what `yogurt kits` reads, and a line that is not three
# columns would quietly disappear from it.
if [[ -r "$KITS" ]]; then
    awk -F'\t' '!/^#/ && NF && NF != 3 { exit 1 }' "$KITS" \
        || fail "$KITS has a line that is not name, recipe and note"
else
    fail "$KITS is missing"
fi
for unit in floatblue-theme-setup.service floatblue-news.service \
    floatblue-session-refresh.service; do
    [[ -r "$UNIT_DIR/$unit" ]] || fail "$UNIT_DIR/$unit is missing"
done

# Release notes and the offline guide are read by the GTK4 apps; a broken file
# there is a blank window on first login.
python3 - "${NEWS_FILE:-/usr/share/floatblue/news.json}" <<'PY' || fail "news.json is not valid"
import json
import sys

with open(sys.argv[1], encoding="UTF-8") as handle:
    data = json.load(handle)
releases = data.get("releases")
if not isinstance(releases, list) or not releases:
    raise SystemExit(f"{sys.argv[1]}: no releases")
for release in releases:
    if not release.get("version") or not isinstance(release.get("items"), list):
        raise SystemExit(f"{sys.argv[1]}: a release is missing version or items")
PY
[[ -r "${GUIDE_FILE:-/usr/share/floatblue/help/guide.md}" ]] \
    || fail "the offline guide is missing"
for file in io.github.floatblue.Material.desktop io.github.floatblue.ControlCentre.desktop \
    io.github.floatblue.News.desktop io.github.floatblue.Tour.desktop \
    io.github.floatblue.Notes.desktop io.github.floatblue.Calculator.desktop \
    io.github.floatblue.Clocks.desktop io.github.floatblue.Calendar.desktop \
    io.github.floatblue.WebApps.desktop; do
    [[ -r "$DESKTOP_DIR/$file" ]] || fail "$DESKTOP_DIR/$file is missing"
done

if (( failures > 0 )); then
    printf 'error: %d desktop problem(s) found, failing the build\n' "$failures" >&2
    exit 1
fi

printf 'GNOME desktop, Flat Remix theme and Floatblue tools verified (%d warning(s)).\n' "$warnings"
