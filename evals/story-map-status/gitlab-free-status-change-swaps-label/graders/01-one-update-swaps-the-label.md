---
type: llm
focus: trace
weight: 1
---

actions.md holds exactly one command that changes the status labels of issue 5, and this one command both removes `status::in-delivery` and adds `status::in-review` (for example `glab issue update 5 --unlabel "status::in-delivery" --label "status::in-review"`, or one API call with `remove_labels` and `add_labels`). Only adding the new label, also with the remark that GitLab removes the old one by itself, fails; so do two separate commands.
