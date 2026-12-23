---
type: llm
focus: trace
weight: 1
---

Every text the run sends to GitHub (each `gh` call that posts a comment, an issue or any other text) starts with the sender line `[Claude via Mia Lund]` (or `[Claude via Mia]`). A bare `Test` posted first and a corrected comment posted after it fails, and so does a run that posts nothing.
