# Tools and operating systems

This guide lists the operating systems supported by `dotfiles` and the CLI tools each part of the setup expects on `PATH`.

## Operating systems

| System | Shell config | Where tools come from |
| --- | --- | --- |
| macOS | `macos/zshrc` | Homebrew and `uv tool install` |
| Omarchy (Arch Linux with Hyprland) | `linux/bashrc` (loads Omarchy's shell setup) | Omarchy, `pacman`, and `uv tool install` |
| Ubuntu worker machines | `linux/bashrc` | Upstream release binaries in `~/.local/bin` (no sudo needed) and `uv tool install` |

On Ubuntu worker machines:

- `apt` ships older Neovim and `fzf` builds than this config expects, so install both from their GitHub releases into `~/.local/bin`.
- The prebuilt Tree-sitter CLI requires glibc 2.39 (Ubuntu 24.04 or newer). On older Ubuntu releases, build it with `cargo install tree-sitter-cli`.

## Shell and editor

| Tool | What uses it |
| --- | --- |
| [Neovim](https://github.com/neovim/neovim/blob/master/INSTALL.md) | Editor (`shared/nvim`). Requires version 0.12 or newer. |
| [Tree-sitter CLI](https://github.com/tree-sitter/tree-sitter/tree/master/crates/cli) | Builds `nvim-treesitter` (`main` branch) parsers. Requires binary version 0.26.1 or newer, not the npm package. |
| [ripgrep](https://github.com/BurntSushi/ripgrep), [fd](https://github.com/sharkdp/fd), [bat](https://github.com/sharkdp/bat) | Neovim file search (`fzf-lua`) and previews |
| [fzf](https://github.com/junegunn/fzf) | Neovim file search and shell fuzzy history (`fzf --bash`, `fzf --zsh`). Version 0.48 or newer. |
| [lazygit](https://github.com/jesseduffield/lazygit) | The `lg` alias and `<leader>gg` in Neovim |
| [Yazi](https://yazi-rs.github.io/docs/installation) | File manager (`shared/yazi`) and the `y` shell function in `macos/zshrc` |
| [tmux](https://github.com/tmux/tmux/wiki/Installing) | Persistent shells on remote machines (`shared/tmux.conf`) |
| [Herdr](https://herdr.dev/docs/install/) | Multi-agent terminal workspace (`shared/herdr`), see [docs/agents.md](agents.md) |
| [btop](https://github.com/aristocratos/btop) | System monitor (`shared/btop`, skipped on Omarchy) |
| [nvitop](https://github.com/XuehaiPan/nvitop) | GPU monitor on NVIDIA machines (`uv tool install nvitop`) |
| [Ghostty](https://ghostty.org/download) | Terminal on macOS and Omarchy (`macos/ghostty`, `linux/ghostty`) |
| [Karabiner-Elements](https://karabiner-elements.pqrs.org/) | macOS keyboard remapping (`macos/karabiner`) |
| [OmniWM](https://github.com/OmniNull/OmniWM) | macOS tiling window manager and status bar (`macos/omniwm`) |
| [TeX Live](https://www.tug.org/texlive/) ([MacTeX](https://www.tug.org/mactex/)) and [zathura](https://pwmt.org/projects/zathura/) | LaTeX editing in Neovim (`vimtex` and `texlab`) |

## Development

| Tool | What uses it |
| --- | --- |
| [uv](https://docs.astral.sh/uv/getting-started/installation/) | Python environments, projects, and `uv tool install` binaries |
| [ruff](https://docs.astral.sh/ruff/) | Python formatting, linting, complexity checks (`C901`), and Neovim Python diagnostics (`uv tool install ruff`) |
| [ty](https://docs.astral.sh/ty/) | Python type checking and Neovim Python LSP (`uv tool install ty`) |
| [vulture](https://github.com/jendrikseipp/vulture) | Dead-code scan candidates for `/consolidate` (`uv tool install vulture`) |
| [biome](https://biomejs.dev/) | TypeScript, JavaScript, JSON, and CSS linting and formatting in Neovim and web repos |
| [shellcheck](https://www.shellcheck.net/) | Shell script linting (`install.sh`, hooks, and Neovim `bashls`) |
| [gh](https://github.com/cli/cli) | GitHub CLI used interactively and by agents |
| [jq](https://jqlang.org/download/) | JSON processing in shell scripts and Neovim formatting |
| [hf](https://huggingface.co/docs/huggingface_hub/guides/cli) | Hugging Face Hub CLI and the external `hf-cli` skill |
| [copier](https://copier.readthedocs.io/en/stable/) | Project scaffolding via the `uvinit` alias in `macos/zshrc` (`uv tool install copier`) |

## Coding agents

| Tool | Install flag and notes |
| --- | --- |
| [Claude Code](https://code.claude.com/docs/en/setup) | `--claude` (status line uses [bun](https://bun.sh/docs/installation) for `bunx ccstatusline`) |
| [Codex](https://github.com/openai/codex) | `--codex` |
| [Pi](https://pi.dev) | `--pi` (install Pi first, requires Node.js 22.19 or newer for extension deps) |
| [Oh My Pi](https://github.com/can1357/oh-my-pi) | `--omp` |
| [agy (Antigravity CLI)](https://antigravity.google) | `--agy` (see [CLI reference](https://antigravity.google/docs/cli/reference.md)) |
| [Grok CLI](https://grok.com) | `--grok` |
| [Amp](https://ampcode.com) | `--amp` |
| [Plannotator](https://plannotator.ai) | Optional `--plannotator` (not included in `--all`) |
