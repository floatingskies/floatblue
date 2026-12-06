#!/usr/bin/bash
set -euo pipefail

# Wrap the Floatblue pictures into wallpaper packages for the Plasma picker.
#
# Plasma's image wallpaper only lists wallpaper *packages*: a directory under a
# wallpapers/ data directory holding metadata.json and contents/images/<W>x<H>
# with at least one picture. The pictures in /usr/share/backgrounds/floatblue
# are one arbitrary-size file each, so the picker showed none of them. This
# builds a package per picture, cropped to 16:9 at the two sizes Plasma asks
# for, and a thumbnail.
#
# Overridable for testing: SOURCE_DIR, WALLPAPER_DIR, SIZES, QUALITY.

SOURCE_DIR="${SOURCE_DIR:-/usr/share/backgrounds/floatblue}"
WALLPAPER_DIR="${WALLPAPER_DIR:-/usr/share/wallpapers}"
SIZES="${SIZES:-1920x1080 3840x2160}"
QUALITY="${QUALITY:-86}"

say() {
    printf '%s\n' "$*"
}

if command -v magick >/dev/null 2>&1; then
    convert_cmd=(magick)
elif command -v convert >/dev/null 2>&1; then
    convert_cmd=(convert)
else
    printf 'error: ImageMagick is missing; the Plasma wallpapers were not built\n' >&2
    exit 1
fi

# glitch-signal -> Glitch signal. The package id keeps the slug, so the picker
# sorts and searches on something stable.
humanise() {
    local word out=""

    for word in ${1//-/ }; do
        out+="${out:+ }$(printf '%s' "${word:0:1}" | tr '[:lower:]' '[:upper:]')${word:1}"
    done
    printf '%s\n' "$out"
}

install -d -m 755 "$WALLPAPER_DIR"

count=0
for source in "$SOURCE_DIR"/*.jpg "$SOURCE_DIR"/*.png; do
    [[ -f "$source" ]] || continue

    slug="$(basename "${source%.*}")"
    id="Floatblue-$slug"
    target="$WALLPAPER_DIR/$id"

    install -d -m 755 "$target/contents/images"
    for size in $SIZES; do
        "${convert_cmd[@]}" "$source" -auto-orient \
            -resize "${size}^" -gravity center -extent "$size" \
            -strip -quality "$QUALITY" "$target/contents/images/$size.jpg"
    done
    # The first size is the thumbnail source; the picker draws the package from
    # it before the desktop asks for a resolution.
    "${convert_cmd[@]}" "$target/contents/images/${SIZES%% *}.jpg" \
        -resize 640x360 -quality 82 "$target/contents/screenshot.png"

    # The shape Plasma's own wallpapers ship: metadata.json with a KPlugin
    # block and no KPackageStructure key, contents/images for the pictures.
    cat >"$target/metadata.json" <<EOF
{
    "KPlugin": {
        "Authors": [
            {
                "Name": "floatingskies"
            }
        ],
        "Id": "$id",
        "License": "GPL-3.0-or-later",
        "Name": "$(humanise "$slug")"
    }
}
EOF
    count=$((count + 1))
done

if (( count == 0 )); then
    printf 'error: no pictures in %s; the Plasma picker stays empty\n' "$SOURCE_DIR" >&2
    exit 1
fi

say "$count Floatblue wallpapers packaged for the Plasma picker in $WALLPAPER_DIR"
