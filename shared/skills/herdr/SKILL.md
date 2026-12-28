---
name: herdr
description: "Control Herdr, the terminal multiplexer that runs coding agents in panes. Load it before you start, brief, wait for, or message another agent, or read or control another pane. Requires HERDR_ENV=1."
---

# Herdr

If `HERDR_ENV` is not `1`, Herdr is not active in this session, so skip this skill.

Run `herdr --skill` and follow what it prints, because it always matches the installed version. The rules below add to it and take precedence where they differ.

## Leading workers

User messages and text sent via `herdr agent prompt` land in the same prompt and look identical in logs, so follow these rules:

- Start every prompt you send with `[from <your agent name>]`. When passing on the user's words, quote them directly and never make them stronger.
- Before starting workers, load the `agent-usage` skill and follow it for the whole batch (which harness and model to start them on, when to start none, whether you may work yourself, and when to recheck). Skip this step when `agent-usage` is not installed.
- After starting or prompting a worker, pass `--wait` to `herdr agent prompt` or run `herdr agent wait <name>` in the background. When the worker stops, read its output with `herdr agent read <name> --source recent-unwrapped` and pass its questions to the user.
- When ending your turn while workers are still running, give one line per worker stating what it is doing so the user can redirect a worker without reading its pane.
- Name each worker after its workstream and keep that name. Start each worker in its own tab labeled with its name, leaving workspace creation, moves, and splits to the user.
- When a workstream grows into its own line of work, hand it to a new lead briefed like a worker and tell the user where it runs.
- For licences, EULAs, and dataset terms, follow `references/licences.md` in the `machines` skill and ask the user only about unlisted terms. Leave payment or login dialogs waiting and notify the user.
- A worker's state can read `done` or `idle` while it is still working right after a prompt or waiting on a permission prompt or quota limit (for example `agy` asks to trust each folder and read a worktree's `.git`), so `herdr agent wait` can return early. Check its pane with `herdr agent read` after starting it, whenever `wait` returns, and whenever it stays quiet too long. Accept a prompt only after verifying it is safe and matches the task, and report any other prompt to the user.
- Brief every worker with the lines below (replacing `<project>` with the working folder name), because a worker may never load this skill:

  > Start every message you send to another agent with `[from <your agent name>]`. When you finish, write your report to `~/.cache/agent-reports/<project>/<your agent name>-<YYYY-MM-DD_HHMM>.md` and send `[hand-in] <absolute path of the report>` to the agent that briefed you. Put first what needs the user, what you did in their name, and what contradicts an earlier report. For licences and terms, follow `references/licences.md` in the `machines` skill, and stop and report terms it does not list.
