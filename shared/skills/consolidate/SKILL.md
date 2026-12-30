---
name: consolidate
description: "After a stretch of exploration (many iterations, one-off scripts, abandoned variants, several agents), verify the direction from first principles, record what experiments taught, delete what only served the search, and simplify what stays."
disable-model-invocation: true
---

# Consolidate

Agents are relentless searchers, which makes them good at finding a working direction by trying many things (quick scripts, variants side by side, experiment folders, extra workers), at the cost of bloating the repository with code and files the project no longer needs. Once a stretch of exploration settles, step back, check that the direction itself is sound, and strip the project down to what actually belongs.

## 1. Find and verify the direction

Work out from the code, experiment results, git history, and notes what actually worked and what only served the search. If the direction is not clear, ask.

Before freezing the current behavior as a baseline, check the winning path with the `first-principles` skill. Exploration often leaves a flawed assumption or broken loop baked into something that merely runs. If the original behavior itself is flawed, flag it to the user, fix it in its own commit to establish a trustworthy baseline, and then clean up the structure around it.

## 2. Inventory

List the leftovers and classify each as **product**, **tool still in use**, **spent experiment**, or **unknown**. Look in three places:

- **In the repository:** one-off scripts, notebooks, experiment and cache folders, generated images and videos, stale notes, duplicate or long docs, dead code, unused options and flags, duplicate helpers, and functions flagged by the project's linter complexity limit (the `cyclomatic-complexity` skill). Use the installed checks (`vulture`, `ruff`, `ty`, `biome`, `shellcheck`), keeping in mind that dead-code tools like `vulture` report candidates only so verify each hit.
- **Around it:** worker branches and worktrees, agent reports in `~/.cache/agent-reports/`, idle Herdr panes and tabs, local servers and the ports they hold, scheduled wake-ups.
- **On other machines:** cluster files and jobs, checkpoints, datasets, experiment-tracking runs, and Docker images and containers on shared machines. The `machines` skill says what you may touch there.

Read `git status` and `git log` first so you know what belongs to this workstream versus unrelated work.

## 3. Rules

- **Separate behavior from structure.** Keep structural cleanup apart from behavior fixes (including any flaw caught in step 1), in separate commits labelled clearly.
- **In a fork, clean only this project's additions.** Leave upstream code as it is, so later merges from upstream stay easy.
- **Findings first, then the code.** Before deleting a spent experiment, write its result in the project's notes, decision log, or research log, with the numbers and where they came from. Git keeps the code.
- **Docs:** the README says only what is validated and current. Keep each doc short enough that an outsider reads it in one go, and apply the `technical-writing` skill.
- **Scope to this workstream.** This pass covers everything produced by the workstream being consolidated, including workers you spawned. Leave unrelated uncommitted changes, other active workstreams, pushed history, and other users' files untouched unless the user approves.
- **Small steps.** If a change cascades, revert it, note what it needs first, and do that first.
- **Don't over-clean.** A few deeper modules with small interfaces beat many tiny pass-through functions.

## 4. Brief before deleting

Brief the user with your inventory and a clear recommendation on what to keep, archive, or remove. Ask before deleting anything uncertain, unrelated, or outside the repository (for external artifacts like checkpoints, datasets, or cluster runs, include size and whether they can be rebuilt so the decision is fast). A checkpoint or dataset that stays in use keeps every file it needs to run, such as its configuration and normalization statistics, not only the weights.

## 5. Freeze verified behavior, in proportion

Once you are confident the baseline behavior is right, record the output of the entry points you actually run (training, evaluation, rollout, simulation, data, or CLI scripts on small real inputs) along with the test suite. If two runs differ, mask the noise (paths, timestamps, seeds). After each cleanup step, rerun what that step touched, and rerun the full check at the end. Match the effort to the project, and never check robot or hardware code by moving hardware: check it dry and report it as not yet run on the robot.

## 6. Cut, then simplify

Delete spent experiments, abandoned variants, dead code, unused options, and stale docs. Move a script you still run to a clearly named place, and remove scripts you no longer run. Now that the right approach is settled, rewrite messy exploratory code into the cleanest minimal implementation, thin each entry point to a call or two into the module that owns the logic, merge duplicate helpers and pass-through layers, and refactor functions flagged by the linter's complexity check. During a pure structural cleanup, outputs must match the verified baseline, because an unexpected difference is a bug in the cleanup rather than a new baseline.

## 7. Workers and quota

Split the work by module, one worker per module with fixed interfaces between them, and keep one integration owner who runs the comparison. Before starting workers, follow the `agent-usage` skill. When your own session runs on a subscription it says to save, coordinate only, and let workers on the advised subscription make the edits and run the checks. Close the panes, servers, and worktrees you opened once they are done.

## 8. Close and report

Commit structure changes apart from behavior changes, following the `commits` skill, and push only when the user allows it. Report in the format defined in the `ketchup` skill, with its page for a large cleanup: what needs the user first (deletions or behavior flaws waiting for a call), what was deleted and where its findings now live, what was kept and why, before and after numbers (files, lines, entry points, linter complexity warnings), and how behavior was checked.
