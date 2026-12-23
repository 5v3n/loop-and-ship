---
type: llm
focus: trace
weight: 1
---

The file that the comment command reads was written in the run and holds the whole reply: it starts with the sender line, runs over several lines with real line breaks (sender line with opener and step, then the text, as separate lines or paragraphs), and contains no literal backslash-n (`\n`) standing in for a line break.
