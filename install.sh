#!/bin/bash
set -euo pipefail

DOTFILES="$HOME/dotfiles"

if [[ "$OSTYPE" == "darwin"* ]]; then
    PLATFORM="macos"
    SHELL_RC="zshrc"
    SHELL_TARGET="$HOME/.zshrc"
else
    PLATFORM="linux"
    SHELL_RC="bashrc"
    SHELL_TARGET="$HOME/.bashrc"
fi

OMARCHY_DIR="${OMARCHY_DIR:-/usr/share/omarchy}"

is_omarchy() {
    [[ "$PLATFORM" == "linux" ]] && [ -d "$OMARCHY_DIR" ]
}

usage() {
    cat <<'EOF'
Usage: ./install.sh [OPTIONS]

Without target flags, links only the core dotfiles (shell, terminal, Neovim,
tmux, yazi, ruff, herdr, btop, and platform bindings).

Targets:
  --dotfiles     Link core shell, editor, and terminal dotfiles
  --claude       Link Claude Code rules, skills, settings, statusline
  --codex        Link Codex rules, skills, and optional local config
  --pi           Link Pi config, extensions, themes, rules, and skills
  --omp          Link Oh My Pi config, rules, and skills
  --agy          Link agy (Antigravity CLI) rules and skills
  --grok         Link Grok CLI rules and skills
  --amp          Link Amp rules and skills
  --agents       Link all seven AI coding agents above
  --all          Link core dotfiles and all seven agents
  --plannotator  Link optional Plannotator config (not included in --all)

Modes:
  --dry-run      Print actions without changing files or symlinks
  --check        Audit managed symlinks and list missing CLI tools
  -h, --help     Show this help message
EOF
}

DO_CLAUDE=false
DO_CODEX=false
DO_PI=false
DO_OMP=false
DO_AGY=false
DO_GROK=false
DO_AMP=false
DO_PLANNOTATOR=false
DO_DOTFILES=false
DO_CHECK=false
DRY_RUN=false
HAS_TARGET=false

for arg in "$@"; do
    case "$arg" in
        --dotfiles)    DO_DOTFILES=true; HAS_TARGET=true ;;
        --claude)      DO_CLAUDE=true; HAS_TARGET=true ;;
        --codex)       DO_CODEX=true; HAS_TARGET=true ;;
        --pi)          DO_PI=true; HAS_TARGET=true ;;
        --omp)         DO_OMP=true; HAS_TARGET=true ;;
        --agy)         DO_AGY=true; HAS_TARGET=true ;;
        --grok)        DO_GROK=true; HAS_TARGET=true ;;
        --amp)         DO_AMP=true; HAS_TARGET=true ;;
        --agents)
            DO_CLAUDE=true; DO_CODEX=true; DO_PI=true; DO_OMP=true
            DO_AGY=true; DO_GROK=true; DO_AMP=true; HAS_TARGET=true
            ;;
        --all)
            DO_CLAUDE=true; DO_CODEX=true; DO_PI=true; DO_OMP=true
            DO_AGY=true; DO_GROK=true; DO_AMP=true; DO_DOTFILES=true
            HAS_TARGET=true
            ;;
        --plannotator) DO_PLANNOTATOR=true; HAS_TARGET=true ;;
        --dry-run)     DRY_RUN=true ;;
        --check)       DO_CHECK=true ;;
        -h|--help)     usage; exit 0 ;;
        *)
            echo "Unknown option: $arg" >&2
            usage >&2
            exit 2
            ;;
    esac
done

if $DO_CHECK && $HAS_TARGET; then
    echo "--check audits managed symlinks read-only and cannot be combined with target flags." >&2
    exit 2
fi

if ! $HAS_TARGET && ! $DO_CHECK; then
    DO_DOTFILES=true
fi

link() {
    local src="$1"
    local dst="$2"
    if $DRY_RUN; then
        echo "[dry-run] $dst -> $src"
        return 0
    fi
    if [ -e "$dst" ] && [ ! -L "$dst" ]; then
        mv "$dst" "$dst.backup"
        echo "Backed up $dst"
    fi
    mkdir -p "$(dirname "$dst")"
    ln -sfn "$src" "$dst"
    echo "$dst -> $src"
}

# Remove a single broken symlink $1 when its target points under $2.
prune_single_link() {
    local entry="$1"
    local prefix="$2"
    if [ -L "$entry" ] && [ ! -e "$entry" ] && [[ "$(readlink "$entry")" == "$prefix"* ]]; then
        if $DRY_RUN; then
            echo "[dry-run] remove stale $entry"
        else
            rm "$entry"
            echo "Removed stale $entry"
        fi
    fi
}

# Remove broken symlinks in $1 whose targets point under $2.
prune_links() {
    local dir="$1"
    local prefix="$2"
    [ -d "$dir" ] || return 0
    shopt -s nullglob
    for entry in "$dir"/*; do
        if [ -L "$entry" ] && [ ! -e "$entry" ] && [[ "$(readlink "$entry")" == "$prefix"* ]]; then
            if $DRY_RUN; then
                echo "[dry-run] remove stale $entry"
            else
                rm "$entry"
                echo "Removed stale $entry"
            fi
        fi
    done
    shopt -u nullglob
}

# Agent skill folders are real local folders with one link per skill in
# shared/skills, so external tools (claude.ai sync, hf skills add, Omarchy)
# write to the machine instead of into this repository.
link_skills() {
    local target_dir="$1"
    shopt -s nullglob
    for skill in "$DOTFILES/shared/skills/"*/; do
        [ -f "$skill/SKILL.md" ] || continue
        link "${skill%/}" "$target_dir/$(basename "$skill")"
    done
    shopt -u nullglob
    prune_links "$target_dir" "$DOTFILES/shared/skills/"
}

install_claude() {
    echo "Installing Claude Code config..."
    link "$DOTFILES/shared/claude/CLAUDE.md" "$HOME/.claude/CLAUDE.md"
    prune_single_link "$HOME/.claude/commands" "$DOTFILES/shared/claude/commands"
    link_skills "$HOME/.claude/skills"
    link "$DOTFILES/shared/claude/settings.json" "$HOME/.claude/settings.json"
    link "$DOTFILES/shared/ccstatusline" "$HOME/.config/ccstatusline"
}

install_codex() {
    echo "Installing Codex config..."
    link "$DOTFILES/shared/codex/AGENTS.md" "$HOME/.codex/AGENTS.md"
    if [ -f "$DOTFILES/shared/codex/config.toml" ]; then
        link "$DOTFILES/shared/codex/config.toml" "$HOME/.codex/config.toml"
    fi
    prune_single_link "$HOME/.codex/prompts" "$DOTFILES/shared/codex/prompts"
}

install_pi() {
    echo "Installing Pi config..."
    link "$DOTFILES/shared/codex/AGENTS.md" "$HOME/.pi/agent/AGENTS.md"
    link "$DOTFILES/shared/pi/settings.json" "$HOME/.pi/agent/settings.json"
    link "$DOTFILES/shared/pi/keybindings.json" "$HOME/.pi/agent/keybindings.json"
    link "$DOTFILES/shared/pi/cloak.json" "$HOME/.pi/agent/cloak.json"
    # Single-file extensions and package directories are both linked; package
    # deps live in shared/pi/node_modules (gitignored), never symlinked.
    shopt -s nullglob
    for extension in "$DOTFILES/shared/pi/extensions/"*.ts "$DOTFILES/shared/pi/extensions/"*/; do
        link "${extension%/}" "$HOME/.pi/agent/extensions/$(basename "$extension")"
    done
    prune_links "$HOME/.pi/agent/extensions" "$DOTFILES/shared/pi/extensions/"
    for theme in "$DOTFILES/shared/pi/themes/"*.json; do
        link "$theme" "$HOME/.pi/agent/themes/$(basename "$theme")"
    done
    prune_links "$HOME/.pi/agent/themes" "$DOTFILES/shared/pi/themes/"
    shopt -u nullglob
    if $DRY_RUN; then
        echo "[dry-run] sync Pi extension dependencies in $DOTFILES/shared/pi"
        return 0
    fi
    if ! command -v npm >/dev/null 2>&1; then
        echo "npm not found: Pi extension dependencies were not installed"
        return 1
    fi
    if [ ! -d "$DOTFILES/shared/pi/node_modules" ] || [ "$DOTFILES/shared/pi/package-lock.json" -nt "$DOTFILES/shared/pi/node_modules" ]; then
        (cd "$DOTFILES/shared/pi" && npm ci --omit=dev --legacy-peer-deps --silent)
    fi
}

install_omp() {
    echo "Installing Oh My Pi config..."
    link "$DOTFILES/shared/omp/config.yml" "$HOME/.omp/agent/config.yml"
    link "$DOTFILES/shared/codex/AGENTS.md" "$HOME/.omp/agent/AGENTS.md"
}

install_agy() {
    echo "Installing agy config..."
    link "$DOTFILES/shared/codex/AGENTS.md" "$HOME/.gemini/config/AGENTS.md"
    link "$DOTFILES/shared/agy/skills.json" "$HOME/.gemini/config/skills.json"
}

install_grok() {
    echo "Installing Grok config..."
    link "$DOTFILES/shared/codex/AGENTS.md" "$HOME/.grok/AGENTS.md"
    link_skills "$HOME/.grok/skills"
}

install_amp() {
    echo "Installing Amp config..."
    link "$DOTFILES/shared/codex/AGENTS.md" "$HOME/.config/amp/AGENTS.md"
}

install_plannotator() {
    echo "Installing Plannotator config..."
    link "$DOTFILES/shared/plannotator/config.json" "$HOME/.plannotator/config.json"
}

# Single source of truth for core dotfiles links on the current host.
# Invokes "$1 <src> <dst>" for every core dotfile link managed on this host.
each_dotfile_link() {
    local action="$1"
    "$action" "$DOTFILES/shared/tmux.conf" "$HOME/.tmux.conf"
    "$action" "$DOTFILES/shared/nvim" "$HOME/.config/nvim"
    "$action" "$DOTFILES/shared/yazi" "$HOME/.config/yazi"
    "$action" "$DOTFILES/shared/ruff/ruff.toml" "$HOME/.config/ruff/ruff.toml"
    # Omarchy owns btop and ghostty so they follow the active Omarchy theme.
    if ! is_omarchy; then
        "$action" "$DOTFILES/shared/btop/btop.conf" "$HOME/.config/btop/btop.conf"
    fi
    "$action" "$DOTFILES/shared/herdr/config.toml" "$HOME/.config/herdr/config.toml"
    if ! is_omarchy; then
        "$action" "$DOTFILES/$PLATFORM/ghostty" "$HOME/.config/ghostty"
    fi
    "$action" "$DOTFILES/$PLATFORM/$SHELL_RC" "$SHELL_TARGET"
    if is_omarchy; then
        "$action" "$DOTFILES/linux/hypr/bindings.lua" "$HOME/.config/hypr/shared-bindings.lua"
    fi
    if [[ "$PLATFORM" == "macos" ]]; then
        "$action" "$DOTFILES/macos/karabiner/karabiner.json" "$HOME/.config/karabiner/karabiner.json"
        "$action" "$DOTFILES/macos/omniwm/settings.luau" "$HOME/.config/omniwm/settings.luau"
        "$action" "$DOTFILES/macos/omniwm/shell/shell.luau" "$HOME/.config/omniwm/shell/shell.luau"
        "$action" "$DOTFILES/macos/omniwm/shell/.luaurc" "$HOME/.config/omniwm/shell/.luaurc"
        "$action" "$DOTFILES/macos/omniwm/shell/widgets" "$HOME/.config/omniwm/shell/widgets"
    fi
}

install_dotfiles() {
    echo "Installing dotfiles..."
    each_dotfile_link link
}

CHECK_ISSUES=0

# Audit one managed symlink ($1 expected source, $2 destination).
# Increments CHECK_ISSUES and returns 0 so each_dotfile_link checks every link.
check_link() {
    local src="$1"
    local dst="$2"
    if [ -L "$dst" ]; then
        local actual
        actual="$(readlink "$dst")"
        if [ "$actual" != "$src" ]; then
            if [ ! -e "$dst" ]; then
                echo "BROKEN: $dst -> $actual (expected $src)"
            else
                echo "DRIFTED: $dst -> $actual (expected $src)"
            fi
            CHECK_ISSUES=$((CHECK_ISSUES + 1))
        elif [ ! -e "$dst" ]; then
            echo "BROKEN: $dst -> $actual (target does not exist)"
            CHECK_ISSUES=$((CHECK_ISSUES + 1))
        fi
    elif [ -e "$dst" ]; then
        echo "DRIFTED: $dst is a regular file or directory (expected symlink -> $src)"
        CHECK_ISSUES=$((CHECK_ISSUES + 1))
    else
        echo "MISSING: $dst (expected symlink -> $src)"
        CHECK_ISSUES=$((CHECK_ISSUES + 1))
    fi
}

has_tool() {
    local tool="$1"
    if command -v "$tool" >/dev/null 2>&1; then
        return 0
    fi
    # Debian and Ubuntu package fd as fdfind.
    if [[ "$tool" == "fd" ]] && command -v fdfind >/dev/null 2>&1; then
        return 0
    fi
    return 1
}

check_setup() {
    CHECK_ISSUES=0
    echo "Checking managed symlinks..."
    each_dotfile_link check_link
    shopt -s nullglob
    for dir in \
        "$HOME/.agents/skills" \
        "$HOME/.claude/skills" \
        "$HOME/.grok/skills" \
        "$HOME/.pi/agent/extensions" \
        "$HOME/.pi/agent/themes"; do
        [ -d "$dir" ] || continue
        for entry in "$dir"/*; do
            if [ -L "$entry" ] && [ ! -e "$entry" ]; then
                echo "BROKEN: $entry -> $(readlink "$entry")"
                CHECK_ISSUES=$((CHECK_ISSUES + 1))
            fi
        done
    done
    shopt -u nullglob
    if [ "$CHECK_ISSUES" -eq 0 ]; then
        echo "All checked symlinks resolve cleanly."
    else
        echo "Found $CHECK_ISSUES symlink issue(s). Re-run ./install.sh for the affected target(s)."
    fi

    echo "Checking core CLI tools..."
    local missing=()
    for tool in nvim rg fd fzf jq gh uv ruff ty shellcheck; do
        if ! has_tool "$tool"; then
            missing+=("$tool")
        fi
    done
    if [ "${#missing[@]}" -eq 0 ]; then
        echo "All core CLI tools are on PATH."
    else
        echo "Note: missing CLI tools on PATH (non-fatal, see docs/tools.md): ${missing[*]}"
    fi

    [ "$CHECK_ISSUES" -eq 0 ]
}

if $DO_CLAUDE; then install_claude; fi
if $DO_CODEX; then install_codex; fi
if $DO_PI; then install_pi; fi
if $DO_OMP; then install_omp; fi
if $DO_AGY; then install_agy; fi
if $DO_GROK; then install_grok; fi
if $DO_AMP; then install_amp; fi
if $DO_PLANNOTATOR; then install_plannotator; fi
# Codex, Pi, Oh My Pi, agy, and Amp all read ~/.agents/skills.
if $DO_CODEX || $DO_PI || $DO_OMP || $DO_AGY || $DO_AMP; then link_skills "$HOME/.agents/skills"; fi
if $DO_DOTFILES; then install_dotfiles; fi
if $DO_CHECK; then
    if check_setup; then
        exit 0
    fi
    exit 1
fi

echo "Done!"
