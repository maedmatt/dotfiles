# Agents, rules, and skills

All seven coding harnesses share one global rule file and one set of skills so behavior stays consistent regardless of which agent runs a task.

## Shared global rules

`shared/claude/CLAUDE.md` is the single cross-project rule file, and `shared/codex/AGENTS.md` is a symlink to it. Running `./install.sh --agents` links that rule file into every harness:

| Harness | Global rule path |
| --- | --- |
| Claude Code | `~/.claude/CLAUDE.md` |
| Codex | `~/.codex/AGENTS.md` |
| Pi | `~/.pi/agent/AGENTS.md` |
| Oh My Pi | `~/.omp/agent/AGENTS.md` |
| agy (Antigravity CLI) | `~/.gemini/config/AGENTS.md` (kept separate from Gemini CLI's `~/.gemini/GEMINI.md`) |
| Grok CLI | `~/.grok/AGENTS.md` |
| Amp | `~/.config/amp/AGENTS.md` |

## Shared skills

Task-specific procedures live under `shared/skills/`. Each skill directory contains a `SKILL.md` with a single-line double-quoted `description` so every harness parser loads it cleanly.

`install.sh` links each folder in `shared/skills/` individually into three real local directories:

- `~/.agents/skills/` for Codex, Pi, Oh My Pi, Amp, and agy (via `shared/agy/skills.json` linked to `~/.gemini/config/skills.json`). In Codex CLI, type `$` (not `/`) to open the skill suggestion popup, or run `/skills` to list loaded skills.
- `~/.claude/skills/` for Claude Code
- `~/.grok/skills/` for Grok CLI (which does not scan `~/.agents/skills/`)

Keeping those three target folders as real directories lets external tools (Claude's cloud skill sync under `~/.claude/skills/synced/`, `hf skills add`, and Omarchy) write skills locally without dirtying this repository. Re-running `./install.sh --agents` adds links for new skills and prunes broken links for deleted ones. Restart open agent sessions to pick up new or renamed skills.

To install external tool-managed skills on a machine:

```bash
hf skills add --global
```

The `herdr` and `agent-usage` skills delegate to `herdr --skill` and `agent-usage --skill` so instructions always match the installed binary version.

## Herdr integrations

Herdr integrations report live agent state into the Herdr sidebar. Install them per machine for the harnesses you run inside Herdr:

```bash
herdr integration install claude
herdr integration install pi
herdr integration install omp
```

The Claude integration writes an extra hook entry with an absolute path into `shared/claude/settings.json`. Because that file already includes the portable `$HOME` hook, discard the extra edit afterward:

```bash
git -C ~/dotfiles checkout shared/claude/settings.json
```

After upgrading Herdr, run `herdr integration status` and refresh any outdated integration.

## Oh My Pi local overrides

Oh My Pi writes interactive setting changes back into its config file. Keep credentials and machine-local model overrides out of tracked `shared/omp/config.yml` by passing an untracked overlay file when needed (create `~/.omp/agent/local.yml` first, then run `omp --config ~/.omp/agent/local.yml`).

## Plannotator (optional)

Plannotator is enabled only on machines where you want browser-based plan and diff review. On those machines, run the upstream installer and then `./install.sh --plannotator`. Avoid committing plugin or package entries that Plannotator appends to tracked `shared/claude/settings.json` or `shared/pi/settings.json`.
