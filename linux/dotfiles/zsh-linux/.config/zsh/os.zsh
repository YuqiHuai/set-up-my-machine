# Linux-specific shell settings, sourced early by ~/.zshrc.

# Homebrew on Linux, if installed
if [ -x "/home/linuxbrew/.linuxbrew/bin/brew" ]; then
  eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
fi

# nvm and Miniconda install into the home folder on Linux
NVM_SH="$HOME/.nvm/nvm.sh"
[[ -s "$HOME/.nvm/bash_completion" ]] && source "$HOME/.nvm/bash_completion"
CONDA_ROOT="$HOME/miniconda3"

# Rust (rustup's installer)
[ -f "$HOME/.cargo/env" ] && source "$HOME/.cargo/env"

# Flutter SDK
export PATH="$HOME/development/flutter/bin:$PATH"

# bun completions (bun's installer)
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

# eza is installed by tools/system/eza.sh
command -v eza >/dev/null && alias ls="eza --icons"

# WezTerm from Flatpak
alias wezterm='flatpak run org.wezfurlong.wezterm'

# Clipboard
alias clip="xclip -sel clip"
