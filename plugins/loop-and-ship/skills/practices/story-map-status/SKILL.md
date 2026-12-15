---
name: story-map-status
description: "Keep the story map and the tracker in sync and the status honest: the map leads, the tracker mirrors; waiting and active statuses from refinement to live; definition of ready and commitment point; two-way sync; flow efficiency. Use before any change to a card, an issue or its status."
---

# Story map and status

The story map is where the team thinks; the tracker is where the numbers come from. This skill keeps both telling the same story, so lead time and flow efficiency can be measured without anyone filling in a spreadsheet. Names, URLs, bands and labels come from `docs/loop-and-ship.md` in the product repo (see `/loop-and-ship:setup`).

## The map leads, the tracker mirrors

- Every change goes onto the card first, with all details. In the **same step**, update the tracker issue; never batch it for later.
- Mirror: title and short description as on the card (plus a link "Card NN on the story map" that jumps to the card), band → milestone, non-functional column → label, pink card → "open question" label, bug → bug label.
- In tracker descriptions, write full repo URLs instead of `#7`; trackers linked to several repos resolve short references to the wrong one.
- Card titles use only typeable characters: no `#`, no typographic quotes, no emoji.

## Order of work: the map decides

The position on the map is the priority: slices from top to bottom, and within a slice along the backbone from left to right, so the first slice becomes a thin cut through the whole journey (walking skeleton) before anything goes deeper.

- **Next card:** among the cards in the status in question (e.g. Ready for Delivery), take the topmost slice that still has such cards; in it, the leftmost column; in that column, the card placed highest. Example: in the MVP slice, the cards under the first task come before those under the second.
- If `docs/loop-and-ship.md` sets a different order (e.g. by height across the slice), that wins. If the map leaves it open (two cards side by side in one column, a card spanning columns), ask; do not guess.
- **Order agreed in a thread or meeting** ("12 before 15", "this one next") is reflected on the map in the same step: move the card (with order by impact and effort: change the rank in its description), then say in the thread that it changed. Without that move the agreement is lost for the next chat.
- **Order by impact and effort** (option in `docs/loop-and-ship.md`, tried at PhoDoodle3000): within the slice, rank = impact (1 to 5, from whoever holds the product owner accountability) ÷ effort (1, 2, 3, 5, proposed by whoever builds it). A card never ranks before a card it needs; ties go to the card that unlocks more. Rank and scores go into the first line of the card description and the issue, effort also as the tracker estimate; cards are not moved on the map for it (moving within a slice only works in height, and a rank in the description survives every re-layout).
- **A card waiting for an inbox card** (e.g. password reset needs sending mail, which is parked) stays in its slice, goes behind every card that can be built now, and names what it waits for.
- **WIP limit in refinement** (setting): at most that many cards are picked for clarification at once; when one reaches Ready for Delivery, the next by order moves in, without a separate go.
- **Never take the order from the tracker.** Tracker connectors usually return issues sorted by creation or update time, not by the position on the board (Linear: see Tool notes). If someone sorts the tracker by hand as well, the map still wins when the two differ.

## A finished slice becomes its own band

When the walking skeleton (or any intermediate cut) is live, it can get its own band on top, e.g. "Slice 0 · Walking skeleton, live since <date>, <version>", with a milestone of the same name in the tracker. Its live cards move up into it; the open cards of the original slice stay in the band below. Shift the lower bands and the frame in one batched update, and send width and height for every moved card.

## Two-way sync

People change cards in both places. Before touching a card, compare band/milestone and status on both sides. If they differ, the side changed last wins: update the other one and say so in one sentence. Read the current tracker status **before every status change**; a human may have moved the card already.

## The team's statuses

A team keeps the statuses its tracker already has. `docs/loop-and-ship.md` lists them in order in a status table under "Tracker", each with a **status category** and, where it has one, its **Kanban term** (terms from "Essential Kanban Condensed", Anderson and Carmichael, 2016, unless noted):

| Status category | Kanban term | Required | Set by | GitHub's own statuses, e.g. |
|---|---|---|---|---|
| captured | first status | yes | `to-card` | Backlog |
| in discovery | discovery (upstream), with its own commitment point | optional | refinement | – |
| ready for delivery | input queue: the last status before the commitment point | yes | `to-card`, definition of ready met | Todo |
| in delivery | commitment point (this status and every later one until the delivery point) | yes | `to-spec` | In progress |
| in review | Ready for Review: hand-over to the people who accept (factory term) | yes | `implement` or `release`, once the change can be accepted | In review |
| done | delivery point | yes | `release` | Done |
| canceled | discard (before the commitment point) / abort (after it) | yes | a person | Not planned |
| – | queue or activity, per status | optional, needed for flow efficiency | – | – |

"Status category" is the factory's own; a tracker's own categories (e.g. GitHub's "started") are a different thing.

**Setting a status:** the commands name the statuses of the detailed model below. Map each to the team's status by its category (Backlog → captured; Ready for Refinement, In Refinement → in discovery; Ready for Delivery → ready for delivery; In Specification, Ready for Spec Review, In Spec Review, Ready for Development, In Development → in delivery; Ready for Review, In Review, Ready for Release, In Release → in review; Done → done; Canceled → canceled). Use only the team's statuses, never a name from the detailed model the team does not have, and never a label in its place. On cards, issues and in reports, write the team's status name alone ("Todo", not "Ready for Delivery (Todo)"); the detailed name may appear only as the step a thread reply names.
- Several statuses in one category: take the one whose name or Kanban term matches the step (e.g. "In review" for Ready for Review); if none matches, leave the status as it is.
- No status for a category (e.g. no review status, or no discovery status): the card stays in the status before; the step is not lost, because **the thread reply names it in bold** (e.g. `*Ready for Review*`, with the staging or preview link), and the card on the map carries it ("Ready for Review since <date>").
- Several detailed steps on one status (e.g. spec review and development both "In progress"): the status does not change between them; each thread reply names its step.

**No status table in `docs/loop-and-ship.md`:** the detailed model below applies with its own names, as before.

## Detailed status model: waiting and active, alternating

The detailed option, and the default when `docs/loop-and-ship.md` has no status table. Every phase has a waiting status ("Ready for …") and an active one ("In …"). Trackers usually only know status groups, not this distinction; it exists for the metrics.

| Status | Kind | Set when | Card color |
|---|---|---|---|
| Backlog | – | idea captured | grey |
| Ready for Refinement | waiting | picked for clarification, or refinement question posted without answer | grey |
| In Refinement | active | first answer in the thread, or the card is discussed with the people asked (in a meeting or a chat) | grey |
| Ready for Delivery | waiting | definition of ready met | grey |
| In Specification | active | spec work starts: **commitment point** | orange |
| Ready for Spec Review | waiting | spec posted for approval | orange |
| In Spec Review | active | first reaction from an approver | orange |
| Ready for Development | waiting | spec approved | orange |
| In Development | active | implementation starts | orange |
| Ready for Review | waiting | pull request open and change on staging (or preview), acceptance requested | orange |
| In Review | active | first reaction from an acceptor | orange |
| Ready for Release | waiting | clear yes in the thread | orange |
| In Release | active | release starts after the go | orange |
| Done | – | live and checked | green |
| Canceled | – | consciously dropped, reason on the card | grey |

- **Definition of ready:** story and acceptance criterion on the card, open questions answered or consciously parked, band and column set, **priority settled in refinement**: the card sits at its agreed place in the order of work (see above); for a card users see, an approved design version, when `docs/loop-and-ship.md` has a section "Design" (`to-card`, "Design"). No acceptance criterion, no spec.
- **Set the status exactly when it happens.** Start signals from a human ("looking at it", "on the PR") switch to the "In …" status right away. A forgotten switch distorts the numbers.
- A status that lasted zero seconds is still set, not skipped; watch how often it happens.
- Start agents only after the status (and the card color) is set.
- A changed spec needs a new approval: back to Ready for Spec Review.

## Flow efficiency

Flow efficiency = time in active statuses ÷ total time ("touch time ÷ time in process" in "Essential Kanban Condensed").

- **Delivery** runs from the commitment point to the delivery point: its time is the Lead Time (System Lead Time). Active: the statuses marked activity; in the detailed model In Specification, In Spec Review, In Development, In Review, In Release.
- **Without queue or activity marks** there is no flow efficiency: report it as not available, never guess which statuses are active. Lead Time and ageing work with any statuses.
- **Discovery** runs from the first status after captured to the input queue (detailed model: Ready for Refinement to Ready for Delivery) and is reported separately.
- Source: the status history of the issues in the tracker. A tracker's built-in cycle time often starts earlier (e.g. at In Refinement) and mixes both phases.
- When an agent reports back, also report its tokens and run time; that is agent cost, not lead time of the card.

## Tool notes

**Miro (connector):**
- Create a card first, then move it into the existing frame with `data-frame`; creating it in the same call as a frame creates a second frame, and without `data-frame` it lands outside.
- Send the current width and height when moving a card, or Miro widens it. Scale cannot be changed by the agent; keep titles short and details in the description.
- Change a card description as a whole. Check for overlap before placing a card.
- Tags are set by a human.
- The free plan allows about 100 connector calls per day: batch reads and writes.
- "Board access denied" almost always means the connector was authorized for the wrong team; check with `user_who_am_i`. A new login disconnects the previous one.

**Linear (connector):**
- Cannot create or rename statuses. Ask a human.
- The response of `save_issue` sometimes shows the state before the change. When it matters (status, milestone), check with `get_issue`.
- Can neither read nor set the manual order of issues on the board: `list_issues` sorts only by creation or update time and offers no `sortOrder` field, and a saved view passed to it keeps the default list order. Take the order from the map (see "Order of work"). Requested from Linear on 2026-12-07.
- Use `addLabels` / `removeLabels` rather than replacing the label set.

**GitHub Issues (REST API):**
- GitHub's own issue statuses (Backlog, Todo, In progress, In review, Done, Not planned, Duplicate; public preview since 2026-11-23) are a team's statuses like any other: list them with `GET /repos/{owner}/{repo}/planning-statuses`, set one with `PATCH /repos/{owner}/{repo}/issues/{n}` and `status=<name>`, both with the header `X-GitHub-Api-Version: 2026-03-10`. No labels needed.
- Done and Not planned close the issue: send `state=closed` with `state_reason` completed or not_planned in the same call; GitHub then sets the status itself. New issues start in Backlog.
- GitHub sets a status by itself in a few cases (e.g. assigning someone while a linked pull request is ready for review moves the issue to In review); read the status before every change.
- GitHub Projects' status field needs GraphQL, which Claude sessions may not use; the issue status above works with REST.
- Statuses as labels (`status: <name>`) only for a team that wants the detailed model on GitHub: then the labels lead and the issue status mirrors them coarsely, as the team's `docs/loop-and-ship.md` says.

## Never

- Change a card without mirroring the tracker in the same step.
- Reuse a card number.
- Move a status forward on a guess; ask or read first.
