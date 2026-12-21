# Shared by Mac and Linux. OS-specific settings live in ~/.config/zsh/os.zsh,
# linked from mac/dotfiles/zsh-mac or linux/dotfiles/zsh-linux.

# Path to Oh My Zsh
export ZSH="$HOME/.oh-my-zsh"

# Personal scripts, cargo-installed tools, and bun global installs
export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$HOME/.bun/bin:$PATH"

# OS-specific PATHs and tool locations (before Oh My Zsh, so plugins find the tools)
[[ -f ~/.config/zsh/os.zsh ]] && source ~/.config/zsh/os.zsh

# Theme
ZSH_THEME="powerlevel10k/powerlevel10k"

# Oh My Zsh update reminder every 5 days
zstyle ':omz:update' frequency 5

# Plugins
plugins=(
  git
  docker
  conda
  rsync
  sudo
  tmux
  zoxide
)

# Load Oh My Zsh
source $ZSH/oh-my-zsh.sh

# Prompt config
[[ -f ~/.p10k.zsh ]] && source ~/.p10k.zsh

# Aliases
[[ -f ~/.aliases.zsh ]] && source ~/.aliases.zsh

# NVM: os.zsh sets NVM_SH to where nvm.sh lives on this OS
export NVM_DIR="$HOME/.nvm"
[[ -n "${NVM_SH:-}" && -s "$NVM_SH" ]] && source "$NVM_SH"

# Conda, loaded on first use to keep startup fast. os.zsh sets CONDA_ROOT.
conda() {
  unset -f conda
  local conda_sh="${CONDA_ROOT:-}/etc/profile.d/conda.sh"
  if [[ -f "$conda_sh" ]]; then
    source "$conda_sh"
    conda "$@"
  else
    echo "conda is not installed at ${CONDA_ROOT:-<CONDA_ROOT unset>}" >&2
    return 127
  fi
}

# Better shell behavior
setopt autocd
setopt interactivecomments
setopt histignorealldups

# Machine-specific settings and secrets (not in the repo)
[[ -f ~/.zshrc.local ]] && source ~/.zshrc.local

# herdr: label this pane with the machine's short name ($host token in the agents panel).
# HERDR_HOST_LABEL is set per OS in os.zsh (or in ~/.zshrc.local); no label, no report.
if [[ -n "${HERDR_PANE_ID:-}" && -n "${HERDR_HOST_LABEL:-}" ]] && (( $+commands[herdr] )); then
  herdr pane report-metadata "$HERDR_PANE_ID" --source localhost --token "host=$HERDR_HOST_LABEL" >/dev/null 2>&1 &!
fi
