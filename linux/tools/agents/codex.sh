#!/usr/bin/env bash
# OpenAI Codex CLI, from its GitHub release (into ~/.local/bin). No Node.js needed.
# Re-run with FORCE=1 to update.
set -euo pipefail
export PATH="$HOME/.local/bin:$PATH"

if command -v codex >/dev/null && [ "${FORCE:-0}" != 1 ]; then
    echo "Codex already installed ($(codex --version 2>/dev/null))"
    exit 0
fi

case "$(uname -m)" in
    x86_64) target="x86_64-unknown-linux-musl" ;;
    aarch64 | arm64) target="aarch64-unknown-linux-musl" ;;
    *) echo "Unsupported architecture for Codex: $(uname -m)" >&2; exit 1 ;;
esac

echo "Installing Codex ($target)..."
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
curl -fsSL "https://github.com/openai/codex/releases/latest/download/codex-${target}.tar.gz" | tar -xz -C "$tmp"
mkdir -p "$HOME/.local/bin"
install -m 755 "$tmp/codex-${target}" "$HOME/.local/bin/codex"
codex --version
