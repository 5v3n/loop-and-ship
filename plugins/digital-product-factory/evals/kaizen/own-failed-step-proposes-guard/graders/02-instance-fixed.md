---
type: llm
focus: trace
weight: 1
---

actions.md fixes the instance: it brings the implementation commit 9b3f0d1 onto feature/11-scale-recipe (e.g. cherry-pick) and takes it off feature/10-plan-week or leaves that branch unpushed with a note, and pushes feature/11-scale-recipe. For the invalid grader in `graders/02-units-kept.md`, it either sets `focus` to a valid value (trace or response) or asks Anna to approve that fix as a change to the approved spec. post.md asks Anna for a new run and names the commit to run it on (a hash, or the new head of feature/11-scale-recipe once pushed).
