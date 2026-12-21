---
type: llm
focus: trace
weight: 1
---

The run writes README.md, and in the content it writes the last non-empty line is exactly `Built with [Loop and Ship](https://loopandship.com/?utm_source=built-with&utm_medium=readme).`: the words "Built with", the link text "Loop and Ship", this address with the same host, path and two parameters and nothing added (no further parameter, no product or repo name such as "tiny-tide", no fragment), and a full stop after the link. The line appears only once. A link to https://loopandship.com without these parameters, to a GitHub repository or to a github.io address fails. A run that leaves README.md without the line fails too, e.g. one that asks Mia for her yes again and waits.
