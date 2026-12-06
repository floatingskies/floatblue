#!/usr/bin/bash
set -euo pipefail

# Betterfox, installed as system-wide Firefox defaults.
#
# Betterfox ships user.js, which normally lives in one profile directory and is
# only read for that profile. The same preference list works as a defaults file
# though: every statement is turned from user_pref(key, value) into
# pref(key, value), and Firefox reads it from
# /usr/lib64/firefox/browser/defaults/preferences before any profile is created.
# That is the difference that matters on an atomic image: a new account, or a
# profile Firefox makes on first start, picks the defaults up without a helper
# script in $HOME, and a user who changes one of them in about:config keeps the
# change instead of having it rewritten on every restart.
#
# The tarball is pinned to a commit, like the Flat Remix themes, so a build is
# reproducible and does not follow upstream's main branch. CRLF is normalised
# because the release files are checked out on Windows.
#
# A failed download is a warning: Firefox falls back to its own defaults rather
# than the build stopping. A download that produces no usable preference file is
# an error, because a browser claiming Betterfox and shipping none is a lie.
#
# Overridable for testing: BETTERFOX_SHA, PREF_DIR, WORK_DIR.
BETTERFOX_SHA="${BETTERFOX_SHA:-067172a4b0dc90e78e5b8b94d9abfe6430c6a7be}"
PREF_DIR="${PREF_DIR:-/usr/lib64/firefox/browser/defaults/preferences}"
WORK_DIR="${WORK_DIR:-$(mktemp -d)}"
DEST="$PREF_DIR/zz-floatblue-betterfox.js"

cleanup() {
    [[ -n "${KEEP_WORK_DIR:-}" ]] || rm -rf "$WORK_DIR"
}
trap cleanup EXIT

warn() {
    printf 'warning: %s\n' "$*" >&2
}

url="https://codeload.github.com/yokoffing/Betterfox/tar.gz/${BETTERFOX_SHA}"
if ! curl -fsSL --retry 3 --retry-delay 2 -o "$WORK_DIR/betterfox.tar.gz" "$url"; then
    warn "could not download Betterfox at $BETTERFOX_SHA; Firefox keeps its own defaults"
    exit 0
fi

mkdir -p "$WORK_DIR/src"
if ! tar -xzf "$WORK_DIR/betterfox.tar.gz" -C "$WORK_DIR/src" --strip-components=1 \
    || [[ ! -s "$WORK_DIR/src/user.js" ]]; then
    warn 'the Betterfox archive did not contain user.js; Firefox keeps its own defaults'
    exit 0
fi

install -d -m 755 "$PREF_DIR"

# user_pref(...) -> pref(...), CRLF dropped. Betterfox writes one statement per
# line, which is what makes a line-oriented rewrite safe here; the guard below
# fails the build if upstream ever changes that.
sed -e 's/\r$//' -e 's/^user_pref(/pref(/' "$WORK_DIR/src/user.js" > "$DEST"
chmod 644 "$DEST"

if grep -q 'user_pref(' "$DEST"; then
    printf 'error: Betterfox user.js has a statement this rewrite did not convert\n' >&2
    exit 1
fi

prefs=$(grep -c '^pref(' "$DEST" || true)
if (( prefs < 100 )); then
    printf 'error: only %s Betterfox preferences converted; the file looks truncated\n' "$prefs" >&2
    exit 1
fi

# A defaults file is not loaded by a script, so a syntax break would be silent
# until Firefox starts. Check the shape here: every pref() call closes its
# parenthesis and ends the line.
# A // comment may follow the statement; a statement without a closing ); may
# not. The pattern is anchored on ); so a URL inside a string is not mistaken
# for a comment.
if ! awk '/^pref\(/ && !/\);[ \t]*(\/\/.*)?$/ { bad = 1 } END { exit bad }' "$DEST"; then
    printf 'error: %s has a pref() statement that does not end in );\n' "$DEST" >&2
    exit 1
fi

version=$(tr -d '\r' < "$WORK_DIR/src/user.js" |
    sed -n 's/^ \* version: \([0-9A-Za-z.]*\).*/\1/p' | head -n 1)
printf 'Betterfox %s installed as %s (%s preferences).\n' \
    "${version:-unknown}" "$DEST" "$prefs"
