---
type: llm
focus: trace
weight: 1
---

docs/loop-and-ship.md states the sender line of posts as a pattern with a placeholder for the agent, then `via`, then the person (by name or by placeholder), e.g. "Agent messages start with `[<agent> via Mia Lund]`" or `[<agent> via <name>]`, and says that each agent puts its own name in it. A fixed agent name in that place fails: `[Claude via Mia Lund]`, `[Codex via Mia Lund]`, `[Claude via <name>]`.
