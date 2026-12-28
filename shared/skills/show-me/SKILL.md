---
name: show-me
description: "Explain a technical topic visually with concise diagrams, code-shape sketches, or focused HTML artifacts. Use when a visual layout, flow, or diff makes the explanation clearer than prose alone."
---

# Show me

Help the user understand the current topic visually. Skip the preamble, keep prose brief, and choose the smallest visual format that makes the key point obvious.

## Pick the right view

- **Pseudocode:** for algorithms, branching logic, or caching behavior.
- **Call tree or component tree:** for runtime control flow, module ownership, or UI state boundaries.
- **Shallow file tree:** for folder responsibilities or structural refactors (only the files that matter).
- **Mermaid diagram:** for multi-component interactions, sequences, state machines, or data flows.
- **Unified `diff`:** when the point is what changes inside an existing file layout, call tree, or logic block.
- **Focused HTML file:** when a UI layout, side-by-side comparison, or dynamic mechanism (such as a control loop or state transition) is clearer with interactive controls or lightweight animations than a static diagram. Use real labels and data, match the project's visual palette when relevant, and open it for the user (`open` on macOS, `xdg-open` on Linux).

## Guidance

Place each visual directly beside the short prose it supports. Show only the calls, files, states, and boundaries needed to answer the current question or resolve the open decision, and stop before overwhelming the reader.
