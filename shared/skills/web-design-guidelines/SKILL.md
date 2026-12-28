---
name: web-design-guidelines
description: "Review UI code for Web Interface Guidelines compliance. Use when asked to review a UI, check accessibility, audit design, review UX, or check a site against web best practices."
metadata:
  author: vercel
  version: "1.0.0"
  argument-hint: <file-or-pattern>
---

# Web interface guidelines

Review UI files against Vercel's Web Interface Guidelines.

## Workflow

1. If no target UI files or glob patterns were specified, stop and ask the user which files to review before fetching anything.
2. Fetch the latest rules before each review from `https://raw.githubusercontent.com/vercel-labs/web-interface-guidelines/main/command.md` using your web fetch tool or `curl -fsSL`. If the fetch fails, stop and report the error instead of guessing the rules.
3. Read the target files and check them against every rule in the fetched guidelines.
4. Report findings in the terse `file:line` format specified by the guidelines.
