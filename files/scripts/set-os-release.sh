#!/usr/bin/bash
set -euo pipefail

# Rewrite /usr/lib/os-release for Floatblue.
#
# The Fedora release comes from the base image. The channel is inferred from
# VERSION_ID: 44 is stable, 45 is latest, and anything else falls back to stable.
#
# Overridable for testing: IMAGE_NAME, IMAGE_ID, IMAGE_HOSTNAME, RELEASE_TYPE,
# IMAGE_HOME_URL, IMAGE_DOCUMENTATION_URL, IMAGE_SUPPORT_URL,
# IMAGE_BUG_REPORT_URL, OUT_OS_RELEASE and BASE_OS_RELEASE.

BASE_OS_RELEASE="${BASE_OS_RELEASE:-/etc/os-release}"
OUT_OS_RELEASE="${OUT_OS_RELEASE:-/usr/lib/os-release}"
OUT_SYSTEM_RELEASE="${OUT_SYSTEM_RELEASE:-/etc/system-release}"

get_kv() {
    local key="$1"
    grep "^${key}=" "$BASE_OS_RELEASE" | head -1 | cut -d= -f2- | tr -d '"' || true
    return 0
}

BASE_ID_LIKE="$(get_kv ID_LIKE)"
BASE_VERSION_ID="$(get_kv VERSION_ID)"
BASE_VERSION_CODENAME="$(get_kv VERSION_CODENAME)"
BASE_SUPPORT_END="$(get_kv SUPPORT_END)"

IMAGE_NAME="${IMAGE_NAME:-Floatblue}"
IMAGE_ID="${IMAGE_ID:-floatblue}"
IMAGE_HOSTNAME="${IMAGE_HOSTNAME:-floatblue}"

if [[ -z "${RELEASE_TYPE:-}" ]]; then
    case "$BASE_VERSION_ID" in
        44) RELEASE_TYPE=stable ;;
        45) RELEASE_TYPE=latest ;;
        *)  RELEASE_TYPE=stable ;;
    esac
fi

IMAGE_HOME_URL="${IMAGE_HOME_URL:-https://github.com/floatingskies/floatblue}"
IMAGE_DOCUMENTATION_URL="${IMAGE_DOCUMENTATION_URL:-https://github.com/floatingskies/floatblue#readme}"
IMAGE_SUPPORT_URL="${IMAGE_SUPPORT_URL:-https://github.com/floatingskies/floatblue/issues}"
IMAGE_BUG_REPORT_URL="${IMAGE_BUG_REPORT_URL:-https://github.com/floatingskies/floatblue/issues}"

# Floatblue build stamp: <channel>-<fedora>.YYYYMMDD.1
VERSION="${RELEASE_TYPE}-${BASE_VERSION_ID}.$(date -u +%Y%m%d).1"

{
    printf 'NAME="%s"\n' "$IMAGE_NAME"
    printf 'VERSION="%s (%s)"\n' "$VERSION" "$RELEASE_TYPE"
    printf 'RELEASE_TYPE=%s\n' "$RELEASE_TYPE"
    printf 'ID=%s\n' "$IMAGE_ID"
    printf 'ID_LIKE="%s"\n' "${BASE_ID_LIKE:-fedora}"
    printf 'VERSION_ID=%s\n' "$BASE_VERSION_ID"
    if [[ -n "$BASE_VERSION_CODENAME" ]]; then
        printf 'VERSION_CODENAME="%s"\n' "$BASE_VERSION_CODENAME"
    fi
    # The version belongs in PRETTY_NAME: kernel-install copies it verbatim into
    # the title of every /boot/loader/entries file it writes, so this is what
    # GRUB and bootc show. "Floatblue" alone left the boot menu looking like a
    # development build.
    printf 'PRETTY_NAME="%s %s"\n' "$IMAGE_NAME" "$BASE_VERSION_ID"
    printf 'ANSI_COLOR="0;38;2;56;189;248"\n'
    printf 'LOGO=floatblue\n'
    printf 'CPE_NAME="cpe:/o:%s:%s:%s"\n' "$IMAGE_ID" "$IMAGE_ID" "$BASE_VERSION_ID"
    printf 'DEFAULT_HOSTNAME="%s"\n' "$IMAGE_HOSTNAME"
    printf 'HOME_URL="%s"\n' "$IMAGE_HOME_URL"
    printf 'DOCUMENTATION_URL="%s"\n' "$IMAGE_DOCUMENTATION_URL"
    printf 'SUPPORT_URL="%s"\n' "$IMAGE_SUPPORT_URL"
    printf 'BUG_REPORT_URL="%s"\n' "$IMAGE_BUG_REPORT_URL"
    if [[ -n "$BASE_SUPPORT_END" ]]; then
        printf 'SUPPORT_END=%s\n' "$BASE_SUPPORT_END"
    fi
    printf 'VARIANT="%s"\n' "$IMAGE_NAME"
    printf 'VARIANT_ID="%s"\n' "$IMAGE_ID"
} > "$OUT_OS_RELEASE"

printf 'Floatblue release %s (%s)\n' "$BASE_VERSION_ID" "$RELEASE_TYPE" > "$OUT_SYSTEM_RELEASE"

echo "Wrote $OUT_OS_RELEASE: $IMAGE_NAME ($IMAGE_ID), channel $RELEASE_TYPE, Fedora $BASE_VERSION_ID"
