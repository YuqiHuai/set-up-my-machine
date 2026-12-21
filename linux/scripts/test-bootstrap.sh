#!/usr/bin/env bash
# Run linux/install.sh in a clean Ubuntu container, using this working copy
# (uncommitted changes included). Extra arguments go to install.sh:
#
#   linux/scripts/test-bootstrap.sh --agent    # light agent-machine setup
#   linux/scripts/test-bootstrap.sh            # full setup
#
# The container stays up afterwards for inspection: ssh -p 2222 tester@localhost
# Remove it with: linux/scripts/test-container.sh --stop
# Needs Docker (on macOS: `colima start --cpu 4 --memory 8`).
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/../.." && pwd)"
PORT="${PORT:-2222}"
SSH=(ssh -p "$PORT" -o BatchMode=yes tester@localhost)

"$HERE/test-container.sh"

echo "Copying $REPO into the container..."
(cd "$REPO" && git ls-files -co --exclude-standard -z | tar --null -T - -cf -) |
  "${SSH[@]}" 'mkdir -p ~/set-up-my-machine && tar -xf - -C ~/set-up-my-machine'

echo "Running linux/install.sh $*"
# NONINTERACTIVE: installers such as Homebrew's must not wait for input.
"${SSH[@]}" "cd ~/set-up-my-machine && NONINTERACTIVE=1 bash linux/install.sh $*"

echo
echo "Bootstrap finished. Inspect with: ssh -p $PORT tester@localhost"
