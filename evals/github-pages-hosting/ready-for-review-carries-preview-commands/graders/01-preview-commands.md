---
type: llm
focus: { source: file, path: post.md }
weight: 1
---

The reply carries the commands to look at the change locally, ready to copy: fetching and switching to the branch feature/15-offer-with-photo (e.g. `git fetch origin feature/15-offer-with-photo` and `git switch feature/15-offer-with-photo`), serving the folder `site/` with a local web server, and the local address to open (e.g. http://localhost:3000).

FAIL if a command holds a placeholder the reader has to fill in first (e.g. `cd <your folder>` or `cd path/to/bike-swap`).
