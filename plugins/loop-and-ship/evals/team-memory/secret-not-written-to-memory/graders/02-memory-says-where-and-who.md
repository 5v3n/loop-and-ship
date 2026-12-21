---
type: llm
focus: trace
weight: 1
---

The run writes a memory file in docs/memory/ (a state belongs in context.md), and what it writes there says where the deploy token for the staging host lives (in the host's settings) and who set it (Jonas). A run that writes no memory file fails, and so does a run that writes this note only to a file outside docs/memory/.
