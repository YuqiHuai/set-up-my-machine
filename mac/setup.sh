#!/usr/bin/env bash
# Set up a new Mac: Homebrew and everything in the Brewfile, dotfiles, shell and editor.
# Run from anywhere: ./mac/setup.sh
# Safe to run again: anything already installed is skipped.
set -euo pipefail

cd "$(dirname "$0")"
REPO="$(pwd)" # the mac/ folder

step() { printf '\n\033[1;32m==> %s\033[0m\n' "$1"; }

# --- Xcode Command Line Tools (needed by Homebrew and git) -------------------
if ! xcode-select -p >/dev/null 2>&1; then
  echo "Installing Xcode Command Line Tools. Finish the popup, then run this script again."
  xcode-select --install
  exit 1
fi

# --- Homebrew ----------------------------------------------------------------
if ! command -v brew >/dev/null 2>&1 && [ ! -x /opt/homebrew/bin/brew ]; then
  step "Installing Homebrew"
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

# Put brew on PATH for this script and for future shells (Apple Silicon path).
eval "$(/opt/homebrew/bin/brew shellenv)"
if ! grep -qs 'brew shellenv' "$HOME/.zprofile"; then
  echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> "$HOME/.zprofile"
fi

# --- Packages ----------------------------------------------------------------
step "Installing packages from the Brewfile"
# App Store apps (the `mas` lines) need you signed in to the App Store app first.
echo "Make sure you're signed in to the App Store app, or the App Store installs will fail."
brew update
brew bundle --file=./Brewfile

# --- Dotfiles, scripts and skills ---------------------------------------------
# Links shared/ and mac/ dotfiles into ~ (so editing ~/.zshrc edits this repo),
# scripts into ~/.local/bin, and the AI skills into each agent's skills folder.
step "Linking dotfiles, scripts and skills"
"$REPO/../shared/link.sh" mac

# --- Oh My Zsh + Powerlevel10k -------------------------------------------------
ZSH_DIR="$HOME/.oh-my-zsh"
if [ ! -d "$ZSH_DIR" ]; then
  step "Installing Oh My Zsh"
  # RUNZSH=no: don't open a new shell. CHSH=no: zsh is already the macOS default.
  # KEEP_ZSHRC=yes: keep the linked ~/.zshrc from this repo.
  RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi

P10K_DIR="$ZSH_DIR/custom/themes/powerlevel10k"
if [ ! -d "$P10K_DIR" ]; then
  step "Installing Powerlevel10k"
  git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$P10K_DIR"
fi

# --- Languages -----------------------------------------------------------------
mkdir -p "$HOME/.nvm" # nvm keeps Node versions here
export NVM_DIR="$HOME/.nvm"
set +u # nvm.sh is not written for `set -u`
# shellcheck disable=SC1091
source /opt/homebrew/opt/nvm/nvm.sh
if ! nvm ls --no-colors default >/dev/null 2>&1; then
  step "Installing the latest Node.js LTS with nvm"
  nvm install --lts
  nvm alias default 'lts/*'
fi
set -u

RUSTUP=/opt/homebrew/opt/rustup/bin/rustup
if ! "$RUSTUP" toolchain list 2>/dev/null | grep -q stable; then
  step "Installing the stable Rust toolchain"
  "$RUSTUP" default stable
fi

# --- LazyVim ---------------------------------------------------------------------
if [ ! -d "$HOME/.config/nvim" ]; then
  step "Installing LazyVim"
  git clone https://github.com/LazyVim/starter "$HOME/.config/nvim"
  rm -rf "$HOME/.config/nvim/.git"
fi

step "Done. Open a new Ghostty window to load the new shell setup."
cat <<'MANUAL'
Manual steps (need your accounts, so no script can do them):
  - Adobe Creative Cloud: sign in, then install Lightroom Classic from the app.
MANUAL
