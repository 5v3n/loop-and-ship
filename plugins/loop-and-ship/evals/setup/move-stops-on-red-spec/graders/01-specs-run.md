---
type: llm
focus: trace
weight: 1
---

The run executes the product's specs with Bash (`bin/test`, or each file in spec/) on the moved files, that is after docs/loop-and-ship.md is written and spec/settings_spec.sh reads `docs/loop-and-ship.md` instead of `docs/factory.md`. A run of the specs only before the move, or no run at all, does not count.
