#!/usr/bin/bash
set -euo pipefail

# Set Flat Remix as the desktop default.
#
# Updates the GTK and icon names in the dconf defaults, both settings.ini files
# and /etc/floatblue/theme. Both a GTK theme and an icon theme are picked from
# what actually installed: Flat Remix GTK with its own icon set when the build
# unpacked them, adw-gtk3 with Papirus otherwise. Paths are overridable for
# testing.
THEME_FILE="${THEME_FILE:-/etc/floatblue/theme}"
DCONF_FILE="${DCONF_FILE:-/etc/dconf/db/local.d/00-floatblue-gnome}"
GTK3_FILE="${GTK3_FILE:-/etc/gtk-3.0/settings.ini}"
GTK4_FILE="${GTK4_FILE:-/etc/gtk-4.0/settings.ini}"
THEMES_DIR="${THEMES_DIR:-/usr/share/themes}"
ICONS_DIR="${ICONS_DIR:-/usr/share/icons}"
SKIP_DCONF_UPDATE="${SKIP_DCONF_UPDATE:-no}"

warn() {
    printf 'warning: %s\n' "$*" >&2
}

choose() {
    local base="$1" name
    shift

    for name in "$@"; do
        if [[ -d "$base/$name" ]]; then
            printf '%s\n' "$name"
            return 0
        fi
    done
    return 1
}

gtk_theme="$(choose "$THEMES_DIR" Flat-Remix-GTK-Blue-Dark Flat-Remix-GTK-Blue-Light adw-gtk3-dark)" \
    || gtk_theme="adw-gtk3-dark"

# Flat Remix ships one icon theme per accent and mode. Blue matches the GTK
# default; Papirus is the package fallback for a build where the archive was
# not unpacked, and Adwaita covers the rest.
icon_theme="$(choose "$ICONS_DIR" Flat-Remix-Blue-Dark Flat-Remix-Blue-Light)" \
    || icon_theme="$(choose "$ICONS_DIR" Papirus-Dark Papirus)" || icon_theme="Papirus-Dark"

if [[ "$gtk_theme" != Flat-Remix-GTK-* ]]; then
    warn "the Flat Remix theme is not installed; keeping $gtk_theme"
fi
if [[ "$icon_theme" != Flat-Remix-* ]]; then
    warn "the Flat Remix icons are not installed; keeping $icon_theme"
fi

# dconf defaults
#
# The file is shipped in files/system and holds the whole desktop's defaults —
# the dock, idle timeouts, night light, notifications. Only the two theme names
# are picked here, from what installed, and they are changed in place: the
# earlier version generated the file whole, which silently dropped every other
# setting in it.
set_dconf_key() {
    local group="$1" key="$2" value="$3"

    python3 - "$DCONF_FILE" "$group" "$key" "$value" <<'PY'
import re
import sys
from pathlib import Path

path, group, key, value = sys.argv[1:5]
lines = Path(path).read_text().splitlines()
entry = re.compile(r"^\[" + re.escape(group) + r"\]\s*$")

out, current, in_group, written = [], None, False, False
for line in lines:
    header = re.match(r"^\[(.+)\]\s*$", line)
    if header:
        current = header.group(1)
        in_group = current == group
        out.append(line)
        continue
    if in_group and line.split("=", 1)[0].strip() == key:
        out.append("%s=%s" % (key, value))
        written = True
        continue
    out.append(line)

if not written:
    for index, line in enumerate(out):
        if entry.match(line):
            out.insert(index + 1, "%s=%s" % (key, value))
            break
    else:
        if out and out[-1].strip():
            out.append("")
        out.extend(["[%s]" % group, "%s=%s" % (key, value)])

Path(path).write_text("\n".join(out) + "\n")
PY
}

if [[ -f "$DCONF_FILE" ]]; then
    set_dconf_key org/gnome/desktop/interface gtk-theme "'$gtk_theme'"
    set_dconf_key org/gnome/desktop/interface icon-theme "'$icon_theme'"
else
    warn "$DCONF_FILE is missing; the dconf defaults were left alone"
fi

# settings.ini

set_ini_key() {
    local file="$1" key="$2" value="$3"

    [[ -f "$file" ]] || return 0
    if grep -q "^${key}=" "$file"; then
        sed -i "s|^${key}=.*|${key}=${value}|" "$file"
    else
        printf '%s=%s\n' "$key" "$value" >>"$file"
    fi
}

for file in "$GTK3_FILE" "$GTK4_FILE"; do
    set_ini_key "$file" gtk-theme-name "$gtk_theme"
    set_ini_key "$file" gtk-icon-theme-name "$icon_theme"
    set_ini_key "$file" gtk-application-prefer-dark-theme 1
done

# Record what the desktop uses, for the yogurt command and the GTK4 app.
mkdir -p "$(dirname "$THEME_FILE")"
{
    printf '# Written by set-default-theme.sh; what the desktop uses.\n'
    printf 'gtk_theme=%s\n' "$gtk_theme"
    printf 'icon_theme=%s\n' "$icon_theme"
} >"$THEME_FILE"

if [[ "$SKIP_DCONF_UPDATE" != yes ]] && command -v dconf >/dev/null 2>&1; then
    dconf update >/dev/null 2>&1 || warn "dconf update failed; the defaults may not apply"
fi

printf 'Desktop theme: %s (GTK), %s (icons).\n' "$gtk_theme" "$icon_theme"
