#!/usr/bin/env bash
set -euo pipefail

# Channel to install from. WezTerm's last stable release predates Ubuntu 24.04,
# so newer hosts generally want WEZTERM_CHANNEL=nightly.
CHANNEL="${WEZTERM_CHANNEL:-latest}"

if [ -f /.dockerenv ]; then
    echo "Running inside Docker container, skipping WezTerm install"
    exit 0
fi

if command -v wezterm >/dev/null; then
    echo "WezTerm already installed"
    exit 0
fi

# The Flathub build is granted xdg-config/wezterm, so it reads the same
# ~/.config/wezterm that the dotfiles package installs. Leave it alone rather
# than installing a second copy from a .deb.
if command -v flatpak >/dev/null \
    && flatpak info org.wezfurlong.wezterm >/dev/null 2>&1; then
    echo "WezTerm already installed as a Flatpak (org.wezfurlong.wezterm)"
    exit 0
fi

ARCH="$(dpkg --print-architecture)"
case "$ARCH" in
    amd64)
        ARCH_SUFFIX=""
        ;;
    arm64)
        ARCH_SUFFIX=".arm64"
        ;;
    *)
        echo "Unsupported architecture for WezTerm: $ARCH" >&2
        exit 1
        ;;
esac

# shellcheck disable=SC1091
. /etc/os-release

case "${ID:-}${ID_LIKE:+ $ID_LIKE}" in
    *ubuntu*)
        PLATFORM="Ubuntu"
        ;;
    *debian*)
        PLATFORM="Debian"
        ;;
    *)
        echo "Unsupported distribution for WezTerm: ${ID:-unknown}" >&2
        exit 1
        ;;
esac

HOST_VERSION="${VERSION_ID:-}"

if [ "$CHANNEL" = "nightly" ]; then
    RELEASE_URL="https://api.github.com/repos/wez/wezterm/releases/tags/nightly"
else
    RELEASE_URL="https://api.github.com/repos/wez/wezterm/releases/latest"
fi

echo "Looking up WezTerm ($CHANNEL) packages for ${PLATFORM} ${HOST_VERSION} ${ARCH}..."

# Assets are named wezterm-<version>.<Platform><Release>[.arm64].deb
ASSET_PATTERN="\.${PLATFORM}[0-9][0-9.]*${ARCH_SUFFIX}\.deb\$"

CANDIDATES="$(curl -fsSL "$RELEASE_URL" \
    | grep -o 'https://[^"]*\.deb' \
    | grep -E "$ASSET_PATTERN" || true)"

if [ -z "$CANDIDATES" ]; then
    echo "No WezTerm .deb published for ${PLATFORM} on ${ARCH}" >&2
    if [ "$CHANNEL" != "nightly" ]; then
        echo "Try WEZTERM_CHANNEL=nightly bash tools/desktop/wezterm.sh" >&2
    fi
    exit 1
fi

# Prefer a package built for this release, then the newest build that is not
# newer than this host, and finally the oldest build available.
pick_asset() {
    local exact older

    exact="$(printf '%s\n' "$CANDIDATES" \
        | grep -F ".${PLATFORM}${HOST_VERSION}${ARCH_SUFFIX}.deb" || true)"
    if [ -n "$exact" ]; then
        printf '%s\n' "$exact" | head -1
        return
    fi

    older="$(printf '%s\n' "$CANDIDATES" \
        | sed -E "s/.*\.${PLATFORM}([0-9][0-9.]*)${ARCH_SUFFIX}\.deb/\1 &/" \
        | sort -V \
        | awk -v host="$HOST_VERSION" '$1 <= host { line = $2 } END { print line }')"
    if [ -n "$older" ]; then
        printf '%s\n' "$older"
        return
    fi

    printf '%s\n' "$CANDIDATES" \
        | sed -E "s/.*\.${PLATFORM}([0-9][0-9.]*)${ARCH_SUFFIX}\.deb/\1 &/" \
        | sort -V \
        | head -1 \
        | cut -d' ' -f2
}

DEB_URL="$(pick_asset)"

if [ -z "$DEB_URL" ]; then
    echo "Could not choose a WezTerm package for ${PLATFORM} ${HOST_VERSION}" >&2
    exit 1
fi

echo "Installing $(basename "$DEB_URL")..."

DEB="$(mktemp --suffix=.deb)"
trap 'rm -f "$DEB"' EXIT

curl -fL "$DEB_URL" -o "$DEB"
sudo apt-get install -y "$DEB"

if ! command -v wezterm >/dev/null; then
    echo "WezTerm install did not create a usable wezterm executable" >&2
    exit 1
fi

echo "WezTerm installed"
