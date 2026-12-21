#!/usr/bin/env bash
# Start a throwaway Ubuntu container that behaves like a small remote Linux box:
# an SSH server on localhost:2222 and a sudo user "tester" that accepts your SSH key.
# Use it to test linux/install.sh and `herdr machine add` without a real server.
#
#   linux/scripts/test-container.sh          # start (or restart) the container
#   linux/scripts/test-container.sh --stop   # remove it
#
# Then:  ssh -p 2222 tester@localhost
# Needs Docker (on macOS: `colima start --cpu 4 --memory 8`).
set -euo pipefail

NAME="set-up-my-machine-test"
IMAGE="set-up-my-machine-test:ubuntu-24.04"
PORT="${PORT:-2222}"
PUBKEY_FILE="${PUBKEY_FILE:-$HOME/.ssh/id_ed25519.pub}"

docker rm -f "$NAME" >/dev/null 2>&1 || true
if [ "${1:-}" = "--stop" ]; then
  echo "Removed $NAME."
  exit 0
fi

if [ ! -f "$PUBKEY_FILE" ]; then
  echo "No SSH public key at $PUBKEY_FILE (set PUBKEY_FILE)." >&2
  exit 1
fi

docker build -q -t "$IMAGE" - <<'DOCKERFILE' >/dev/null
FROM ubuntu:24.04
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update \
 && apt-get install -y --no-install-recommends openssh-server sudo git curl ca-certificates locales \
 && locale-gen en_US.UTF-8 \
 && rm -rf /var/lib/apt/lists/* \
 && mkdir -p /run/sshd \
 && useradd -m -s /bin/bash tester \
 && echo 'tester ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/tester \
 && sed -i 's/^#\?PasswordAuthentication.*/PasswordAuthentication no/' /etc/ssh/sshd_config
ENV LANG=en_US.UTF-8
# AUTHORIZED_KEY is written to tester's authorized_keys at start.
CMD install -d -m 700 -o tester -g tester /home/tester/.ssh \
 && printf '%s\n' "$AUTHORIZED_KEY" > /home/tester/.ssh/authorized_keys \
 && chown tester:tester /home/tester/.ssh/authorized_keys \
 && chmod 600 /home/tester/.ssh/authorized_keys \
 && exec /usr/sbin/sshd -D -e
DOCKERFILE

docker run -d --name "$NAME" --hostname "$NAME" -p "127.0.0.1:$PORT:22" \
  -e AUTHORIZED_KEY="$(cat "$PUBKEY_FILE")" "$IMAGE" >/dev/null

# The container gets a new host key each time; forget the old one for this port.
ssh-keygen -R "[localhost]:$PORT" >/dev/null 2>&1 || true

for _ in $(seq 1 20); do
  if ssh -p "$PORT" -o BatchMode=yes -o StrictHostKeyChecking=accept-new -o ConnectTimeout=2 \
    tester@localhost true 2>/dev/null; then
    echo "Ready: ssh -p $PORT tester@localhost  ($(docker exec "$NAME" uname -m))"
    exit 0
  fi
  sleep 1
done
echo "Container started but SSH is not answering yet; check: docker logs $NAME" >&2
exit 1
