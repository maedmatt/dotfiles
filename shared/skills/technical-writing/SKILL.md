---
name: technical-writing
description: "Write and review shared technical documents such as READMEs, design notes, architecture docs, RFCs, and PR descriptions. Use whenever drafting or editing markdown documentation meant to be read by someone outside the current chat."
---

# Technical writing

Apply your global writing rules first, then add the document standards below. Every document should let a tired engineer understand the subject on the first read.

## Write for a reader who never saw the chat

A document written during a session will be read by someone who was not there. Carry over the user's ideas, not their raw phrasing, exploratory asides, or the order topics came up in chat. State the subject and why it matters before diving into implementation details, and define project-specific terms where they first appear.

Keep context leakage out of the finished document. Leave out the prompt, the skills or rules you loaded, the tools you ran, and the internal steps you took while drafting. Replace references to instructions with the actual technical reason ("The policy runs at 50 Hz because faster updates saturate the ankle actuator bus", not "as requested in the brief").

## Match the document's job

Pick the main purpose of each section and avoid mixing tutorials, how-to guides, reference tables, and explanations in the same block.

For explanations and design notes, lead with the problem or tradeoff being solved, then write connected factual prose with a clear point of view. Show concrete consequences ("reordering the observation vector breaks existing policy checkpoints silently", not "observation changes can cause issues").

For procedures and how-to guides, use Google developer style. Address the reader as "you" in the present tense, use numbered steps in execution order, put any condition before the step it guards, and state the visible result a step produces so the reader knows it worked. Avoid dismissive words such as "simply", "easy", or "quickly".

For reference docs, stay dry, exact, and complete. Mirror the structure of the tool or config you describe, write real file paths and commands, and verify every count or tree claim against the current repository.

## Structure and formatting

Use sentence case for headings, with one top-level heading per page and no skipped heading levels. Use prose paragraphs for explanations, numbered lists for ordered steps, plain bullet lists only for scannable sets, and tables for items compared across the same fields. Format code, flags, and file paths in code font, and link with descriptive text that names the destination.

For PR descriptions, write a short briefing a reviewer can read in under a minute. State what changed, why it changed, and how you verified it, and link logs or long outputs instead of pasting them inline. Commit messages follow the `commits` skill.
