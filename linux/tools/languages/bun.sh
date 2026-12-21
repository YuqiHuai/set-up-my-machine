#!/usr/bin/env bash
# bun, from its GitHub release (into ~/.bun/bin, which ~/.zshrc puts on PATH).
# Not bun's own installer: it would append to the shared ~/.zshrc. Upgrade with: bun upgrade
set -euo pipefail
export PATH="$HOME/.bun/bin:$PATH"

if command -v bun >/dev/null; then
    echo "bun already installed ($(bun --version))"
    exit 0
fi

case "$(uname -m)" in
    x86_64) arch="x64" ;;
    aarch64 | arm64) arch="aarch64" ;;
    *) echo "Unsupported architecture for bun: $(uname -m)" >&2; exit 1 ;;
esac

echo "Installing bun (linux-$arch)..."
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
curl -fsSL "https://github.com/oven-sh/bun/releases/latest/download/bun-linux-${arch}.zip" -o "$tmp/bun.zip"
unzip -q "$tmp/bun.zip" -d "$tmp"
mkdir -p "$HOME/.bun/bin"
install -m 755 "$tmp/bun-linux-${arch}/bun" "$HOME/.bun/bin/bun"
bun --version
