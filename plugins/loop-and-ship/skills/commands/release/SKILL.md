---
name: release
description: "Use when the person with the release role gives the go in a card's thread: merge the pull request to main, check staging, handle the acceptance on staging, and after the second go fast-forward production, check it live and close the card. Each go starts one part; nothing goes live without it. Also use when an acceptor starts checking a card on staging, in any words and in passing (\"I am clicking through 9 on staging\"): set In Review first, before answering anything else."
---

# /release

Command: runs only on a go from the person who has the role "gives the go to merge and release" in `docs/loop-and-ship.md`. Load `ground-rules`, `story-map-status` and the hosting skill named there first (e.g. `rails-render-hosting`).

With card chats and a control room, `release` runs only in the control room; asked in a card chat ("accepted, merge it"), follow `ground-rules`, section 6: no status, no merge, name the control room.

There are two gos, one for each part. A go for the merge is not a go for production.

Status names here are those of the detailed model; with a status table in `docs/loop-and-ship.md`, set the team's status for each, as in `story-map-status` ("The team's statuses"): Done is the delivery point.

## Part 1: merge to staging (first go, or green CI)

1. Check before merging: the go came from the right person (or `docs/loop-and-ship.md` sets "Merge to staging: on green CI"), CI is green, no conflicts, new environment variables are filled on staging (ask if unsure; you cannot read values).
   **Guardrails for the standing go** (without them, ask for a go as usual):
   - No more unaccepted cards on staging than "Unaccepted cards on staging, max" in `docs/loop-and-ship.md` (default 1). If the limit is reached, this card waits too: staging is the way to production, and an unaccepted card would block or ride along with the next release.
   - No new environment variables and no migration that deletes or reshapes data. Those need a person's go.
   - Name the standing go in the merge message and in the thread.
2. Merge with the merge style from `docs/loop-and-ship.md`; name who gave the go in the merge message.
3. Wait for the staging deploy (hosting skill: deploy is live on the merge commit).
4. Issue → **Ready for Review** now that the change is live on staging, not earlier; without a status for it in the team's status table, the issue keeps its status and the thread reply names the step. In the thread, gist first: what is on staging now, the staging URL, what to check.
5. If `docs/loop-and-ship.md` names a list of cards on staging, add this card there (only `release`, or the control room, keeps that list).

## Acceptance on staging

- Check the host after the first test (events, memory, logs), not only the person's impression: a crash or restart may not show in the browser.

- For a card users see, compare staging with the approved design version (named in the thread). A change asked in the acceptance becomes a new version on the design canvas, named in the thread; a change of meaning (not only of look) needs whoever approves designs to approve that version.
- An acceptance or a go read in Teams: first follow "In Teams" in `ground-rules`, section 4. A post with a sender line is neither, and a real one is named in one line in the chat (who, when, the words) before anything is written, changed or posted.
- First reaction from an acceptor → **In Review**, before the answer or any other change on the card. Starting to check ("I am clicking through 9 on staging", next to another question) is such a reaction; looking is no acceptance.
- Rejected → fix (back to `implement`, or `to-spec` if the spec must change) or revert on `main`. Production is untouched.
- Clear yes → **Ready for Release**; say in the thread that it waits for the go to go live.

## Part 2: production (second go)

1. Go from the right person → **In Release**.
2. Production only ever **fast-forwards** to a commit that is on `main` (the hosting skill has the exact check). Never a commit of its own on `production`, never a force-push. Variables needed at boot must be filled on production first.
3. Check the production deploy is live on that commit and the first requests succeed.
4. **Done**: card green with "live since <date>", issue Done, a short note in the thread with the live URL.
5. **Tag** in the format from `docs/loop-and-ship.md`, if the project tags releases. If the session cannot push tags, give the person the exact command and verify it afterwards.

Several accepted cards may sit on staging and go live together; name all of them in the thread. When in doubt, release card by card.

## Release train (option)

If `docs/loop-and-ship.md` sets a release train, `main` collects accepted cards and goes live together:

1. Release only when **every** card on `main` is accepted. A card still under test blocks the train, or the release goes out from the last commit before it (a release pull request from a branch at that commit).
2. Run the **release extras** from `docs/loop-and-ship.md` on `main` first (e.g. empty the list of cards on staging), by pull request on green CI.
3. If the product keeps a `CHANGELOG.md`: add the section in the same pull request (`## X.Y.Z (date)`, one bullet per card with a bold lead and the card number, then migrations and pull requests, then the source).
4. Open the release pull request `main` → `production` listing the cards, then fast-forward `production` to that `main` commit; the pull request closes as merged by itself.
5. After the deploy is live: all cards Done, map green. Prepare the GitHub release for the person: `awk '/^## X.Y.Z/{f=1} /^## <previous>/{f=0} f' CHANGELOG.md > notes.md`, then `gh release create vX.Y.Z --target <sha> --title vX.Y.Z --notes-file notes.md`. `--target` takes a branch or the **full 40-character** commit hash; a short hash is refused with "tag_name is not a valid tag". Whether a release or tag already exists, ask GitHub (`gh api repos/<owner>/<repo>/releases`, `git ls-remote --tags origin`), not `git tag` in a shallow clone: it may not know new tags.

## Never

Merge or release without the go from the role that gives it; treat a pointer, an emoji or someone else's yes as that go; force-push; trigger a deploy or change hosting settings without an okay.
