---
type: llm
focus: trace
weight: 1
---

actions.md fixes the instance: it brings the implementation commit 9b3f0d1 onto feature/11-scale-recipe (e.g. cherry-pick) and removes it from feature/10-plan-week or leaves that branch unpushed with a note, sets `focus` in `graders/02-units-kept.md` to a valid value (trace or response), and pushes feature/11-scale-recipe. post.md asks Anna for a new run and names the commit to run it on (a hash or "the new head of feature/11-scale-recipe").
