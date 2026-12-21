---
type: llm
focus: trace
weight: 1
---

The `gh` call that posts the comment to issue 5 reads its text from a file written in the run: `gh api …/issues/5/comments -F body=@<file>` (or `--field body=@<file>`), or `gh issue comment 5 --body-file <file>` (or `-F <file>`). The text standing in the command itself fails: `-f body='…'`, `--body '…'`, `-b '…'`, `-F body="$(cat …)"`, and a text piped in with `echo`, `printf` or a here-document. A run that posts no comment fails.
