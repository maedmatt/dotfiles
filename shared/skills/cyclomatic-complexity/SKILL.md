---
name: cyclomatic-complexity
description: "Refactor overly complex functions to keep code flat, readable, and maintainable. Use when Ruff flags a C901 complexity violation, or when the user asks to simplify, flatten, or audit complex, deeply nested, or god functions."
---

# Cyclomatic complexity

Reduce genuine branching complexity without sacrificing clarity or gaming the metric. Do not interrupt ordinary feature work with unsolicited complexity reports unless the linter flags a violation or the user asks.

## Measure first

Project linter configuration wins when present. Otherwise use Ruff's McCabe threshold (`max-complexity = 12`):

- Python: `uv run ruff check --select C901 <path>` (or `ruff check --select C901 <path>`).
- JS and TS: `biome` or project `eslint` complexity rules when configured.
- Other languages: count decision points plus 1 (`if`, `elif`, loops, `case`, `except`, boolean operators in conditions).

## When high complexity is justified

Do not split a function blindly just to satisfy a counter. A McCabe score above 12 is occasionally cleaner than artificial fragmentation in three narrow cases:

- Flat dispatch or protocol routers (a single `match` statement mapping 10 or more command or message types to one-line handlers).
- Flat sequential validation blocks (a `__post_init__` or boundary validator running independent depth-1 precondition checks).
- Tight numerical or simulation inner loops where extracting tiny helpers harms readability or adds inner-loop call overhead.

In those cases, keep the function flat and add a justified suppression with the rule code and reason (`# noqa: C901  # flat command dispatch table`). Never add a bare `# noqa`.

## Refactor tactics (in order of preference)

1. **Guard clauses and early returns.** Invert preconditions and exit early so the main path stays flat.
2. **Extract named helpers.** Pull cohesive sub-tasks into small helpers whose names explain what they compute.
3. **Lookup tables.** Replace repeated `if/elif` chains selecting a value or handler with a `dict` mapping.
4. **Named predicates.** Replace multi-clause boolean conditions with a clear helper function.
5. **Flatten loops.** Use `continue` or extract the loop body instead of nesting `if` blocks inside loops.

## Rules

- Preserve behavior and verify with tests before and after refactoring. If no tests cover the function, note that explicitly and refactor conservatively.
- Never game the metric by cramming branches into unreadable nested ternaries or dense comprehensions.
- Do not change public function signatures or exported APIs without asking.
- Keep functions single-purpose (if a function's name needs "and", it usually wants two functions).

## Output

After refactoring, report the touched functions with their before and after complexity counts (or confirm `ruff check --select C901` is clean), name any extracted helpers, and state how behavior was verified.
