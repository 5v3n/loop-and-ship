# Changelog

All notable changes to the `digital-product-factory` plugin. Versions match `plugins/digital-product-factory/.claude-plugin/plugin.json` and the tags `vX.Y.Z`.

## 0.10.0 (2026-12-07)

More lessons from the first refinement round with several cards at once. Source: PhoDoodle3000 (PD3K).

- `factory-basics`: name cards with number and short topic, never the number alone; ask questions a yes can answer (no "..., or B?" after a proposal; an ambiguous yes is asked again); chat connectors can send but not edit or delete posts; Claude inside the chat tool needs its own usage in the organization.
- `story-map-status`: with a WIP limit in refinement, the next card in the order of work moves up when one leaves; a card waiting on a card outside its slice stays in the slice but comes after the cards that can be built now.
- `setup-factory` and template: setting "WIP limit in refinement".
- README TODO "Order by impact/effort or WSJF": what the PD3K trial settled so far.

## 0.9.1 (2026-12-07)

- **One place for posts and threads** (`factory-basics`, "Talk in the chat"): a short post per card (sender, `NN - Card title: <step>`, who is asked, one line, links), the details as the first reply in its thread (questions numbered, each with a proposal). Commands only name their step and what goes into the thread.
- `to-card`: refinement questions go into the thread, no longer into the post itself; before, step 5 contradicted the thread rule.
- `story-map-status`: In Refinement also when the card is discussed with the people asked in a chat, not only in a meeting.
- Source: PhoDoodle3000 (PD3K), first refinement round with three cards at once: the posts for cards 46 and 6 carried all questions in the channel.

## 0.9.0 (2026-12-07)

- **Order of work comes from the map** (`story-map-status`): slices from top to bottom, within a slice along the backbone from left to right, within a column from the top (first a thin cut through the whole journey); `docs/factory.md` may set another order; an order agreed in a thread or meeting is moved onto the map in the same step; never take the order from the tracker. Reason: the Linear connector can neither read nor set the manual board order (requested from Linear).
- `ask-factory`: "what comes next" answered from the map order.
- Definition of ready: priority settled in refinement (the card sits at its agreed place in the order of work); `to-card` places the card by its priority and asks if it was left open.
- `docs/factory.md` template: setting "Order of work".
- README TODO: order by impact/effort or WSJF within a slice, scored in refinement (effort: who builds it; impact: product owner, or the team together if it shares that accountability).
- **Accountabilities, not job titles** (`factory-basics`, template, README): the People table records who holds each accountability as the team's working agreement (Kanban style); a person, several people or the whole team, also shared with a person who has the title; for a shared one, how it decides. New row: product owner accountability (priority, impact).
- README: install with the skills CLI, `npx skills add 5v3n/digital-product-factory`, for Claude Code and other agents; checked that it finds all 13 skills.
- Install walkthrough for people who do not use a terminal: text draft in `docs/install-walkthrough.md`, screenshots to come.

## 0.8.0 (2026-12-06)

Lessons from the first feature built end to end with the factory (refinement to live in one chat, without agents).

- `factory-basics`: every thread reply starts with the sender, then the opener; read the card's thread before answering something that does not match the known state; take words strictly ("spec" is the test, not the card; a test report is not an acceptance; a yes is never widened to another step, a new repository or a pull request).
- `to-card`: a refinement held in a single-player chat (e.g. a claude.ai chat only one person sees) is also posted as the card's post in the channel, so the team sees it.
- **Standing go:** a step may start without a person's go only if `docs/factory.md` sets a standing go for it (`factory-basics`). First one: **merge to staging on green CI** (asked by `setup-factory`); `implement` then continues with `release` part 1, with guardrails: at most one unaccepted card on staging, no new environment variables or data-changing migrations, named in the thread. The go stays for production. Ready for Review only once the change is live on staging.
- Workflow diagram: the merge to staging is a standing go (dashed), no longer a person's sentence; team-memory listed with the practices.
- `rails-render-hosting`: pull request previews as an option on the staging service (not on production); preview environments need a paid workspace.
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
