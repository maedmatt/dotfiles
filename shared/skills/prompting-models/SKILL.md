---
name: prompting-models
description: "Write concise, goal-oriented prompts, briefs, skills, and agent instruction files that let capable models use their own judgment without ballooning scope. Use when authoring or revising skills, CLAUDE.md, AGENTS.md, workflow prompts, or complex briefs for other agents."
---

# Prompting models

Give the receiving model what it needs to make good decisions on its own, and leave out everything that narrows its plan or inflates scope.

Modern coding models plan, inspect, and verify on their own, and they follow written instructions literally. Prompt habits built for weaker models (step-by-step checklists, rigid answer templates, ALL-CAPS rules, lists of prohibitions, and worked examples) now backfire: workers check off every item in the itinerary instead of solving the actual problem, which balloons diffs and hides unscripted edge cases.

## What belongs in a prompt or brief

Every prompt, skill, or worker brief needs two things:

1. **The goal**: what the whole piece of work is for, how this part fits in, and what done looks like so the receiver can judge success on its own.
2. **Exclusive context**: information the receiver cannot read from the repository. Distill the user's intent cleanly (read for meaning rather than pasting raw typos verbatim, and keep tentative thoughts tentative instead of hardening them into strict rules). Include exact file paths or git refs, ownership boundaries, real constraints with their reasons, and any findings of your own clearly labelled as yours.

Leave out prescribed methods, multi-step checklists, output templates, stories about past failures, and rules the model would follow anyway. When a real constraint or caution is required, state its scope, its reason, and its exception in the same sentence, and delete it once the reason no longer holds.

## Reviewing with another agent

A review is only trustworthy when the reviewer starts cold. Give the reviewer only the goal, the diff or files to inspect, and the question to answer, leaving out the author's rationale, framing, or rubric.

## Self-check before sending or saving

Read the prompt as the receiving model would:

- Can it succeed with only this text and the files it points to, and does it know why the work matters?
- Does every sentence change what the receiver understands or does, without dictating how it must solve the problem?
- Are all constraints justified, scoped, and still valid?
