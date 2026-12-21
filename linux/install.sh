#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
INSTALL_DESKTOP=0
AGENT_ONLY=0
ADOPT_DOTFILES=0
INSTALL_MODE="symlink"

usage() {
  cat <<USAGE
Usage: linux/install.sh [--agent | --desktop] [--one-shot] [--adopt-dotfiles]

Options:
  --agent           Light setup for a remote agent machine: core packages, zsh and shell
                    tools, Claude Code, Codex, herdr, and dotfiles. Skips tools/system,
                    tools/languages, tools/editors, fonts and desktop apps.
  --desktop         Also run optional local workstation app installers from tools/desktop.
  --one-shot        Copy dotfiles and bin scripts so this repo can be removed later.
  --adopt-dotfiles  Adopt existing dotfiles into this repo before restowing.
  -h, --help        Show this help message.
USAGE
}

for arg in "$@"; do
  case "$arg" in
    --agent)
      AGENT_ONLY=1
      ;;
    --desktop)
      INSTALL_DESKTOP=1
      ;;
    --one-shot)
      INSTALL_MODE="copy"
      ;;
    --adopt-dotfiles)
      ADOPT_DOTFILES=1
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      usage >&2
      exit 1
      ;;
  esac
done

if [ "$AGENT_ONLY" -eq 1 ] && [ "$INSTALL_DESKTOP" -eq 1 ]; then
  echo "--agent cannot be combined with --desktop" >&2
  exit 1
fi

if [ "$INSTALL_MODE" = "copy" ] && [ "$ADOPT_DOTFILES" -eq 1 ]; then
  echo "--adopt-dotfiles cannot be combined with --one-shot" >&2
  exit 1
fi

run_scripts() {
  local label="$1"
  local dir="$2"
  local skip="${3:-}"

  echo
  echo "Installing $label..."

  if [ ! -d "$dir" ]; then
    return
  fi

  shopt -s nullglob
  local scripts=("$dir"/*.sh)
  shopt -u nullglob

  for script in "${scripts[@]}"; do
    if [ -n "$skip" ] && [ "$(basename "$script")" = "$skip" ]; then
      continue
    fi

    echo "Running $(basename "$script")"
    bash "$script"
  done
}

echo "================================"
echo "Linux Setup Bootstrap Starting"
echo "================================"

# ------------------------------------------------
# Base packages
# ------------------------------------------------
echo
echo "Installing base packages..."
bash "$ROOT/tools/core/packages.sh"

# ------------------------------------------------
# System tools (full setup only)
# ------------------------------------------------
if [ "$AGENT_ONLY" -eq 0 ]; then
  run_scripts "system tools" "$ROOT/tools/system"
fi

# ------------------------------------------------
# Shell tools
# ------------------------------------------------
echo
echo "Installing shell tools..."

# Ensure zsh installs first
if [ -f "$ROOT/tools/shell/zsh.sh" ]; then
  echo "Running zsh.sh"
  bash "$ROOT/tools/shell/zsh.sh"
fi

run_scripts "remaining shell tools" "$ROOT/tools/shell" "zsh.sh"

if [ "$AGENT_ONLY" -eq 0 ]; then
  # ------------------------------------------------
  # Languages
  # ------------------------------------------------
  echo
  echo "Installing language tools..."

  # Ensure Python dependencies are available before Python-based installers.
  if [ -f "$ROOT/tools/languages/python.sh" ]; then
    echo "Running python.sh"
    bash "$ROOT/tools/languages/python.sh"
  fi

  run_scripts "remaining language tools" "$ROOT/tools/languages" "python.sh"

  # ------------------------------------------------
  # Editors
  # ------------------------------------------------
  run_scripts "editors" "$ROOT/tools/editors"

  # ------------------------------------------------
  # Fonts
  # ------------------------------------------------
  echo
  echo "Installing fonts..."
  if [ -d "$ROOT/tools/fonts" ]; then
    for font in "$ROOT/tools/fonts/"*.sh; do
      echo "Installing font $(basename "$font")"
      bash "$ROOT/tools/install_font.sh" "$font"
    done
  fi
fi

# ------------------------------------------------
# AI agents: Claude Code, Codex, herdr
# ------------------------------------------------
run_scripts "AI agent tools" "$ROOT/tools/agents"

# ------------------------------------------------
# Desktop apps
# ------------------------------------------------
if [ "$INSTALL_DESKTOP" -eq 1 ]; then
  run_scripts "desktop apps" "$ROOT/tools/desktop"
elif [ "$AGENT_ONLY" -eq 0 ]; then
  echo
  echo "Skipping desktop apps. Run linux/install.sh --desktop to include tools/desktop."
fi

# ------------------------------------------------
# Dotfiles
# ------------------------------------------------
echo
echo "Linking dotfiles, scripts and skills..."
# Shared with the Mac setup: links shared/ and linux/ dotfiles into ~, scripts into
# ~/.local/bin, and the AI skills into each agent's skills folder.
if [ "$INSTALL_MODE" = "copy" ]; then
  bash "$ROOT/../shared/link.sh" linux --copy
elif [ "${ADOPT_DOTFILES:-0}" -eq 1 ]; then
  bash "$ROOT/../shared/link.sh" linux --adopt
else
  bash "$ROOT/../shared/link.sh" linux
fi

# ------------------------------------------------
# Finished
# ------------------------------------------------
echo
echo "================================"
echo "Bootstrap complete!"
echo "================================"
