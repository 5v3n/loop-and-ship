---
name: to-card
description: "Use when a person asks to turn a refinement into a card: from a chat thread, meeting notes or a conversation to a story with an acceptance criterion, on the story map and in the tracker; post open questions for refinement; get the design draft for a card users see approved; or pull cards the team added in a meeting into the tracker. Also use when a person starts refining an existing card in passing, without naming the step (\"what do you think about 12?\", opinions or answers to its open questions): for a card before the commitment point, set In Refinement first; a card in delivery keeps its status. A mere mention (which band, a link) starts nothing. Stops before the spec."
---

# /to-card

Command: runs only when a person asks for it. Load `ground-rules` and `story-map-status` first, and read `docs/loop-and-ship.md`.

Refinement means: idea, discussion, decision. This command turns its result into a card everyone can see on the map and measure in the tracker. Every spec later grows from the card's acceptance criterion: **no acceptance criterion, no spec.**

## From a thread or a conversation

1. **Read the source** the person points to (thread, notes, this conversation). Write a user story and an acceptance criterion from what is there. Invent nothing. If something is unclear, it becomes a question, not an assumption. If the whole thing is an untested assumption rather than a clear need, make the card pink (open question).
2. **Number:** follow the rule in `docs/loop-and-ship.md` (e.g. create the tracker issue first and use its number, or take the next number from a counter card and count it up in the same step). Numbers are never reused.
3. **Card** on the story map, in the frame from the settings: title `NN - Short title`, description with story, acceptance criterion, origin (where it came from and who said it) and the link to the issue. Band, column and height as discussed (the height is its place in the order of work, see `story-map-status`); without a band, the band for ideas/inbox. If the refinement left the priority open, ask where it goes. Grey, or pink for an open question.
4. **Issue** in the tracker, mirrored as in `story-map-status`: same title, band → milestone, labels. The body is laid out so it can be scanned like a thread reply:
   - **First line: one short plain sentence on what the card is about** (e.g. "Members can pause their subscription for up to three months."). Not a link, not a heading, not a labelled field such as `**Story:**`, not the user story and not a sender line: those come after it.
   - Then sections with headings or bold labels: story, acceptance criterion, open questions (if any), origin, and the link back to the card on the map.

   Status, by status category (see "The team's statuses" in `story-map-status`; detailed model in brackets):
   - captured (Backlog): nothing more yet.
   - in discovery (Ready for Refinement): open questions, or picked for clarification; a team without a discovery status keeps the card in its first status.
   - ready for delivery, the input queue (Ready for Delivery): definition of ready met (story, acceptance criterion, questions answered or consciously parked, band and column set, priority settled; for a card users see, an approved design version when `docs/loop-and-ship.md` has a section "Design", see below).
   On the card and in the issue, write only the team's status name (e.g. "Todo"), never the detailed name next to it.
5. **Open questions** go to the refinement channel as the card's post, laid out as in "Talk in the chat" in `ground-rules`: the questions go into the first reply in its thread, with the step `Refinement`. The status follows `story-map-status`: the post alone does not change it.
6. **Report** in the source thread (or the chat): card number, links to card and issue, status, and what is still open. If the refinement happened in a single-player chat (e.g. a claude.ai chat that only one person sees), the team cannot see it: also post the card's short post in the delivery channel with the result in its thread (step `Refinement done`). Spec, implementation and release later go into that same thread.

## Refine an existing card

A person may start refining a card that exists without naming the step: "what do you think about 12?", an opinion on it, answers to its open questions, often next to something else. That is the start of refinement, in any words, **but only for a card before the commitment point**: captured, in discovery or ready for delivery (Backlog to Ready for Delivery in the detailed model; see "The team's statuses" in `story-map-status`). From the commitment point on (In Specification and every later status), the card's status stays: answer the question, and put a proposed change of what was agreed into the card's thread (a changed spec needs a new approval, see `to-spec`). Read the status before deciding.

1. **Status first:** before any other change on the card (description, comment, answer), read its status and set the team's status for In Refinement (category in discovery, see `story-map-status`); a team without a discovery status keeps the card where it is and the thread reply names the step. Then answer the person.
2. Write the answers into the card and the issue (story, acceptance criterion, origin), as in "From a thread or a conversation"; with every question answered and the definition of ready met, the card reaches Ready for Delivery. Never a delivery status: that is `to-spec`.
3. Something else asked in the same message (a side request, another card) is handled after the status, not instead of it.

**A mention is no start.** A person who only names the card (asks which band it is in, wants its link, uses it as an example) and gives no opinion and no answers starts nothing: change nothing on the card and answer the question.

## Design (cards users see)

A card with a visible interface (a page, a screen, words users read) gets a design draft in refinement, approved before the spec: the look and the words are settled in discovery, not by rebuilding finished code. A card without one (e.g. a backup, a refactoring) skips this. When in doubt, ask in the thread. The step applies once `docs/loop-and-ship.md` has a section "Design"; a product set up without one works as before, and `setup` offers the section on its next run.

1. **Draft** on the design canvas from `docs/loop-and-ship.md` (section "Design"; default: a Design artifact in claude.ai), with the design skill named there. The canvas keeps versions and comments: every change is a new version.
2. **Check before posting:** compare the draft with the product's own sources (README, diagrams, existing pages, terms in `docs/loop-and-ship.md`): same names, same order of steps, same wording for the same thing.
3. **Post** in the card's thread with the step `Design for approval`, addressed to whoever approves designs (People table; default: whoever approves specs): the link, the version id, the two or three choices to decide, and what the draft **does not show** (e.g. phone width, visitors without access, errors, empty states).
4. **Approval** from that person → step `Design approved` with the version id. That version is the reference for the spec and the acceptance; the status stays in discovery until the definition of ready is met.
5. **Changes** after the approval become a new version on the canvas, named in the thread. A change of meaning (not only of look) needs a new approval of that version.

## After a meeting on the map

The team refined directly on the story map. When a person asks to pull the new cards in:
- Find cards without a tracker issue, create the issues, and mirror band, column and color.
- Check each card: number assigned by the rule? Acceptance criterion there? If not, ask instead of filling it in.
- Set the status each card has really reached; report the list in one short message.

## Stop

The command ends with the card and the issue. It never starts the spec: that is `/to-spec`, and a person starts it.
