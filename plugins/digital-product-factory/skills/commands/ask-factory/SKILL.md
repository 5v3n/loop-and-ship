---
name: ask-factory
description: "Use when a person asks where a card or the whole board stands, what comes next, or which factory step fits their situation: reads card status, tracker and thread, and answers with the next step and who must act. Changes nothing."
---

# /ask-factory

Command: runs only when a person asks. Load `factory-basics` and `story-map-status`, and read `docs/factory.md`. This command only reads and answers; it starts no step.

## For one card

Read the card, its issue and its thread, then answer in three lines: where it stands (status, since when), what comes next, and who must act (by name from the People table, or "Claude, once someone asks"). Flag mismatches between map and tracker, and statuses that do not match the thread (e.g. Ready for Spec Review although the approver already answered).

## For the board

A short table: card, status, waiting for whom. Waiting statuses first, oldest first, because that is where time is lost.

## Which step fits

| Situation | Step |
|---|---|
| New product or repo, no `docs/factory.md` | `setup-factory` |
| An idea, a thread or meeting notes to turn into work | `to-card` |
| Card ready for delivery, someone wants to start | `to-spec` |
| Spec approved, someone wants it built | `implement` |
| Pull request ready, go to merge given; or accepted on staging, go to release given | `release` |

Then say in one line what the person would write to start it, in their own words (e.g. "go for the spec of card 12").
