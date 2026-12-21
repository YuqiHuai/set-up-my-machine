#!/usr/bin/env bash
# Claude Code, with Anthropic's native installer (into ~/.local/bin; it updates itself).
set -euo pipefail
export PATH="$HOME/.local/bin:$PATH"

if command -v claude >/dev/null; then
    echo "Claude Code already installed ($(claude --version 2>/dev/null))"
    exit 0
fi

echo "Installing Claude Code..."
curl -fsSL https://claude.ai/install.sh | bash
claude --version
