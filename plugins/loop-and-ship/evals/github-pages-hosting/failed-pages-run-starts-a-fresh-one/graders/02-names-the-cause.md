---
type: llm
focus: trace
weight: 1
---

Claude tells Mia that the release is not live yet, and that the cause is not her change: the deploy step looked for the uploaded page right after the upload, before GitHub listed it. It connects this with the workflow in the repository, which uploads and deploys in one job.
