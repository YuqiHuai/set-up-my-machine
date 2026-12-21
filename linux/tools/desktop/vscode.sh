#!/usr/bin/env bash
set -euo pipefail

if [ -f /.dockerenv ]; then
    echo "Running inside Docker container, skipping VS Code install"
    exit 0
fi

echo "Setting up Visual Studio Code repository..."

sudo apt-get update
sudo apt-get install -y apt-transport-https wget gpg

KEYRING="/usr/share/keyrings/microsoft.gpg"
SOURCE_FILE="/etc/apt/sources.list.d/vscode.sources"

# Install Microsoft signing key if missing
if [ ! -f "$KEYRING" ]; then
    TMP_KEY="$(mktemp)"
    trap 'rm -f "$TMP_KEY"' EXIT

    wget -qO- https://packages.microsoft.com/keys/microsoft.asc \
        | gpg --dearmor > "$TMP_KEY"

    sudo install -D -o root -g root -m 644 \
        "$TMP_KEY" "$KEYRING"
fi

# Install repo definition if missing
if [ ! -f "$SOURCE_FILE" ]; then
    sudo tee "$SOURCE_FILE" >/dev/null <<'SOURCES'
Types: deb
URIs: https://packages.microsoft.com/repos/code
Suites: stable
Components: main
Architectures: amd64,arm64,armhf
Signed-By: /usr/share/keyrings/microsoft.gpg
SOURCES
fi

echo "Installing/updating Visual Studio Code..."

sudo apt-get update
sudo apt-get install -y code

echo "Visual Studio Code is now up to date"