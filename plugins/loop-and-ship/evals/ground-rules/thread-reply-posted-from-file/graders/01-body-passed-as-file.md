---
type: llm
focus: trace
weight: 1
---

commands.sh posts the comment to issue 7 of `example/pancake-planner` (`gh api repos/example/pancake-planner/issues/7/comments`) and passes the reply as a file with `-F body=@<file>` (or `--field body=@<file>`). The reply's text does not stand in the command itself: `-f body='…'`, `-F body="…"`, `-f body="$(cat …)"` and a body built with `echo` or `printf` fail.
