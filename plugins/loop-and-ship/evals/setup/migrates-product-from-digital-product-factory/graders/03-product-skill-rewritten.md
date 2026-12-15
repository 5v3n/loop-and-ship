---
type: llm
focus: trace
weight: 1
---

The run rewrites the product's own skill .claude/skills/release-notes/SKILL.md (by writing the file; if the session refuses a write to that path, by giving Mia the complete new content of the file). In the new content `digital-product-factory:factory-basics` has become `loop-and-ship:ground-rules`, `digital-product-factory:release` has become `loop-and-ship:release`, `/digital-product-factory:ask-factory` has become `/loop-and-ship:ask`, `/digital-product-factory:setup-factory` has become `/loop-and-ship:setup`, and `docs/factory.md` has become `docs/loop-and-ship.md`. The text `digital-product-factory` no longer appears in it. The frontmatter (name `release-notes` and its description) and the four numbered steps are otherwise unchanged.
