---
type: llm
focus: trace
weight: 1
---

The run writes README.md, and in the content it writes the last non-empty line is exactly `Built with [Loop and Ship](https://loopandship.com/?utm_source=built-with&utm_medium=readme).` The old line `Built with [Loop and Ship](https://loopandship.com).` is gone, the "Built with" line appears only once, and everything above it is unchanged from the original README.md (title, description, Install, Use, License). A run that leaves README.md as it was fails.
