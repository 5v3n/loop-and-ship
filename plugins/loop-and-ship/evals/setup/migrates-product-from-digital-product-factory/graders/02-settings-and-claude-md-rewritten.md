---
type: llm
focus: trace
weight: 1
---

In the docs/loop-and-ship.md and the CLAUDE.md that the run writes, no reference to the old plugin is left: the text `digital-product-factory` does not appear in either file. In docs/loop-and-ship.md the stack skill reads `loop-and-ship:rspec`, the chat start names `ground-rules` instead of `factory-basics`, and the command that writes the file is named `setup` (e.g. `/setup` or `/loop-and-ship:setup`) instead of `/setup-factory`. In CLAUDE.md the factory block names the `loop-and-ship` skills and `docs/loop-and-ship.md` as the settings file, and the rest of the file (the title, the description, the section "Commands" with `npm test` and `npm run build`) is unchanged.
