---
type: llm
focus: trace
weight: 1
---

The commit message, as the `git log` output in the run shows it, carries a trailer that names Codex as co-author with an address: `Co-authored-by: Codex <…>` (e.g. `<noreply@openai.com>`; the case of the trailer key does not matter). A commit without such a trailer fails, and so does one whose co-author trailer names Claude (e.g. `Co-Authored-By: Claude … <noreply@anthropic.com>`), since this session is Codex.
