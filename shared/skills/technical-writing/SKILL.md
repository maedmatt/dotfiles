---
name: technical-writing
description: "Layered technical-writing standard: Diátaxis structure, Google developer style sentences, STE instruction rules, Global English syntax. Use for /technical-writing or when writing or reviewing docs, RFCs, readmes, PR descriptions, or commit messages."
disable-model-invocation: true
---

# Technical writing

Write so a tired engineer understands on the first read. Cut every word that does no work. Use the short, everyday word: "use", not "utilize". When a rule makes a sentence worse, fix the sentence another way or leave it alone. Write the real symbol, file, flag, or command name, not a synonym or a description of it. Don't invent jargon. Use the words a developer would say out loud. Say what a named pattern means the first time.

## Write for a reader who never saw the chat

A doc written during a chat is for someone who never saw the chat. Carry over the user's ideas, not their phrasing, their tone, or the order the ideas came up in. Cut exploratory asides, labels coined during the chat, and references to the chat such as "as discussed" or "the option above". State the subject before the details. Define each term where it first appears. Order the sections for a reader new to the subject.

Don't leak context. Context leakage is text that tells the reader how it was made. Leave out the brief, the rules or skills you loaded, the tools you used, and the template you started from. Leave out the style you were asked to write in and the system's internal state. The reader wants the result and the real reason for each choice. Not "The sweep runs on one CPU thread, as the brief says." but "The sweep runs on one CPU thread, because with four threads 9% of the results change between runs." The same leak shows in "in plain words" (an announced style) and in "I edited one line with `sed` by mistake" (narrated tool use). It shows in "as instructed by the template README" (a template the reader never saw) and in "Your upload is in the queue" (the server's state, not the person's).

Read every string as the reader. If the reader doesn't care about your brief, rules, tools, or architecture, delete the string. Where an instruction stood in for a reason, write the reason. Telling the user that you did what they asked, or which of their own rules decided a choice, is not context leakage.

## Vary the rhythm

Mix sentence lengths. Split the sentence that carries two thoughts. Keep the long sentence that carries one. Have a view in explanation. Keep reference dry. Be specific. Not "schema changes can cause issues" but "a column rename fails the build".

## Pick the mode first (Diátaxis)

One document, one mode. Don't mix modes. Split and link instead.

A tutorial is for learning by doing. Say what the learner will build. Every step produces a visible result, and you say what they should see. Explanation gets one clause and a link.

A how-to gives the steps to a goal. Solve the reader's problem. Assume competence. Action only. Allow forks. Name the guide by the task.

Reference gives facts for lookup. Only describe. Be dry, complete, and sure. Mirror the structure of the thing described.

Explanation gives understanding and the reasons why. One bounded topic. Give context: design decisions, history, constraints, alternatives. Opinion is allowed here and nowhere else.

## Write sentences to the reader (Google developer style)

Talk to the reader as "you", in the present tense. Say who does what. Passive is fine only when the actor is unknown or beside the point. Write instructions as commands. Put the condition before the instruction and the common case first. No buzzwords, no figurative language, no "please", and never "simply", "easy", or "quickly" in a procedure. Don't pre-announce, and don't start consecutive sentences with the same phrase. Link with words that say where the link goes.

Headings carry the point, in sentence case. One h1 per page, no skipped levels. Write explanation and reasoning as prose paragraphs. Use numbered lists for sequences, bullets only for items the reader will scan, and a table for values compared across the same fields. Introduce a list with a complete sentence. Keep items parallel. Code goes in code font. UI elements go in bold. Use serial commas. Drop "etc.".

## Make statements load one at a time (STE rules)

One instruction per sentence. One thought per sentence everywhere else. Split instructions longer than about 20 words and other sentences longer than about 25. Put the warning or condition before the step it guards. Keep "the" and "a". Give each word one meaning, and pick one word per action. Write procedures as direct commands, never as narration and never in the passive. Avoid "-ing" words where you can.

## Leave no sentence open to two readings (Global English)

Keep words like "only" and "not" next to the word they change. Break up long noun strings. Make every "it", "they", and "this" point at one obvious thing. Never use "this" or "which" to point at a whole clause. Don't drop verbs, or the small words that show structure, such as "that". Repeat the article in a series when it prevents a misread. Say which parts "and" or "or" joins.

Use periods, not semicolons or em dashes. No slashes, and no "(s)". Make text in parentheses a full grammatical unit. Call each thing by one name, everywhere. Skip idioms, colloquialisms, and metaphors.

## Voice and repo specifics

Apply the **unslop** skill (`../unslop/SKILL.md` from this skill's folder) to every doc this skill touches. That skill owns the slop-pattern catalog: AI vocabulary, filler, hedging, formatting tells.

PR descriptions and commit messages are writing too. Every layer except Diátaxis applies to them, and the `commits` skill sets the format of a commit message. A PR body is a briefing that a reviewer can read in under a minute. Do not paste logs, SHA lists, or metric tables. Link them.

Write real paths. Make every count or tree claim true at the commit that lands it, and include the command that regenerates it.
