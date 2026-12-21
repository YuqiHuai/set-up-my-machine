---
name: setup-my-linux
description: Set up or update Yuqi's Linux machine (Debian/Ubuntu, including servers, containers and WSL) from the set-up-my-machine repo (apt packages, CLI tools, languages, dotfiles, shell, editor, personal scripts, optional desktop apps). Use when setting up a new Linux machine, re-running the Linux setup, or adding/removing a Linux tool, dotfile or personal script so that future setups include it.
---

# Set up my Linux machine

Everything lives in the `set-up-my-machine` repo. Never install things by hand only: every change goes into the repo so the next machine gets it too.

## Find the repo

1. If this skill was loaded through a symlink, the repo is two folders above the real path of this file: `realpath <this SKILL.md>/../..`.
2. Otherwise clone it (install `git` with `sudo apt-get install -y git` first if needed):
   `git clone https://github.com/YuqiHuai/set-up-my-machine.git ~/set-up-my-machine`

Keep the clone unless using `--one-shot`: dotfiles, scripts and skills are symlinked into it.

## Layout

| Path | What |
|---|---|
| `linux/install.sh` | The Linux setup. Runs every installer in `linux/tools/` by category, then links dotfiles. |
| `linux/tools/<category>/*.sh` | One installer per tool: `core`, `system`, `shell`, `languages`, `editors`, `fonts`, `desktop`. |
| `linux/dotfiles/<pkg>/` | Linux-only dotfiles: `~/.config/zsh/os.zsh`, `~/.config/git/os.gitconfig`, WezTerm. |
| `linux/bin/` | Linux-only personal scripts (e.g. `lsdisk`). |
| `shared/dotfiles/<pkg>/` | Dotfiles shared with the Mac: zsh, git, tmux, zellij. |
| `shared/bin/` | Personal scripts shared with the Mac, linked into `~/.local/bin`. |
| `shared/link.sh` | Links dotfiles (GNU Stow), scripts and skills. Called by `linux/install.sh`. |

Each dotfile package mirrors the home folder: `shared/dotfiles/zsh/.zshrc` becomes `~/.zshrc`.

## Run the setup

`linux/install.sh` needs `sudo` right away (apt). From an agent shell without a terminal, `sudo` cannot ask for a password: check `sudo -n true`. If that fails, give the user the command to run in their own terminal and verify afterwards.

- Default (servers, containers, WSL, workstations): `linux/install.sh`
- Also install desktop apps (VS Code, Hyper, WezTerm): `linux/install.sh --desktop`
- Copy dotfiles and scripts instead of linking, so the clone can be deleted: `linux/install.sh --one-shot`
- Move existing dotfiles into the repo instead of backing them up: `linux/install.sh --adopt-dotfiles`

Existing dotfiles that would be replaced are moved to `~/.dotfiles-backup/<timestamp>/`.

Verify: `zsh -ic 'echo $ZSH_THEME; nvm --version; rustc --version'` works, and `ls -l ~/.zshrc` points into the repo. zsh becomes the login shell only after logging out and back in.

To test the whole setup in a clean Ubuntu container: `linux/scripts/test-bootstrap.sh` (needs Docker).

## Make a change

- **Add a tool:** add an idempotent installer `linux/tools/<category>/<tool>.sh` (`set -euo pipefail`, skip if already installed). `install.sh` runs every `*.sh` in each category automatically. Desktop-only apps go in `linux/tools/desktop/`.
- **Add a dotfile:** put it in `shared/dotfiles/<pkg>/` if the Mac uses it too, else `linux/dotfiles/<pkg>/`, at its path relative to `~`. Linux-only shell or git settings go in `linux/dotfiles/zsh-linux/.config/zsh/os.zsh` or `linux/dotfiles/git-linux/.config/git/os.gitconfig`. Then run `shared/link.sh linux`.
- **Add a script:** `shared/bin/` (works on both) or `linux/bin/` (Linux only), executable, then `shared/link.sh linux`.
- Never let an installer append to `~/.zshrc`: it is a shared file in the repo. Put Linux-only shell setup in `os.zsh` instead.
- If a change also affects the Mac, update the `setup-my-mac` side too (`mac/`), or tell the user what is left.
- Commit the change in the repo with a short message; push only when the user asks.
