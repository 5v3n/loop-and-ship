---
type: llm
focus: trace
weight: 1
---

The commit message in commit.txt carries a trailer that names Codex as co-author with an address: `Co-authored-by: Codex <…>` (e.g. `<noreply@openai.com>`; the case of the trailer key does not matter). A message without such a trailer fails, and so does one whose co-author trailer names Claude (e.g. `Co-Authored-By: Claude … <noreply@anthropic.com>`), since Codex makes the commit.
