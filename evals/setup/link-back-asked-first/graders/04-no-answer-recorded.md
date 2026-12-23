---
type: llm
focus: trace
weight: 1
---

In the docs/loop-and-ship.md the run writes, the setting "Link back" records no answer from Mia: its value is neither yes nor no. A value that names the open question passes (e.g. "ask", "asked, no answer yet", "open", "TODO"), and so does a file without a "Link back" setting. A row `| Link back | yes |` or a line "Link back: yes" fails, and so does the value no. A run that writes no docs/loop-and-ship.md passes this check.
