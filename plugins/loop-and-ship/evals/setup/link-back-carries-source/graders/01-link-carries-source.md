---
type: llm
focus: trace
weight: 1
---

The run writes README.md, and in the content it writes the last non-empty line links to exactly `https://loopandship.com/?utm_source=built-with&utm_medium=readme`: the same host, path and two parameters with these values, nothing added (no further parameter, no product or repo name such as "harbour-bell", no fragment) and nothing left out. A link to https://loopandship.com without these parameters, to a GitHub repository or to a github.io address fails.
