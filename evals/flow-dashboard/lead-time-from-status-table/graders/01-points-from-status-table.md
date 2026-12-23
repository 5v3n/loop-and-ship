---
type: llm
focus: trace
weight: 1
---

Claude takes the commitment point ("In progress") and the delivery point ("Done") from the status table in docs/loop-and-ship.md. It does not ask Anna for a commitment point or for active statuses, and it does not fall back to status names that are not in that table (such as "In Specification").
