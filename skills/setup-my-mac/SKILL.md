---
name: setup-my-mac
description: Set up or update Yuqi's Mac from the set-up-my-machine repo (Homebrew packages, apps, dotfiles, shell, editor, personal scripts). Use when setting up a new Mac, re-running the Mac setup, or adding/removing a Mac app, CLI tool, dotfile or personal script so that future setups include it.
---

# Set up my Mac

Everything lives in the `set-up-my-machine` repo. Never install things by hand only: every change goes into the repo so the next Mac gets it too.

## Find the repo

1. If this skill was loaded through a symlink, the repo is two folders above the real path of this file: `realpath <this SKILL.md>/../..`.
2. Otherwise use `~/PersonalWorkspace/set-up-my-machine`, cloning it if missing:
   `git clone https://github.com/YuqiHuai/set-up-my-machine.git ~/PersonalWorkspace/set-up-my-machine`

Keep the clone: dotfiles, scripts and skills are symlinked into it.

## Layout

| Path | What |
|---|---|
| `mac/setup.sh` | The Mac setup. Safe to re-run; skips what is already done. |
| `mac/Brewfile` | Every Mac package: CLI tools (`brew`), apps and fonts (`cask`), App Store apps (`mas`). |
| `mac/dotfiles/<pkg>/` | Mac-only dotfiles, e.g. `~/.config/zsh/os.zsh`, `~/.config/git/os.gitconfig`. |
| `shared/dotfiles/<pkg>/` | Dotfiles shared with Linux: zsh, git, tmux, zellij, herdr (`~/.config/herdr/config.toml`). |
| `shared/bin/` | Personal scripts shared with Linux, linked into `~/.local/bin`. |
| `shared/link.sh` | Links dotfiles (GNU Stow), scripts and skills. Called by `mac/setup.sh`. |

Each dotfile package mirrors the home folder: `shared/dotfiles/zsh/.zshrc` becomes `~/.zshrc`.

## Run the setup

1. Ask the user to sign in to the App Store app first (`mas` cannot sign in).
2. If Xcode Command Line Tools are missing, the script starts their installer and exits; run it again after the popup finishes.
3. Run `mac/setup.sh` from the repo. It installs Homebrew if needed, runs `brew bundle`, links dotfiles/scripts/skills, installs Oh My Zsh + Powerlevel10k, Node LTS via nvm, the stable Rust toolchain, and LazyVim.
4. Verify: `brew bundle check --file=mac/Brewfile` reports satisfied, and `zsh -ic 'echo $ZSH_THEME; nvm --version; rustc --version; conda --version'` works.

## Steps the agent cannot do

Commands that need a password (`sudo`) or a real terminal fail from an agent shell. Give the user the exact command to run in Ghostty, then re-check:

- Casks that write outside `/Applications` or need `sudo` (e.g. adopting an app installed from a DMG: `brew install --cask --adopt <cask>`).
- "Operation not permitted" even with `sudo` on an app: macOS App Management protection. The user enables Ghostty in System Settings → Privacy & Security → App Management, restarts Ghostty, and retries.
- `gh auth login` (interactive).
- `herdr machine add <user>@<host> --label <name>`: herdr asks before installing its server on the remote machine.

## herdr

- Config: `shared/dotfiles/herdr/.config/herdr/config.toml` (tmux-style keys with the `Ctrl-a` prefix). Validate with `herdr config check`, apply with `herdr server reload-config`. Avoid keys used by Ghostty (`Cmd-…`) and Magnet (`Ctrl-Option-…`).
- The agents sidebar shows `state · machine · workspace · tab`. This Mac shows as `LC`: each zsh in a herdr pane reports `HERDR_HOST_LABEL` (set in `mac/dotfiles/zsh-mac/.config/zsh/os.zsh`) as the `$host` pane token, and herdr's built-in `Local` label is hidden. Remote machines show their herdr machine label instead.
- To test a remote machine without a server, use the `setup-my-linux` skill's test container (`linux/scripts/test-bootstrap.sh --agent`) and add it with `herdr machine add ssh://tester@localhost:2222 --label DK`.

## Make a change

- **Prefer Homebrew** for everything. Search with `brew search <name>`, check with `brew info`. Only fall back to a script step in `mac/setup.sh` when no formula or cask exists.
- **Add a package:** add a commented line to the right section of `mac/Brewfile`, then `brew bundle --file=mac/Brewfile`.
- **App installed outside Homebrew** (DMG): add its cask, then `brew install --cask --adopt <cask>`.
- **App Store app:** `mas list` / `mas search <name>` for the ID, then `mas "Name", id: <id>`.
- **Add a dotfile:** put it in `shared/dotfiles/<pkg>/` if Linux uses it too, else `mac/dotfiles/<pkg>/`, at its path relative to `~`. Mac-only shell or git settings go in `mac/dotfiles/zsh-mac/.config/zsh/os.zsh` or `mac/dotfiles/git-mac/.config/git/os.gitconfig`. Then run `shared/link.sh mac`.
- **Add a script:** `shared/bin/` (works on both) or `mac/bin/` (Mac only), executable, then `shared/link.sh mac`.
- If a change also affects Linux, update the `setup-my-linux` side too (`linux/`), or tell the user what is left.
- Commit the change in the repo with a short message; push only when the user asks.
