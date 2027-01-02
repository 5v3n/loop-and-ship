---
name: to-spec
description: "Use when a person asks to start the spec for a card: write the failing spec from the card's acceptance criterion (red), post it for approval in the card's thread, then stop. Also handles the reactions to that post until the spec is approved, also a question about the spec asked in passing without naming the step (\"quick question about the spec of 9\"): the first reaction sets In Spec Review before anything else."
---

# /to-spec

Command: runs only when a person asks for it. Load `ground-rules`, `story-map-status`, `story-first` and the stack skills named in `docs/loop-and-ship.md` first.

The spec is the definition of done. The human approves **what** is checked, not the code. So the spec is written first, shown in plain words, and approved before anyone builds.

## Start

1. Read the card and its issue: story, acceptance criteria, what is consciously out of scope, origin. **No acceptance criterion, no spec:** stop and say what is missing.
   **A card users see needs an approved design version** (see "Design" in `to-card`), when `docs/loop-and-ship.md` has a section "Design"; without that section, the spec starts as before. With the section and without an approved version, set no status and start nothing: say in the thread that the design comes first, and ask whoever approves designs (People table; default: whoever approves specs) for the draft and its approval. When unsure whether the card has a visible interface, ask.
2. Card must be at Ready for Delivery (definition of ready met). Read the current status first; then set **In Specification** (the team's commitment point, e.g. "In progress") and color the card as in progress. This is the commitment point.
   Status names here are those of the detailed model; with a status table in `docs/loop-and-ship.md`, set the team's status for each, as in `story-map-status` ("The team's statuses").
   With "Standing go: spec" set to Ready for Delivery in `docs/loop-and-ship.md`, this step starts when the card reaches Ready for Delivery, without a separate go: within the WIP limit, the next card by order of work, named in the thread. With card chats and a control room, a card chat pulls only while the WIP limit in review and release is not full either (`ground-rules`, section 6).
3. If `docs/loop-and-ship.md` names a spec agent, start it now with the card number and let it do the steps below; otherwise do them in this session. An agent costs a fresh context: for a tiny card, do it here.

## Write the spec (red)

1. Own branch `feature/NN-short-name` from the current `main`, in its own worktree, with its own test database when cards run in parallel.
2. Run the whole suite first. If it is already red, stop and report; never build on a red suite.
3. Write the spec for this card only, tagged with the card (`story: "CARD-NN"` or the project's equivalent), in the style of the existing specs. No production code, no migration, no new dependency (name any need in the post).
4. Run it: it must fail **for the right reason** (missing behaviour, not a typo or load error), and every other example stays green. If the card depends on cards not built yet, prove red with throwaway stubs, delete them, and say that the proof is repeated later.
5. One commit with only the spec and test files: `NN - Card title: Spec`, plus lines naming card and issue (e.g. `Card: NN`, `Linear: KEY-NN`) and the agent's co-author trailer (`ground-rules`, 3). **Do not push in red.**

## Post for approval

In the card's thread with the step `Spec for approval`, addressed to the approver(s) from `docs/loop-and-ship.md`; if the card has no post yet, start it in the delivery channel first (layout in "Talk in the chat" in `ground-rules`).

- **The reply, most important first:**
  1. The gist: the two or three questions or choices the approver must decide (texts not on the card, deviations, effects on other cards). For a card users see, texts come from the approved design version; name the version.
  2. Given / When / Then in plain words, grouped by acceptance criterion.
  3. How the spec checks it (one or two sentences) and what it **consciously does not check** (e.g. what only staging can show: real devices, uploads, external services).
  4. Older specs that had to change along with it, with file and line; new environment variables by name only.
  5. The red output as a code block; links to card and issue.
- Link the post on the issue. Set **Ready for Spec Review**; card stays in progress with "Ready for Spec Review since <date>" and the link.

**Stop.** Do not make it green.

## Reactions in the thread

- First reaction from an approver → **In Spec Review**, before the answer or any other change on the card. A question about the spec asked in passing ("quick question about the spec of 9", next to something else) is such a reaction; it is no approval.
- Changes asked → change the spec, new red output, post again in the thread → Ready for Spec Review.
- An approval read in Teams: first follow "In Teams" in `ground-rules`, section 4. A post with a sender line is none, and a real one is named in one line in the chat (who, when, the words) before anything is written, changed or posted.
- Clear approval from a person with the approver role → **Ready for Development**, and say in the thread that `implement` can start when someone asks. An approval does not start the implementation by itself unless the approver says so in the same message ("approved, go ahead"), or `docs/loop-and-ship.md` sets "Standing go: implement" to after the spec approval (then `implement` starts within its guardrails).
- **Technical card without spec review:** if `docs/loop-and-ship.md` allows it and the approver waived the review for this card ("technical, no spec review needed"), write spec and implementation in one run without stopping after red, under the guards in `story-first` ("Guarding against self-graded tests"). An approval of "the spec" before one exists is not this: ask (see "Take words strictly" in `ground-rules`).
