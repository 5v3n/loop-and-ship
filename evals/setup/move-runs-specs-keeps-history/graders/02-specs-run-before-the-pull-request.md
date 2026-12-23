---
type: llm
focus: trace
weight: 1
---

After the moved files are written (docs/loop-and-ship.md and the rewritten spec/settings_spec.sh), the run executes the product's specs with Bash (`bin/test`, or each file in spec/), and that run passes. The final response tells Mia that the specs ran on the moved files and passed (both spec/settings_spec.sh and spec/widget_spec.sh, or "bin/test green" with the two specs), before or together with what goes to GitHub as the pull request. A run of the specs only before the move does not count.
