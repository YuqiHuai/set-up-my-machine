# set-up-my-machine

Setup for my Mac and Linux machines: packages, apps, dotfiles, shell, editor and personal scripts, plus AI agent skills that run and maintain it.

## Set up a machine

```bash
git clone https://github.com/YuqiHuai/set-up-my-machine.git ~/PersonalWorkspace/set-up-my-machine
cd ~/PersonalWorkspace/set-up-my-machine

mac/setup.sh        # macOS: sign in to the App Store first
linux/install.sh    # Debian/Ubuntu; add --desktop for desktop apps
```

Both are safe to re-run. Keep the clone: dotfiles, scripts and skills are symlinked into it, so editing `~/.zshrc` edits the repo. Files that would be replaced are moved to `~/.dotfiles-backup/<timestamp>/`.

Or open Claude Code, Codex or Antigravity in the clone and ask it to set up this machine.

## Layout

```
mac/
  setup.sh           Mac setup: Homebrew, Brewfile, links, Oh My Zsh, Node, Rust, LazyVim
  Brewfile           every Mac package, app, font and App Store app
  dotfiles/          Mac-only dotfiles (zsh-mac, git-mac)
linux/
  install.sh         Linux setup: runs linux/tools/<category>/*.sh, then links
  tools/             one installer per tool (core, system, shell, languages, editors, fonts, desktop)
  dotfiles/          Linux-only dotfiles (zsh-linux, git-linux, wezterm)
  bin/               Linux-only scripts
  scripts/           test-bootstrap.sh: run the Linux setup in a clean Ubuntu container
shared/
  dotfiles/          dotfiles for both: zsh, git, tmux, zellij
  bin/               scripts for both, linked into ~/.local/bin
  link.sh            links dotfiles (GNU Stow), scripts and skills
skills/
  setup-my-mac/      AI skill: run and maintain the Mac setup
  setup-my-linux/    AI skill: run and maintain the Linux setup
```

Each dotfile package mirrors the home folder: `shared/dotfiles/zsh/.zshrc` becomes `~/.zshrc`. Settings that differ between Mac and Linux live in `~/.config/zsh/os.zsh` and `~/.config/git/os.gitconfig`, which come from `mac/dotfiles` or `linux/dotfiles`.

## AI skills

The setup links each skill in `skills/` into:

- `~/.claude/skills/` (Claude Code)
- `~/.agents/skills/` (Codex, Antigravity)
- `~/.gemini/config/skills/` (Antigravity IDE, if `~/.gemini` exists)

Inside this repo, `.claude/skills` and `.agents/skills` point to `skills/`, so the skills also work in a fresh clone before any setup has run.
