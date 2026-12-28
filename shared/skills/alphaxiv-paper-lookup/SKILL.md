---
name: alphaxiv-paper-lookup
description: "Look up any arXiv paper on alphaxiv.org to get a structured markdown overview instead of parsing a raw PDF. Use when the user shares an arXiv or alphaXiv URL, cites a paper ID, or asks to summarize or analyze a paper."
---

# alphaXiv paper lookup

Fetch a structured markdown overview of any arXiv paper from `alphaxiv.org` with no authentication required. If the user's message does not contain an arXiv URL, alphaXiv URL, or paper ID, ask for one before running any request.

## Step 1: extract the paper ID

Parse the arXiv ID from the URL or string (for example `2401.12345` or `2401.12345v2` from `arxiv.org/abs/...`, `arxiv.org/pdf/...`, or `alphaxiv.org/overview/...`).

## Step 2: fetch the structured overview

```bash
curl -fsSL "https://www.alphaxiv.org/overview/{PAPER_ID}.md"
```

This endpoint returns a structured markdown analysis of the paper. If `curl` fails with 404, the overview has not been generated for that paper yet.

## Step 3: fetch full paper text only as a fallback

If the overview misses a specific equation, table, or section (or returns 404), fetch the full extracted paper markdown:

```bash
curl -fsSL "https://www.alphaxiv.org/abs/{PAPER_ID}.md"
```

If this endpoint also returns 404, fall back to the PDF at `https://arxiv.org/pdf/{PAPER_ID}`.
