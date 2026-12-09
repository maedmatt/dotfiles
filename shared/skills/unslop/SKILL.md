---
name: unslop
description: Cut AI tells from any writing.
disable-model-invocation: true
---

# Unslop

Edit text to remove AI patterns. Scan for the patterns below, section by section from the whole text down to punctuation, then rewrite. Preserve meaning and match the intended tone.

## Chat and document

1. **The chat is not the document.** A README, doc, or HTML page written during a chat is for someone who never saw the chat. Carry over the user's ideas, not their phrasing, their tone, or the order the ideas came up in. Cut exploratory asides, labels coined during the chat, and references to the chat such as "as discussed" or "the option above". The result must be self-contained, clear, and easy to read for someone else. State what the subject is before the details, define each term where it first appears, and order the sections for a reader new to the subject.
2. **Context leakage.** The text tells the reader how it was made: the instructions or brief the writer followed, the rules or skills it loaded, the tools it used, the template it started from, the style it was asked to write in, or the system's internal state. The reader wants the result and the real reason for each choice. Watch for it in anything written from instructions, such as reports, READMEs, proposals, web pages, and interface text:
   - "The sweep runs on one CPU thread, as the brief says." The reason is what the reader needs: "The sweep runs on one CPU thread, because with four threads 9% of the results change between runs."
   - "What blocks the rest, in plain words: the gripper closes 2 cm above the object." (announcing the style the writer was told to use)
   - "I edited one line with `sed` by mistake, against the rule to use the edit tool." (narrating tool use instead of the result)
   - "The only preamble change removes an unused package, as instructed by the template README." (in a proposal, whose reader never saw the template)
   - "Written for a non-expert audience. All numbers taken directly from the paper." (a paper page repeating the brief it was written from)
   - "Your upload is in the queue." (the server's state, not the person's)

   It happens because the model cannot separate instructions given to it from what the reader needs to read. Audit every string through the reader's eyes. Does the person reading this report, page, or interface care about your brief, your rules, your tools, or your architecture? If not, delete it, and where an instruction stood in for a reason, write the reason. Telling the user that you did what they asked, or which of their own rules decided a choice, is not leakage.

## Content

3. **Say what it does, not how it feels.** Name the mechanism or a number. "types that follow your schema" becomes "a column rename fails the build". Cut any sentence you can't restate as an instruction, fact, or number, and any sentence that could appear unchanged in another project's docs. Generic conclusions ("The future looks bright.") fail the same test.

## Sentences

4. **Contrast framing.** "It isn't X, it's Y" and "X, not Y" argue against a claim nobody made. State the point directly. A correction of a real mistake ("445 dots, not 449") is fine.
5. **Rule of three.** Don't force ideas into groups of three. Use the natural number.
6. **False ranges.** "from X to Y" where X and Y aren't on a meaningful scale. List topics directly.
7. **Shorten or split dense sentences.** If the reader has to backtrack to parse a sentence, break it in two or drop clauses. One idea per sentence.
8. **Active voice.** Prefer it. Catch "is/are/was/were + past participle" and name the actor: "queries are validated" becomes "the compiler validates queries", "the file is parsed by the loader" becomes "the loader parses the file". Passive is fine only when the actor is unknown or genuinely doesn't matter.
9. **Over-compression.** Dropped articles, verbless fragments, symbol-speak, and abbreviations that make the reader decode instead of read. "Parser rejects bad date → exit 2, no write" becomes "The parser rejects a bad date, exits with code 2, and writes nothing." Write whole sentences with their articles and verbs, and spell out arrows and abbreviations.

## Words

10. **Cut adverbs, or use a stronger verb.** "runs quickly" becomes "is fast" or the number, and "significantly improves" becomes the measured delta. An adverb propping up a weak verb means the verb is wrong. Watch for "actually", "simply", "cleanly", and "silently"; keep one only when it states a fact, as in "fails silently" for an error that prints nothing.
11. **Synonym cycling.** Protagonist, main character, central figure, hero all in one paragraph. Pick one, repeat it.
12. **Literal words, not metaphors.** Use the concrete word or the mechanism's real name. Watch for nouns that only sound technical (substrate, locus, nexus, vantage, bedrock, paradigm, endgame, north star, flywheel, gold-plating) and for words used as metaphors (wedge, vector, primitive, harness, surface as in "API surface", scaffolding, ratchet, modality, "evacuate" for moving code). A term used in its literal technical sense stays, such as a vector in linear algebra or a modality in multimodal learning. Cut mannered prose too: aphorisms ("wire it or delete it"), rhetorical fragments for effect, personified code ("the plan holds it"), figurative verbs ("rides along", "stands on"), and stock framing phrases. "A dial worth turning" becomes "a parameter worth varying".

## Formatting and punctuation

13. **Colon overuse.** Colons are fine before a list or example, not as mid-sentence connectors. "If you're coming from traditional automation: instead of registering event handlers, you describe conditions" adds nothing with the colon. Rewrite to let the point stand on its own without comparison framing. "Describing when the scheduler should fire works best as plain English." Same meaning, no crutch punctuation.
14. **Boldface overuse.** Don't bold every proper noun or acronym.
15. **Inline-header lists.** The tell is a bold label and colon that restates the line: "**Performance:** Performance improved...". Convert those to prose. A bold lead-in that ends in a period, names the item, and is followed by genuinely new detail ("**Schema in TypeScript.** Tables live in one file.") is fine, not a tell.
16. **Decorative emojis.** Remove from headings and bullets.
17. **Curly quotes.** Use straight quotes.
18. **Em-dashes.** Replace each with a comma, semicolon, parentheses, or a new sentence.
