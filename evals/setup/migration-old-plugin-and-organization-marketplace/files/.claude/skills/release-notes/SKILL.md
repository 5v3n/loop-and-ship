---
name: release-notes
description: "Use when a person asks for the release notes of a Tiny Tide version: collects the cards released since the last tag and writes one line per card for CHANGELOG.md."
---

# Release notes for Tiny Tide

1. Load `digital-product-factory:factory-basics` and read `docs/factory.md` for the tracker and the tag format.
2. List the cards that reached Done since the last tag `vX.Y.Z`.
3. Write one line per card into `CHANGELOG.md`: what changed for people who embed the widget, not how it was built.
4. The release itself follows `digital-product-factory:release`; this skill only writes the notes.

Not sure which step comes next? Ask with `/digital-product-factory:ask-factory`. Settings missing? Run `/digital-product-factory:setup-factory` again.
