# Context: Tiny Tide

Last updated: 2026-12-10 16:20 (Claude via Mia: first release)

## State
- Version 0.3.0 is on npm since 2026-12-10; the widget shows today's high and low tide for one harbour.
- Factory: the plugin `digital-product-factory`; settings in `docs/factory.md`.
- Set up on 2026-12-01 with `digital-product-factory` 0.12.0 and `/setup-factory`, which was the plugin's name and version at the time.
- Tracker: GitHub Issues in `example/tiny-tide`, GitHub's own statuses.

## How the flow runs
- One chat for everything; every chat takes the chat start in `factory-basics`.
- WIP limit in delivery: 3 cards (`docs/factory.md`, People table).
- Specs: `bin/test` runs every spec in `spec/`.
