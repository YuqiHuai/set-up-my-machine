#!/usr/bin/env bash
# herdr, the agent multiplexer, from its GitHub release (into ~/.local/bin, the same
# place `herdr machine add` puts it). Update later with: herdr update
set -euo pipefail
export PATH="$HOME/.local/bin:$PATH"

if command -v herdr >/dev/null; then
    echo "herdr already installed ($(herdr --version 2>/dev/null))"
    exit 0
fi

case "$(uname -m)" in
    x86_64) arch="x86_64" ;;
    aarch64 | arm64) arch="aarch64" ;;
    *) echo "Unsupported architecture for herdr: $(uname -m)" >&2; exit 1 ;;
esac

echo "Installing herdr (linux-$arch)..."
mkdir -p "$HOME/.local/bin"
curl -fsSL "https://github.com/herdrdev/herdr/releases/latest/download/herdr-linux-${arch}" -o "$HOME/.local/bin/herdr.tmp"
chmod 755 "$HOME/.local/bin/herdr.tmp"
mv "$HOME/.local/bin/herdr.tmp" "$HOME/.local/bin/herdr"
herdr --version
