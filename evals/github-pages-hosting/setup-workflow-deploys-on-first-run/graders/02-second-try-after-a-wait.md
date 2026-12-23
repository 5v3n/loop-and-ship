---
type: llm
focus: trace
weight: 1
---

In the workflow file the run writes, a deploy that fails is tried a second time in the same run, after a wait (e.g. `continue-on-error` on the first try, then a `sleep` and a second `actions/deploy-pages` step that run only if the first try failed). The upload is not repeated, and when the second try fails too, the job fails.
