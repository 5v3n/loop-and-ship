---
name: ask
description: "Use when a person asks where a card or the whole board stands, what comes next, or which factory step fits their situation: reads card status, tracker and thread, and answers with the next step and who must act. Changes nothing."
---

# /loop-and-ship:ask

Command: runs only when a person asks. This command only reads and answers; it starts no step.

**Keep it to one or two rounds** (see "Cost-effective by default" in `ground-rules`): load `ground-rules` and `story-map-status` together, and in the same round fetch `docs/loop-and-ship.md` (single file, no clone) and the tracker issues. If this session already holds the board state, answer from it and only fill gaps. Open card threads only for cards that wait on someone, to name whom.

## For one card

Read the card, its issue and its thread, then answer in three lines: where it stands (status, since when), what comes next, and who must act (by name from the People table, or "the agent, once someone asks"). Flag mismatches between map and tracker, and statuses that do not match the thread (e.g. Ready for Spec Review although the approver already answered).

## For the board

A short table: card, status, waiting for whom. Waiting statuses first, oldest first, because that is where time is lost.

"What comes next?" is answered from the order on the map, never from the tracker's list order (see "Order of work" in `story-map-status`): name the next card per status and who would start it.

## Which step fits

| Situation | Step |
|---|---|
| New product or repo, no `docs/loop-and-ship.md` | `setup` |
| An idea, a thread or meeting notes to turn into work | `to-card` |
| Card ready for delivery, someone wants to start | `to-spec` |
| Spec approved, someone wants it built | `implement` |
| Pull request ready, go to merge given; or accepted on staging, go to release given | `release` |
| Wants to see progress and flow over time, or refresh the dashboard | `flow-dashboard` |

Then say in one line what the person would write to start it, in their own words (e.g. "go for the spec of card 12").
