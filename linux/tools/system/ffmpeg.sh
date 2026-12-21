#!/usr/bin/env bash
# ffmpeg (audio/video conversion) from apt.
set -euo pipefail

if command -v ffmpeg >/dev/null; then
    echo "ffmpeg already installed"
    exit 0
fi

echo "Installing ffmpeg..."
sudo apt-get update -y
sudo apt-get install -y ffmpeg
