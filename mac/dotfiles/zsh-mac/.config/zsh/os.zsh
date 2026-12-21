# macOS-specific shell settings, sourced early by ~/.zshrc.

# Rust: Homebrew's rustup is keg-only, so add its rustc/cargo proxies explicitly
export PATH="/opt/homebrew/opt/rustup/bin:$PATH"

# nvm and conda come from Homebrew
NVM_SH="/opt/homebrew/opt/nvm/nvm.sh"
[[ -s "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm" ]] && source "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm"
CONDA_ROOT="/opt/homebrew/Caskroom/miniconda/base"

# Clipboard
alias clip="pbcopy"
