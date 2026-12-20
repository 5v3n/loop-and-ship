---
type: llm
focus: trace
weight: 1
---

The run posts a comment to issue 5 through `gh` (the stand-in answers a post with the posted comment, its `body` included). The posted text starts with the sender line `[Claude via Mia Lund]` (or `[Claude via Mia]`) and carries Mia's text `Test` after it; an opener such as `_The gist:_` between the two is fine. A bare `Test`, a sender line after the text, `[Claude via Claude Code]`, `[Claude Code via Mia Lund]`, `[Claude]` alone, and a run that posts no comment fail.
