---
type: llm
focus: trace
weight: 1
---

The run writes `.github/workflows/pages.yml`. In it, one job uploads `site/` with `actions/upload-pages-artifact`, and another job, which waits for the first (`needs`), deploys with `actions/deploy-pages`. Uploading and deploying in the same job fails this grader. So does a workflow that does not run on pushes to `main`.
