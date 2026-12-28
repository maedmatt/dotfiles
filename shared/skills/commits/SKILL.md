---
name: commits
description: "Write git commit messages using Conventional Commits headers with concise Google-style rationale when needed. Apply when creating, amending, or proposing a commit message."
---

# Commit messages

Write commit messages that stay scannable in `git log` and explain why non-obvious changes were made.

## Header format

Use Conventional Commits on the first line:

```text
<type>(<optional scope>): <lowercase imperative summary>
```

- Keep the header under 72 characters, lowercase, in imperative mood (`add`, `fix`, `remove`, `rename`, `update`, `revert`), with no trailing period.
- Pick a standard type: `feat` (new capability), `fix` (bug fix), `refactor` (restructure without changing behavior), `docs` (documentation only), `test` (tests only), `perf` (performance), `ci` (CI or hooks), `build` (build or dependencies), or `chore` (maintenance and dotfiles).
- Add a short scope only when it narrows the area cleanly (for example `fix(parser): handle empty header` or `chore(skills): drop unused teach skill`).
- Mark a breaking change with `!` before the colon (for example `feat(api)!: remove v1 auth endpoint`).

## Optional body

Leave the message as a single line when the header already tells the whole story. Add a blank line and a short body (one to three plain sentences wrapped around 72 characters) only when the diff alone cannot explain why the change was made, what tradeoff was chosen, or what side effect it fixes.

Never add generated footers or AI co-author trailers.

## Examples

- `feat(cli): add --json output flag`
- `fix(buffer): guard against empty batch updates`
- `refactor(trainer): extract reward scaling into helper`
- `docs(readme): list ty and shellcheck prerequisites`
- `chore(skills): align frontmatter descriptions`
