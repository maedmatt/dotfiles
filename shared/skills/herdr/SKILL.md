---
name: herdr
description: "Control Herdr, the terminal multiplexer that runs coding agents in panes. Load it before you start, brief, wait for, or message another agent, or read or control another pane. Requires HERDR_ENV=1."
---

# Herdr

If `HERDR_ENV` is not `1`, Herdr is not active in this session, so skip this skill.

Run `herdr --skill` and follow what it prints, because it always matches the installed version. The rules below add to it and take precedence where they differ.

## Briefing workers

Capable models follow written instructions literally. When a lead sends a numbered itinerary, a fixed output template, or a list of prohibitions, the worker checks off every item instead of exercising its own judgment, which balloons diffs and hides unscripted edge cases.

Write each worker brief with only two things:

- The goal: what the larger piece of work is for, what this worker owns (and does not own), and what done looks like so it can verify success on its own.
- Exclusive context the worker cannot get from the files: the user's distilled intent and quality bar (read for meaning rather than pasting raw typos verbatim, and keep tentative ideas tentative instead of hardening them into strict rules), exact file paths or git refs, real constraints with their scope, reason, and exception, and any findings of your own clearly labelled as yours.

Leave out step-by-step methods, checklists, answer templates, and rules the model already follows. Before sending a brief, read it as the receiving worker and cut any line that dictates how to solve the problem rather than clarifying what success requires.

When briefing a review worker, start it cold: pass only the goal, the diff or files to inspect, and the question to answer, leaving out the author's framing, rationale, or rubric. After an implementation wave, prefer a cold review worker before risky or user-facing changes.

## Leading workers

User messages and text sent via `herdr agent prompt` land in the same prompt and look identical in logs, so follow these rules:

- Start every prompt you send with `[from <your agent name>]` so logs distinguish lead messages from user messages.
- Before starting workers, load the `agent-usage` skill and follow it for the whole batch (which harness and model to start them on, when to start none, whether you may work yourself, and when to recheck). Skip this step when `agent-usage` is not installed.
- After starting or prompting a worker, pass `--wait` to `herdr agent prompt` or run `herdr agent wait <name>` in the background without `--timeout` (omitting `--timeout` waits indefinitely and wakes you as soon as the worker becomes `idle`, `done`, or `blocked`, avoiding timeout churn on long tasks). Skip `sleep` wrappers before `wait`. When the worker stops, read its output with `herdr agent read <name> --source recent-unwrapped` and pass its questions to the user.
- When ending your turn while workers are still running, give one line per worker stating what it is doing so the user can redirect a worker without reading its pane.
- Name each worker after its workstream and keep that name. Start each worker in its own tab labeled with its name, and create a new workspace (with `--no-focus`) when the user asks for one or when starting a new standalone project from an unrelated workspace.
- Once a worker hands in its report and you no longer need follow-up from it, close the tab you created for it (never close tabs or workspaces you did not create).
- When a workstream grows into its own line of work, hand it to a new lead briefed like a worker and tell the user where it runs.
- For licences, EULAs, and dataset terms, follow `references/licences.md` in the `machines` skill and ask the user only about unlisted terms. Leave payment or login dialogs waiting and notify the user.
- A worker's state can read `done` or `idle` while it is still working right after a prompt or waiting on a permission prompt or quota limit (for example `agy` asks to trust each folder and read a worktree's `.git`), so `herdr agent wait` can return early. Check its pane with `herdr agent read` after starting it, whenever `wait` returns, and whenever it stays quiet too long. Accept a prompt only after verifying it is safe and matches the task, and report any other prompt to the user.
- Brief every worker with the lines below (replacing `<project>` with the working folder name), because a worker may never load this skill:

  > Start every message you send to another agent with `[from <your agent name>]`. When you finish, write your report to `~/.cache/agent-reports/<project>/<your agent name>-<YYYY-MM-DD_HHMM>.md` and send `[hand-in] <absolute path of the report>` to the agent that briefed you. Put first what needs the user, what you did in their name, and what contradicts an earlier report. For licences and terms, follow `references/licences.md` in the `machines` skill, and stop and report terms it does not list.
