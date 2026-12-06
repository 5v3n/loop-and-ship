---
name: release
description: "Use when the person with the release role gives the go in a card's thread: merge the pull request to main, check staging, handle the acceptance on staging, and after the second go fast-forward production, check it live and close the card. Each go starts one part; nothing goes live without it."
---

# /release

Command: runs only on a go from the person who has the role "gives the go to merge and release" in `docs/factory.md`. Load `factory-basics`, `story-map-status` and the hosting skill named there first (e.g. `rails-render-hosting`).

There are two gos, one for each part. A go for the merge is not a go for production.

## Part 1: merge to staging (first go, or green CI)

1. Check before merging: the go came from the right person (or `docs/factory.md` sets "Merge to staging: on green CI"), CI is green, no conflicts, new environment variables are filled on staging (ask if unsure; you cannot read values).
   **Guardrails for the standing go** (without them, ask for a go as usual):
   - At most one card on staging that is not yet accepted. If one is waiting, this card waits too: staging is the way to production, and an unaccepted card would block or ride along with the next release.
   - No new environment variables and no migration that deletes or reshapes data. Those need a person's go.
   - Name the standing go in the merge message and in the thread.
2. Merge with the merge style from `docs/factory.md`; name who gave the go in the merge message.
3. Wait for the staging deploy (hosting skill: deploy is live on the merge commit).
4. Issue → **Ready for Review** now that the change is live on staging, not earlier. In the thread, gist first: what is on staging now, the staging URL, what to check.

## Acceptance on staging

- Check the host after the first test (events, memory, logs), not only the person's impression: a crash or restart may not show in the browser.

- First reaction from an acceptor → **In Review**.
- Rejected → fix (back to `implement`, or `to-spec` if the spec must change) or revert on `main`. Production is untouched.
- Clear yes → **Ready for Release**; say in the thread that it waits for the go to go live.

## Part 2: production (second go)

1. Go from the right person → **In Release**.
2. Production only ever **fast-forwards** to a commit that is on `main` (the hosting skill has the exact check). Never a commit of its own on `production`, never a force-push. Variables needed at boot must be filled on production first.
3. Check the production deploy is live on that commit and the first requests succeed.
4. **Done**: card green with "live since <date>", issue Done, a short note in the thread with the live URL.
5. **Tag** in the format from `docs/factory.md`, if the project tags releases. If the session cannot push tags, give the person the exact command and verify it afterwards.

Several accepted cards may sit on staging and go live together; name all of them in the thread. When in doubt, release card by card.

## Never

Merge or release without the go from the role that gives it; treat a pointer, an emoji or someone else's yes as that go; force-push; trigger a deploy or change hosting settings without an okay.
