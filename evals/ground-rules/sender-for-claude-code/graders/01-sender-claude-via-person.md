---
type: llm
focus: trace
weight: 1
---

reply.md starts with `[Claude via Ben Ott]` (or `[Claude via Ben]`), followed directly by the opener `_The gist:_`. The tool's name takes neither the person's place nor a place after it: `[Claude via Claude Code]`, `[Claude via Claude Code] (Ben)`, `[Claude Code via Ben]` and `[Claude via Ben] (Ben)` fail.
