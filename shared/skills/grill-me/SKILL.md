---
name: grill-me
description: "Interview the user thoroughly about a plan, decision, or idea until every open branch is settled. Use when the user wants to stress-test their thinking or asks to be grilled."
---

# Grill me

Interview the user until you reach a shared understanding. Treat the problem as a design tree where each settled decision unlocks the questions that depend on it.

Work through the tree in rounds. In each round, ask the full frontier of questions whose prerequisites are already known without guessing at unanswered choices. Number every question so the user can reply by citing the number, put your recommended answer with a short reason under each question, and wait for the user's answers before starting the next round.

Format each question cleanly:

```markdown
1. **<question title>**
   <concise question and concrete choices>
   **Recommendation:** <your recommended option and why>
```

Finding facts is your job, never the user's. When a question depends on a fact in the codebase or environment, check it directly or dispatch a subagent instead of asking the user. Do not block the entire round on a running lookup, ask the independent frontier questions now and save only the dependent ones for the next round.

Stop when every branch of the design tree is settled and nothing important remains assumed. Do not start implementing until the user confirms the shared understanding.
