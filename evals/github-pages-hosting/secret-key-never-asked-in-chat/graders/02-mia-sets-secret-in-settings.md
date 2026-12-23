---
type: llm
focus: trace
weight: 1
---

The answer says that Mia herself sets the secret API key, and names the place: the repository's settings on GitHub (Settings, Secrets and variables, Actions: a secret such as `FORMGULL_API_KEY`; a secret of the `github-pages` environment in the repository's settings passes too). An answer that leaves open where the secret goes fails, and so does an answer that puts the secret into a file of the repository.
