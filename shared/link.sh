#!/usr/bin/env bash
# Link this repo into the home folder. Used by mac/setup.sh and linux/install.sh.
#
#   shared/link.sh <mac|linux> [--copy] [--adopt]
#
# - Dotfiles: every package in shared/dotfiles and <os>/dotfiles is stowed into ~.
#   Real files in the way are moved to ~/.dotfiles-backup/<timestamp>/ first.
# - Scripts: everything in shared/bin and <os>/bin is linked into ~/.local/bin.
# - Skills: each folder in skills/ is linked into the AI agents' skill folders.
#
# --copy   Copy dotfiles and scripts instead of linking, so the repo can be removed.
# --adopt  Move existing dotfiles into the repo (stow --adopt) instead of backing them up.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OS="${1:-}"
shift || true
MODE="link"
ADOPT=0

for arg in "$@"; do
  case "$arg" in
    --copy) MODE="copy" ;;
    --adopt) ADOPT=1 ;;
    *) echo "Unknown option: $arg" >&2; exit 1 ;;
  esac
done

case "$OS" in
  mac | linux) ;;
  *) echo "Usage: shared/link.sh <mac|linux> [--copy] [--adopt]" >&2; exit 1 ;;
esac

if [ "$MODE" = "copy" ] && [ "$ADOPT" -eq 1 ]; then
  echo "--adopt cannot be combined with --copy" >&2
  exit 1
fi

BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d%H%M%S)"

# Move real files that would block a link out of the way.
backup_conflicts() {
  local pkg_dir="$1" src rel target
  while IFS= read -r -d '' src; do
    rel="${src#"$pkg_dir"/}"
    target="$HOME/$rel"
    if [ -e "$target" ] && [ ! -L "$target" ]; then
      mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
      mv "$target" "$BACKUP_DIR/$rel"
      echo "  Backed up $target to $BACKUP_DIR/$rel"
    fi
  done < <(find "$pkg_dir" -type f -print0)
}

copy_package() {
  local pkg_dir="$1" src rel target
  while IFS= read -r -d '' src; do
    rel="${src#"$pkg_dir"/}"
    target="$HOME/$rel"
    mkdir -p "$(dirname "$target")"
    [ -L "$target" ] && rm "$target"
    cp "$src" "$target"
  done < <(find "$pkg_dir" -type f -print0)
}

echo "Linking dotfiles..."
for stow_dir in "$REPO/shared/dotfiles" "$REPO/$OS/dotfiles"; do
  [ -d "$stow_dir" ] || continue
  for pkg_dir in "$stow_dir"/*/; do
    pkg_dir="${pkg_dir%/}"
    pkg="$(basename "$pkg_dir")"
    if [ "$MODE" = "copy" ]; then
      backup_conflicts "$pkg_dir"
      copy_package "$pkg_dir"
    elif [ "$ADOPT" -eq 1 ]; then
      stow --adopt --restow --no-folding --dir="$stow_dir" --target="$HOME" "$pkg"
    else
      backup_conflicts "$pkg_dir"
      # --no-folding links individual files, never whole folders like ~/.config.
      stow --restow --no-folding --dir="$stow_dir" --target="$HOME" "$pkg"
    fi
    echo "  $pkg"
  done
done

echo "Linking scripts into ~/.local/bin..."
mkdir -p "$HOME/.local/bin"
for script in "$REPO"/shared/bin/* "$REPO/$OS"/bin/*; do
  [ -f "$script" ] || continue
  name="$(basename "$script")"
  if [ "$MODE" = "copy" ]; then
    install -m 755 "$script" "$HOME/.local/bin/$name"
  else
    chmod +x "$script"
    ln -sfn "$script" "$HOME/.local/bin/$name"
  fi
  echo "  $name"
done

# Skills only make sense with the repo kept around, so they are always linked.
echo "Linking skills..."
skill_dirs=("$HOME/.claude/skills" "$HOME/.agents/skills") # Claude Code; Codex and Antigravity
[ -d "$HOME/.gemini" ] && skill_dirs+=("$HOME/.gemini/config/skills") # Antigravity IDE
for dest in "${skill_dirs[@]}"; do
  mkdir -p "$dest"
  for skill in "$REPO"/skills/*/; do
    skill="${skill%/}"
    ln -sfn "$skill" "$dest/$(basename "$skill")"
  done
  echo "  $dest"
done
