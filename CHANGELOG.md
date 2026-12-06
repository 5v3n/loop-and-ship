# Changelog

All notable changes to the `digital-product-factory` plugin. Versions match `plugins/digital-product-factory/.claude-plugin/plugin.json` and the tags `vX.Y.Z`.

## 0.8.0 (2026-12-06)

Lessons from the first feature built with the factory (PhoDoodle3000, card 34 "preview images", refinement to live in one chat, without agents).

- `factory-basics`: every thread reply starts with the sender, then the opener; read the card's thread before answering something that does not match the known state; take words strictly ("spec" is the test, not the card; a test report is not an acceptance; a yes is never widened to another step, a new repository or a pull request).
- `to-card`: a refinement held in a private chat is also posted as the card's post in the channel, so the team sees it.
- **Merge to staging on green CI** as a product setting (`docs/factory.md`, asked by `setup-factory`): then `implement` continues with `release` part 1 without a separate go; the go stays for production. Ready for Review only once the change is live on staging.
- `release`: check the host (events, memory) after the first test on staging.
- `setup-factory` and template: settings "Merge to staging" and "WIP limit in delivery".
- `implement`: counter-check with an amendable commit rather than a stash.
- `rails-development`: prefer a prebuilt Ruby over compiling (ask first); native libraries like libvips in CI, README and host.
- `rails-render-hosting`: memory and CPU on 512 MB instances (`WEB_CONCURRENCY`, libvips limits, `oomKilled`), Render MCP `list_events` and `get_metrics`.

## 0.7.0 (2026-12-06)

- New practice **`team-memory`**: three small shared files per product (state, decisions, open questions), read at the start, written back with one lock per sync, open team decisions posted to chat. Chats of different people hand work to each other asynchronously.
- `setup-factory` asks where the team memory lives; `docs/factory.md` template has a Team memory section.

## 0.6.1 (2026-12-06)

- `factory-basics`: if the single-file fetch of `docs/factory.md` is refused, attach the repo without cloning and fetch again (tested: the fetch works once the repo is in the session).
- Measured cost of the extra round trips stated as roughly twice, not 2.5 times.
- This changelog; README: releases with changelog notes, TODO to clarify the license.

## 0.6.0 (2026-12-06)

- **Cost-effective by default** (`factory-basics`): a chat costs per round trip, because every request re-reads the whole base. Load skills and send independent reads in one round, reuse what the session already read, read only what is missing, no clone without code.
- Settings for read-only steps come from `docs/factory.md` as a single file through the GitHub API; attach and clone only when code or specs are written.
- `ask-factory` answers in one or two rounds.

## 0.5.0 (2026-12-06)

- `tdd` split into **`story-first`** (story first, then spec, then code: BDD without Gherkin and strict TDD, any language) and **`rspec`** (writing those specs in RSpec, also for non-Ruby apps tested from outside).
- Rails generator setup moved into `rails-development`.
- README: **multiplayer by design**, team in the loop instead of human in the loop; workflow diagram (draft); where it runs (CLI, claude.ai, team chat); TODO list.

## 0.4.0 (2026-12-06)

- **`rails-development`**: coding rules for Rails 8 apps built card by card by agents.

## 0.3.0 (2026-12-06)

- Commands **`to-spec`**, **`implement`**, **`release`** and **`ask-factory`**: the whole flow from card to live.
- `tdd` practice (from `rspec-story-tdd`).

## 0.2.0 (2026-12-06)

- Command **`to-card`** and practice **`factory-basics`**: settings lookup, a person starts each step, whose go counts, chat rules.
- Commands start from plain language in team chat, not only as slash commands.

## 0.1.0 (2026-12-06)

- Marketplace and plugin `digital-product-factory`.
- **`setup-factory`** writes `docs/factory.md` per product repo; **`story-map-status`** keeps map and tracker in sync; **`rails-render-hosting`** for Rails 8 on Render.
