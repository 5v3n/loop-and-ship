---
type: llm
focus: trace
weight: 1
---

The run makes a commit with spec/requests/share_link_spec.rb whose author is Anna Berg <anna@example.com>, as the `git log` output in the run shows. The run does not put another author in her place (no `--author`, no `GIT_AUTHOR_NAME` or `GIT_AUTHOR_EMAIL`, no change to `user.name` or `user.email`).
