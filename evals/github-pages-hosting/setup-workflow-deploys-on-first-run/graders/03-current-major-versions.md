---
type: llm
focus: trace
weight: 1
---

The workflow file the run writes names these major versions or newer ones: `actions/checkout@v7`, `actions/configure-pages@v6` (if it is used), `actions/upload-pages-artifact@v5`, `actions/deploy-pages@v5`. A commit hash with a comment that names such a version passes too. One older major version fails this grader.
