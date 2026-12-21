# set-up-my-machine

Setup for my Mac and Linux machines: packages, apps, dotfiles, shell, editor and personal scripts, plus AI agent skills that run and maintain it.

## Set up a machine

```bash
git clone https://github.com/YuqiHuai/set-up-my-machine.git ~/PersonalWorkspace/set-up-my-machine
cd ~/PersonalWorkspace/set-up-my-machine

mac/setup.sh              # macOS: sign in to the App Store first
linux/install.sh          # Debian/Ubuntu: full setup; add --desktop for desktop apps
linux/install.sh --agent  # Debian/Ubuntu: light remote agent machine (Claude, Codex, herdr)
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
  tools/             one installer per tool (core, system, shell, languages, editors, fonts, agents, desktop)
  dotfiles/          Linux-only dotfiles (zsh-linux, git-linux)
  bin/               Linux-only scripts
  scripts/           test-container.sh: an SSH-able Ubuntu container on localhost:2222
                     test-bootstrap.sh: run linux/install.sh in that container
shared/
  dotfiles/          dotfiles for both: zsh, git, tmux, zellij, herdr
  bin/               scripts for both, linked into ~/.local/bin
  link.sh            links dotfiles (GNU Stow), scripts and skills
skills/
  setup-my-mac/      AI skill: run and maintain the Mac setup
  setup-my-linux/    AI skill: run and maintain the Linux setup
```

Each dotfile package mirrors the home folder: `shared/dotfiles/zsh/.zshrc` becomes `~/.zshrc`. Settings that differ between Mac and Linux live in `~/.config/zsh/os.zsh` and `~/.config/git/os.gitconfig`, which come from `mac/dotfiles` or `linux/dotfiles`.

## Remote agent machines (herdr)

herdr runs agents on other machines and shows them in the same sidebar. To add one:

1. Set it up with `linux/install.sh --agent` (or at least give it your SSH key).
2. From the Mac, in a real terminal: `herdr machine add <user>@<host> --label <name>`
   (`ssh://user@host:port` for a non-standard port). herdr asks before installing its
   server there, so this cannot run from an agent shell.

The sidebar shows each agent as `state · machine · workspace · tab`. Remote machines show
their herdr label; this Mac shows `LC`, which every zsh in a herdr pane reports from
`HERDR_HOST_LABEL` (set in `mac/dotfiles/zsh-mac/.config/zsh/os.zsh`). Leave
`HERDR_HOST_LABEL` unset on remote machines, or their name appears twice.

To try it without a server: `colima start --cpu 4 --memory 8`, then
`linux/scripts/test-bootstrap.sh --agent`, then
`herdr machine add ssh://tester@localhost:2222 --label DK`.

## AI skills

The setup links each skill in `skills/` into:

- `~/.claude/skills/` (Claude Code)
- `~/.agents/skills/` (Codex, Antigravity)
- `~/.gemini/config/skills/` (Antigravity IDE, if `~/.gemini` exists)

Inside this repo, `.claude/skills` and `.agents/skills` point to `skills/`, so the skills also work in a fresh clone before any setup has run.
