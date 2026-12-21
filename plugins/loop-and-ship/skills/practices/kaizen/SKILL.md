---
name: kaizen
description: "Turn every lesson from the work into a fix now and a guard later: when a person corrects the agent, a step of the agent's fails or is wasted (a paid run tested the wrong commit, a file was invalid, a rule slipped again), or something surprises, fix the instance right away and say so, then place the cause: evidence on the card that already covers it, or a proposed card with a guard, after a go. Never changes a skill or docs/loop-and-ship.md directly. Use in any factory work whenever a correction, a failed or wasted step or a surprise comes up, also in passing; not for plain change requests."
---

# Kaizen

Continuous improvement, the factory way. "Essential Kanban Condensed" (Anderson and Carmichael, 2016) calls Kanban "fundamentally an improvement method": make policies explicit, with a visible mechanism to question and change a policy when it turns out counterproductive or is not applied; implement feedback loops; improve collaboratively, evolve experimentally. This skill is that mechanism for the factory's own rules: a lesson is fixed where it happened and then turned into a change through a card, so it is not lost in a chat and does not come back.

Lean terms in brackets below are for orientation only; "Essential Kanban Condensed" does not use them. The card that carries a lesson runs one loop of plan (card), do (spec and build), check (evals, acceptance) and act (release, or a new card) (PDCA).

This skill is the mechanism, not the content: the lessons themselves end up in the skill or setting they belong to, through their own card.

## What is a lesson

A lesson counts whether the agent notices it or a person points it out:

- **A correction:** a person says something the agent did was wrong or missing ("you posted the link without the login", "that number has no topic").
- **A failed or wasted step of the agent's:** a check, run or post that did not do what the agent said it would, above all when it cost money or a person's time (a paid eval run tested an old commit; a commit landed on the wrong branch; a case dropped out because a file was invalid).
- **A surprise:** a result that contradicts what the agent said or expected, or a rule that exists and slipped anyway.

**Notice it yourself.** Before reporting a result, compare it with what you said it would show (version, commit, number of cases, status). A mismatch is a lesson, even if nobody has noticed it yet.

**Not a lesson:** a plain change request (a typo the person made, a new wish, a change of mind), a question, or a decision the team makes. Do the change as asked; no card, no evidence, no lesson talk.

## Level 1: fix the instance now (Jidoka: stop at the defect and fix it before going on)

- Fix what went wrong right away, within the rules of the step it belongs to: a change to an approved spec still needs approval, a merge or release still needs its go. Never report as done what is not (e.g. "green" from a run that tested the wrong thing).
- Say so in one sentence where it happened (the card's thread, the chat): what was wrong, what is fixed or what happens next. No long apology.

## Level 2: place the cause

1. **Why did it happen?** Name the rule or step that was missing or slipped (Hansei: reflection without blame).
2. **Where does the guard belong?** A skill (which one), the product's `docs/loop-and-ship.md` (settings and product-specific values), or only the team memory (a one-off fact, see `team-memory`).
3. **Look for a card that already covers it** among the open cards on the map and in the tracker, also in Backlog and later bands. Do not create one before you have looked.
   - **Found:** add the evidence to that card in the same step, on the map and in the tracker (`story-map-status`): date, where it happened (card, thread, chat), what happened, in one line. The count of evidence is the card's confidence: name the new count ("now 2 times") and point out the card's band if the count speaks for moving it up; the move itself is a decision for whoever holds the product owner accountability. No new card.
   - **None:** propose a new card (`to-card`) in the place for refinement or team decisions named in `docs/loop-and-ship.md`, with the evidence, where the change belongs, the guard (below) and `Source: <product>`. Wait for the go; `to-card` runs only after it. A lesson about the factory's own skills becomes a card where the factory's cards are kept; if this session cannot reach that place, say so and keep the evidence in the team memory.
4. **Never change a skill, `docs/loop-and-ship.md` or another rule directly** to fix the cause, however small or obvious: it goes through card, spec and approval like any other change. Writing the finding to the team memory is fine.

## Guard over reminder (Poka-yoke: mistake-proofing)

A rule that slipped once can slip again; a promise to be more careful changes nothing. Every proposal and every new piece of evidence names the **guard** that would have caught it, or says why only a reminder is possible:

- **A command does the step**, so it cannot be forgotten (e.g. the command that starts a step sets its status first).
- **A check runs before the costly or visible step**, at no cost (e.g. before asking a person to run paid evals: the local branch equals the pushed branch, the version is the one the pull request names, every case loads in a free validation run).
- **An eval fails when the rule slips**, so the next change to the skill cannot lose it.

When a rule that already exists has slipped again, the rule alone is not enough: the evidence on its card asks for a guard.

## Little noise

- **Raise right away** a lesson that cost money or a person's time, blocks someone, or would reach users: instance fixed, evidence added or card proposed, in the same answer.
- **Collect quietly** small ones (wording, a one-off without cost) and go through them together at a natural pause, e.g. at the end of the card or in the control room. Collected is not dropped: each collected lesson still ends as evidence on a card or as a proposed card; a list of "side topics" alone does not count.
- One sentence per lesson in the chat, with the card number and its topic.

## Never

- Treat a plain change request as a lesson, or open a card for every small slip.
- Report a result as done after a step that failed, to save face.
- Create a card without looking for one that covers the lesson, or without a go.
- Change a skill or `docs/loop-and-ship.md` directly to fix a lesson.
- Leave a lesson only in the chat or in a list of side notes.

## Versions

- **2026-12-12** (Sven Kräuter, Claude): New practice skill (card 52). Rests on "Essential Kanban Condensed" (explicit policies, feedback loops, evolutionary, experimental improvement); Lean terms (Jidoka, Hansei, Poka-yoke, PDCA) only in brackets for orientation, since the book does not use them (Sven, 2026-12-12). Source: DPF control room and card chats, 2026-12-09 to 2026-12-12.
