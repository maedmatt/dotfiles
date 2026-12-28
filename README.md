# dotfiles

Shared shell, terminal, Neovim, and AI coding agent configuration for macOS, Omarchy, and Ubuntu. Running `install.sh` symlinks files from this repository into place, backing up any existing non-symlink file with a `.backup` suffix first. The script installs no software, so install prerequisites from [docs/tools.md](docs/tools.md) before running it on a new machine.

## Quick start

```bash
git clone https://github.com/maedmatt/dotfiles.git ~/dotfiles && cd ~/dotfiles

./install.sh               # core shell, terminal, and editor dotfiles
./install.sh --agents      # all seven AI coding agents
./install.sh --all         # core dotfiles and all seven agents
./install.sh --dry-run --all  # preview links without modifying disk
./install.sh --check       # audit symlinks and missing CLI tools
./install.sh --help        # list individual agent and optional flags
```

You can also target individual harnesses (`--claude`, `--codex`, `--pi`, `--omp`, `--agy`, `--grok`, `--amp`) or optional per-machine tools (`--plannotator`, excluded from `--all`).

## Repository layout

```text
shared/
├── agy/            # agy skills.json (points agy at ~/.agents/skills)
├── btop/           # btop config (skipped on Omarchy)
├── ccstatusline/   # Claude Code status line
├── claude/         # Claude Code rules, commands, and settings
├── codex/          # Codex AGENTS.md symlink and prompts
├── ghostty/        # cross-platform terminal settings
├── herdr/          # Herdr terminal workspace config
├── nvim/           # Neovim 0.12 config (ty + ruff Python LSP)
├── omp/            # Oh My Pi settings
├── pi/             # Pi settings, extensions, and themes
├── plannotator/    # optional Plannotator config (--plannotator)
├── ruff/           # global Ruff defaults
├── skills/         # shared Agent Skills across all seven harnesses
├── tmux.conf       # tmux config
└── yazi/           # Yazi file manager config
macos/              # zshrc, ghostty, Karabiner-Elements
linux/              # bashrc, ghostty, shared Hyprland bindings
docs/               # topic guides
```

## Guides

- [docs/tools.md](docs/tools.md): per-OS installation notes and required CLI tools.
- [docs/agents.md](docs/agents.md): shared rules, skills, harness wiring, Herdr integrations, Oh My Pi overlays, and Plannotator.
- [docs/omarchy.md](docs/omarchy.md): Omarchy setup checklist and shared Hyprland key bindings.
