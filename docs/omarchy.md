# Omarchy setup

Notes and checklist for Arch Linux machines running Omarchy with Hyprland.

## How Omarchy interacts with dotfiles

- Omarchy installs Node.js through `mise` and provides `claude`, `codex`, `pi`, and `omp` shims that install each agent on first run.
- `install.sh` skips linking Ghostty and `btop` configs when `/usr/share/omarchy` exists so both apps follow the active Omarchy theme automatically.
- Shared Hyprland key bindings live in `linux/hypr/bindings.lua` (Vim-style `Super+H/J/K/L` focus, `Shift` to swap, and `Super+[` / `Super+]` column moves). `install.sh` links that file to `~/.config/hypr/shared-bindings.lua` so each machine can keep machine-local bindings (such as a microphone dictation key) in its own `~/.config/hypr/bindings.lua`.

## New Omarchy machine checklist

1. Install Ghostty and set it as the default terminal (Omarchy defaults to `foot`):
   ```bash
   omarchy install terminal ghostty
   ```
2. Clone this repository and link everything:
   ```bash
   git clone https://github.com/maedmatt/dotfiles.git ~/dotfiles && cd ~/dotfiles
   ./install.sh --all
   ```
3. Load the shared Hyprland bindings at the top of `~/.config/hypr/bindings.lua`, then run `hyprctl reload`:
   ```lua
   -- Key bindings shared by all Omarchy machines (dotfiles linux/hypr/bindings.lua).
   -- Machine-specific bindings below override them.
   require("hypr.shared-bindings")
   ```
4. Install Herdr integrations (see [docs/agents.md](agents.md)).
5. Disable duplicate terminal desktop notifications by adding `desktop-notifications = false` to `~/.config/ghostty/config` and adding `command=true` under `[desktop-notifications]` in `~/.config/foot/foot.ini`.
6. Start each coding agent once and complete login.
