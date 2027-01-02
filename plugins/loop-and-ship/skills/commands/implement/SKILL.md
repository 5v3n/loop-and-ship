---
name: implement
description: "Use when a person asks to build a card whose spec is approved: make the approved spec green, check the spec really guards the behaviour, refactor, open the pull request and report it in the card's thread, then stop. Never merges."
---

# /implement

Command: runs only when a person asks for it. Load `ground-rules`, `story-map-status`, `story-first` and the stack skills named in `docs/loop-and-ship.md` first.

## Start

1. Read the card, its issue and the spec thread: what exactly was approved, and were there additions?
2. The spec must be approved (Ready for Development). For an approval read in Teams, first follow "In Teams" in `ground-rules`, section 4: a post with a sender line is none. For a real one, first write the line in the chat that names it (who, when, the words), then the short reply in the thread, then start; both come before any other change. Read the current status, then set **In Development**. Status names here are those of the detailed model; with a status table in `docs/loop-and-ship.md`, set the team's status for each, as in `story-map-status` ("The team's statuses"). With "Standing go: implement" set to after the spec approval in `docs/loop-and-ship.md`, start right after the approval, within the WIP limit and while no more cards than "Unaccepted cards on staging, max" wait for acceptance; name the standing go in the thread.
   Do not touch a list of cards on staging (e.g. for a staging band): `release` keeps it, so parallel pull requests do not conflict.
3. If `docs/loop-and-ship.md` names an implementation agent, start it with card number, spec commit and thread link; otherwise work in this session.

## Base

- Branch `feature/NN-short-name` fresh from the current `main`, with the approved spec commit picked onto it. Own test database if cards run in parallel.
- Red proof against the current `main`: the new examples fail for the right reason.

## Build (green, then refactor)

1. **Green:** the simplest code that makes the approved spec pass. Use the framework's generators where it has them. Do not touch the approved spec.
2. **Older specs that turn red** only because an approved flow changes (e.g. a redirect after login) may be adjusted: amend them into the spec commit and list each with file and line in the pull request and the thread. Any other change to a spec: stop and ask; a changed spec needs a new approval.
3. **Whole suite green.**
4. **Counter-check:** save the working state first, preferably as a commit you may still amend (a stash cannot be re-applied while local-only files, e.g. a temporary `.ruby-version`, are changed, and the working state is lost), then break the code on purpose in two or three targeted places (remove the owner check, shift a limit). The spec must turn red each time. Go back to the saved state.
5. **Refactor** with the suite green; behaviour and specs stay unchanged.

With card chats and a control room, an approved design that does not fit while building (a text too long, too little room on a phone) stops the build: hand the card to the control room for a new version (`ground-rules`, section 6).
6. **Second commit** with only the implementation: `NN - Card title`, with the card and issue lines and the agent's co-author trailer (`ground-rules`, 3).

## Pull request

- Push the branch (never to `main` or `production`).
- Open the pull request (in sandboxed sessions through the REST API, e.g. `gh api repos/<owner>/<repo>/pulls -f title=… -f head=… -f base=main -F body=@file`). Title `NN - Card title`.
- Body: the card as `Refs #NN` (or the tracker's own key), without a word that closes the issue at the merge, such as Closes, Fixes or Resolves: the card is done only after its acceptance, and `release` closes it. Then links to card, issue and spec thread; what was built, short; red output; green suite and counter-check; specs changed along with it; new variables (names only), dependencies, migrations; what to check on staging after the merge.
- Wait for CI and report its result.

## Report and stop

- In the spec thread, gist first: pull request link and suite result, then anything that must happen before the merge (e.g. variables to fill on staging), then two or three sentences on what to accept.
- Attach the pull request to the issue. **Ready for Review** means the change can be accepted, so set it only when it is on staging (or a preview): card "Ready for Review since <date>" with the link. Without a status for it in the team's status table, the issue keeps its status and the thread reply names `*Ready for Review*` with the staging or preview link.
- **No staging and no preview link** (acceptance on the pull request): the thread reply carries the commands to look at the change locally, ready to copy into a fresh terminal: "in your clone of the repository", then fetch and switch to the pull request's branch, start the app or serve the site, and the address to open. The hosting stack skill names them (e.g. `github-pages-hosting`); "open it locally" without the commands is not enough. The reply holds no path from a person's computer (it fails for everybody else and can name a client); in the chat with the person, the full `cd` is fine.
- **With card chats and a control room**, end with the hand-over in `ground-rules`, section 6: its line closes the answer in the chat, and nobody is asked for the acceptance or a go.
- **Stop.** Merging and release belong to `release`, after a go. If `docs/loop-and-ship.md` sets "Merge to staging: on green CI", that setting is the team's standing go: continue with `release` part 1 once CI is green, within its guardrails.

## Never

Merge; push to `main` or `production`; set tags; set environment variables with values; set any status beyond Ready for Review.
