---
name: story-first
description: "Story first, then spec, then code: BDD without Gherkin and strict TDD, driven by story map cards, independent of language and test framework: cards become specs, strict red/green/refactor, the human approves the specs not the diff, spec commit before implementation commit, guarding against self-graded tests, test status reported back to the map. Use whenever specs or code for a card are written; add the framework skill (e.g. rspec) for the how."
---

# Story first

The story map says WHAT to build. Specs say WHEN it is done. Code comes last. Behaviour is written as readable specs in the test framework itself, without a separate Gherkin layer.

In the factory, `to-spec` runs RED and posts the spec for approval in the card's thread; `implement` runs GREEN and REFACTOR after the approval. How to write the specs in a given framework is in its own skill (e.g. `rspec`), named in `docs/loop-and-ship.md`.

## Core rules (never break these)

1. **No implementation code before a failing spec.** If no spec fails, you are not allowed to write production code.
2. **Never change a spec to make it pass.** If a spec looks wrong, stop and ask the human. Changing specs is a red-phase activity that needs human approval.
3. **One phase at a time.** Say which phase you are in (RED, GREEN, REFACTOR) at the start of each step.
4. **The human reviews the specs, not the diff.** Pause after RED for approval before going GREEN.
5. **Done means green in CI.** Not "I think it works", not a moved card.

## Input: the story map

Work from one slice at a time (e.g. the walking skeleton or MVP). For each slice collect:
- The journey: activities and steps, left to right (the backbone).
- The cards under each step that belong to this slice.
- A stable card ID for every card (e.g. the card number, or a short key like `VOUCH-07`).

Read the map through its connector if there is one. If the cards cannot be read, ask the human for the card list or a screenshot. Never invent cards.

If a card has no clear outcome or rule, do not write a spec for it yet. List it as an open question for the human.

## Spec layers (test pyramid)

| Map level | Spec type |
|---|---|
| Slice (journey through the backbone) | **One end-to-end spec, happy path only** |
| Card (user-visible behaviour) | One spec at the boundary users touch (HTTP request, page, API call); a browser spec only if browser behaviour is the point |
| Rules and examples on a card | Unit specs with example tables |

Keep journeys few and slow, rules many and fast. Edge cases never go into journey specs.

## Writing specs as readable behaviour

- Structure every spec as card → situation (Given) → action (When) → outcome (Then), using the framework's own grouping.
- Tag every spec with its card ID, and journeys with their slice, so results can be grouped per card.
- Write journeys by **intent**, not by clicks: helpers like `buy_voucher(amount: 25)` and `redeem(code)`, plain functions in the test support code.
- Use example tables for rules, so a product person can read and extend them.
- Journeys report all broken steps in one run, not only the first.
- When the human wants to read the specs, render them as Given / When / Then in plain language from the spec descriptions.

## The cycle

### RED
1. Pick the next card in the slice (journey spec first for a new slice).
2. Write the spec(s) for that card only. No production code, not even empty classes beyond what is needed to load the spec.
3. Run them and confirm they fail **for the right reason** (missing behaviour, not a typo or load error).
4. Show the human: the card, the spec, and the failure message, in the conversation (chat or thread). **Wait for approval.**
5. **Do not push in RED.** Red, green and refactor happen in the working environment, not in CI. A red CI run means something is broken; it is never a normal work step.

### GREEN
1. Write the simplest production code that makes the approved spec pass.
2. Do not touch spec files. If you believe a spec is wrong, stop and go back to the human.
3. Run the spec, then the full suite. Green means the whole suite passes.

### REFACTOR
1. Improve the code with the suite green: names, duplication that risks inconsistency, framework conventions.
2. Do not change behaviour and do not change specs.
3. Run the full suite after each refactoring step.

### COMMIT AND PUSH
1. Two commits, in this order: first only the spec, then the implementation. This order is the record that the spec came first.
2. Push both together after GREEN, so CI runs once and is green.
3. In the pull request description, paste the failure message from RED.

Then move to the next card.

## Parallel agents

Two cards can be built in parallel by two agents if each works in its own `git worktree` with its own test database, stops after RED for human approval, and leaves shared boards to the main session. Tell each agent which lines of shared files (e.g. the layout) the other one changes, then do a trial merge of both branches before asking the human to merge.

## Guarding against self-graded tests

The risk: whoever writes both test and code grades their own work, and "green" proves nothing. What keeps the tests honest, most important first (1 to 3 are required, 4 is extra):
1. **A person approves the spec before it turns green** (exception: technical cards, see below).
2. **Spec commit before implementation commit:** the approved spec is not changed while making it green; a needed change goes back for approval.
3. **Counter-check:** break the implementation on purpose and see the spec fail (below).
4. **Separate agents** for spec and implementation where available: extra safety, not a replacement for 1 to 3.

**Technical cards without spec review** (setting in `docs/loop-and-ship.md`): for a card with no visible change for users, the approver may waive the spec review ("technical, no spec review needed"). Spec and implementation then run in one go; guards 2 and 3 become mandatory, and the pull request shows the red output and the counter-check. This is not an approval of a spec that does not exist yet.

- When two separate agents or sessions are available, use one to write specs (RED) and another to implement (GREEN).
- Specs must assert what the card says should happen, not what the current code happens to do.
- Check spec strength: break the implementation on purpose in two or three targeted places (or use mutation testing) and confirm a spec fails each time.

## Reporting status back to the map

- Run the suite with a machine-readable formatter and group results by card tag: all passing = green, any failing = red, no spec = white (no definition of done yet).
- Report per card, and flag mismatches with the flow status on the map:
  - Done but red: the status lies, reopen.
  - Todo but green: already works, check and close.
  - Doing without a spec: no definition of done, write the example first.
- If the map is editable through a connector, update each card's test status there. Only update cards whose IDs are known; never guess which card a spec belongs to.

## When to stop and ask

- A card's outcome is unclear or contradicts another card.
- A spec needs changing after approval.
- A green spec required touching unrelated behaviour.
- The suite was already red before you started (report it first, do not build on top of it).

## Versions

- **2026-12-06** (Sven Kräuter, Claude): Renamed to `story-first` so product owners understand it too. Framework-free; the RSpec parts moved to `rspec`, the Rails generator setup to `rails-development`.
- **2026-12-06** (Sven Kräuter, Claude): Moved into the digital-product-factory plugin as `story-first` (was `rspec-story-tdd`).
