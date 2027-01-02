# Loop and Ship: Loop and Ship

Configuration for the `loop-and-ship` skills in this repo: the factory manages itself. Written by `/loop-and-ship:setup` on 2026-12-07; edit by hand or run it again. No secrets in this file.

## People

Accountabilities, not job titles: who holds each one is the team's working agreement. One-person setup: Sven holds every accountability.

| Role | Who |
|---|---|
| Starts each step | Sven Kräuter |
| Product owner accountability (priority, impact) | Sven Kräuter; decides alone after hearing the agent in refinement |
| Approves designs | Sven Kräuter |
| Approves specs | Sven Kräuter |
| Accepts | Sven Kräuter, on the pull request (diff and eval results); there is no staging |
| Gives the go to merge and release | Sven Kräuter |
| Merges and releases after the go | Merge: Sven, or the agent after his explicit go. Release: the control room after Sven's go to release (card 196; see Production and Release under Code and environments) |
| Merge to staging | n/a (no staging); merge to `main` only after the go. `main` is not live |
| Standing go: spec | Ready for Delivery: when the card chat takes the next card by rank, its spec starts without a separate go, within the WIP limit in delivery (decided 2026-12-11, card chat #69). Spec approval, design approval and acceptance stay with Sven |
| Standing go: implement | after the spec approval, within the WIP limit in delivery: an approval of the spec is the go to build (as the README's workflow shows it, "Spec looks good, go build it"); "approved, but hold" stops it (decided 2026-12-11, card chat #69) |
| Technical cards without spec review | allowed, Sven waives it per card (e.g. pure wording, README, CHANGELOG) |
| Unaccepted cards on staging, max | n/a (no staging) |
| WIP limit in refinement | none |
| WIP limit in delivery | at most 3 cards from In Specification to In Development, in any number of card chats; the standing go for the spec starts only below it. Pull by type (Sven, control room, 2026-12-13): at most 2 of them are cards with evals (a card whose spec is eval cases); the third place goes only to a card without evals (settings, docs, landing page). Reason: on 2026-12-13 three cards with evals waited for eval runs on Sven's Mac at the same time. Holds from the next pull on; cards already in delivery stay. Experiment since 2026-12-12 (Sven, control room), review on 2026-12-19 with the flow dashboard: if waiting in Ready for Spec Review or Ready for Review grows, back to 2 |
| WIP limit in review and release | at most 2 cards from Ready for Review to In Release. Full means release: a release costs a few commands, so accepted cards do not wait for others; bundle only cards that depend on each other, and name the dependency on the card (Sven, control room, 2026-12-12) |
| Agents or chats | one control-room chat (claude.ai project "Loop and Ship") and any number of standing card chats; the WIP limit in delivery counts cards, not chats |
| Sets release tags | the control room, after Sven's go to release (card 196); where the session cannot create tags or releases, Sven runs the command it gives |

Address line in posts: `(Sven)`. Agent messages start with `[Claude via Sven]`.

## Design

| | |
|---|---|
| Canvas | Design artifact in claude.ai (versions and comments); the landing page, its style guide and their drafts: https://claude.ai/artifact/3sDkU6A8m7ppRmuHvqBwW6 |
| Design skill | frontend-design; copy checked with Humanizer |

## Story map

| | |
|---|---|
| Tool | Miro |
| Board | https://miro.com/app/board/uXjVEFBXO_k=/ ("Loop and Ship Story Map") |
| Frame | Loop and Ship Story Map (3458764692744707965) |
| Bands (slices) | Public launch = milestone "Public launch" (everything before the repo goes public: license, install walkthrough, zip download, skills.sh badge); Team adoption = milestone "Team adoption"; Later = milestone "Later" |
| Columns (steps) | Install, Setup, Refine, Spec, Build, Release, Ask; non-functional column: Foundations (license, agent-neutral wording, cost) |
| Card title | `NN - Short title` |
| Card number | taken from the GitHub issue number (issues and pull requests share one counter, so numbers have gaps) |
| Order of work | **Current slice first:** no card from a lower band is pulled while the band above has open cards (Sven, 2026-12-13). **Within a slice by impact ÷ effort** (option "Order by impact and effort" in `story-map-status`), both on Fibonacci 1, 2, 3, 5, 8, 13, which deviates from the skill's scales (see 33); the rank stands in the first lines of each card and issue; ties go to the card that unlocks more; a card never ranks before one it needs. Unranked cards come after ranked ones, then by position (slices top to bottom, columns left to right, from the top). Team memory keeps no order (from 112). Card 129. **Classes of service for bugs** (label `bug`; Sven, control room, 2026-12-18, card 167): *Expedite:* live is broken for users (install or setup fails, a page cannot be used, data or privacy at risk); pulled at once, before everything and across bands, and may exceed the WIP limit in delivery by 1; one expedite at a time. *Bug:* live works, but something is wrong or looks broken; before every feature card of its band, within the WIP limits; among bugs by impact ÷ effort; its first line says "Bug class" instead of a rank number, so the features' ranks stay as they are. *Feature:* everything else, ordered as above |
| Colors | live `#8fd14f`, in progress `#ff8c00`, Ready for Delivery `#2d9bf0` (card 172: ready cards stand out; recolor in the same step as each status change), open `#c4c4c4`, open question pink (also when ready) |
| Pull order stickers | Every open card of the band being pulled (now Public launch) carries a sticker with its place in the pull order, 01, 02, ..., counted by rank among the band's open cards; done and canceled cards carry none. Look: a Miro shape 48 x 32, fill `#141b34`, white bold text 20 px, at the card's top-right corner (x = card x + 280, y = card y - 14). Whoever changes a rank, closes a card or adds one to the band (usually the control room) renumbers them in the same step as the ranks in the descriptions. A sticker does not move with its card: after moving a card by hand, move its sticker too (card 176). Renumbering keeps one sticker per open card: a sticker freed by a closed card is deleted without asking (Sven, 2026-12-18 21:49, card 182). |
| Layout notes | Frame-relative coordinates, frame 3184 x 3386 (card 182, 2026-12-18). Column x (card left edge, cards 320 wide): Install 336, Setup 688, Refine 1040, Spec 1392, Build 1744, Release 2096, Ask 2448, Foundations 2800. Live area on top (closed cards of Public launch, done green or canceled grey; a label, no lane) y 240-1481: done cards leave the band for it, in their column; when a column is full, grow it like a band. Bands (faint blue lanes, label top-left): Public launch y 1493-1877, Team adoption y 1908-2733, Later y 2765-3341. Cards 320 wide; 88 high with a one-line title, 111 with two lines. First card at band top + 96 (the band label sits above), each next one 20 below the previous card's bottom edge (read the heights from the board). More cards: make the band and the frame taller and move the bands below |

## Tracker

| | |
|---|---|
| Tool | GitHub Issues in this repo |
| Team / project | `5v3n/loop-and-ship`; slices as milestones |
| Issue key in commits | `Refs #NN` in commits and pull requests. `Closes #NN` only fires on the default branch (`production`), so the released issues are closed at release |
| Labels | non-functional: "non-functional"; open question: "question"; bug: "bug"; expedite: "expedite", always with "bug" (card 167); on the map the description starts with "Expedite" |
| Statuses | as labels `status: <Status>`, exactly one per open issue (they lead); GitHub's own issue status mirrors them coarsely (table below). The agent sets both via the REST API |

Statuses in order, as labels (the detailed model; see `story-map-status`, "The team's statuses"):

| Status | Status category | Kanban term | Queue / activity |
|---|---|---|---|
| Backlog | captured | first status |  |
| Ready for Refinement | in discovery |  | queue |
| In Refinement | in discovery |  | activity |
| Ready for Delivery | ready for delivery | input queue | queue |
| In Specification | in delivery | commitment point | activity |
| Ready for Spec Review | in delivery |  | queue |
| In Spec Review | in delivery |  | activity |
| Ready for Development | in delivery |  | queue |
| In Development | in delivery |  | activity |
| Ready for Review | in review | Ready for Review | queue |
| In Review | in review |  | activity |
| Ready for Release | in review |  | queue |
| In Release | in review |  | activity |
| Done | done | delivery point |  |
| Canceled | canceled | discard / abort |  |

GitHub's own issue statuses (public preview since 2026-11-23) know only Backlog, Todo, In progress, In review, Done, Not planned and Duplicate, too coarse for waiting and active. Hence the labels lead, and the agent mirrors each label change into GitHub's status in the same step (`PATCH /repos/{owner}/{repo}/issues/{n}` with `status`, header `X-GitHub-Api-Version: 2026-03-10`; list: `GET /repos/{owner}/{repo}/planning-statuses`):

| Label `status: …` | GitHub status |
|---|---|
| Backlog, Ready for Refinement, In Refinement | Backlog |
| Ready for Delivery | Todo |
| In Specification, Ready for Spec Review, In Spec Review, Ready for Development, In Development | In progress |
| Ready for Review, In Review, Ready for Release, In Release | In review |
| Done | Done (closes the issue, `state_reason` completed) |
| Canceled | Not planned (closes the issue, `state_reason` not_planned) |

GitHub sets a status by itself in a few cases (new issues get Backlog; assigning someone while a linked pull request is ready for review moves an issue to In review); after such a change the label still decides. Flow metrics come from the label events of each issue (`GET /repos/{owner}/{repo}/issues/{n}/events`).

## Flow dashboard

Read by `/flow-dashboard` (card 83).

| | |
|---|---|
| Dashboard | https://claude.ai/artifact/7F8EB4fk4ZysRCG69e2Ne2; seen by only the owner (Sven) |
| Commitment point changes | none; the commitment point itself, the active statuses and discovery come from the status table under "Tracker" |
| Renamed statuses | none |
| Bands first | Public launch, then Team adoption, then Later; last: none (no inbox band) |
| Headline | progress toward the band "Public launch" |
| Cumulative flow interval | 15 minutes (since 2026-12-12: hourly samples hid cards that passed a status within the hour, e.g. 3 cards in delivery at once) |
| Unit | minutes |
| Percentile lines | 50 and 85 % of the delivery times of done cards; left out while the history is not reliable |
| History reliable since | 2026-12-12 15:35 Berlin time (Sven's status check; before it, statuses were often set after the work) |
| Refresh | when a person asks; without a person: card 93 (flow dashboard refreshes without a person) |

## Chat

| | |
|---|---|
| Tool | GitHub issue comments (no Slack or Teams for this product); talk with Sven in the control-room chat |
| Channels | refinement, specs, review, release: the card's issue; team decisions: the control-room chat |
| Thread rule | the issue is the card's one post; everything else goes into its comments |
| Thread reply opener | `_The gist:_` |

## Code and environments

| | |
|---|---|
| Repo | `5v3n/loop-and-ship` |
| Stack skills | `loop-and-ship:github-pages-hosting` for the landing page in `site/` (card 67); this product uses the skill's next stage, a `production` branch that is also the default branch (see Production). `skill-creator` for evals: skills are Markdown, their specs are evals (see Project rules) |
| Branch per card | `feature/NN-short-name` (or `docs/`, `fix/`) from `main` |
| Merge style | merge commit |
| Staging | none: `main` collects the merged cards and reaches nobody |
| Preview | `bin/preview <branch>` shows the landing page as pushed to that branch at http://localhost:3000, always this port; the checkout stays as it is. Without a branch: the checkout. Every Ready for Review reply for the landing page carries this command, to run in your clone of the repository, without a path from a person's computer (cards 274 and 297) |
| Production | branch `production`, the default branch: claude.ai (personal and organization) and Claude Code install from it. Fast-forward only, protected: after Sven's go to release, the control room fast-forwards it to the accepted commit on `main`, never a force-push, never a commit of its own (card 196). The go stays with Sven: no standing go for `production` |
| Release | release train: `main` collects merged cards. A release as soon as accepted cards are on `main` and users get something from them ("full means release", see WIP limit in review and release); cards without a user-facing change (e.g. an eval fixture) ride along with the next one. Version and CHANGELOG on `main` (by pull request), then, after Sven's go to release, the control room fast-forwards `production` to that commit, checks the deploy (the Pages run on `production` for the landing page) and closes the released issues (status Done); for a plugin release it also creates the tag and the GitHub release `vX.Y.Z` on it, with the CHANGELOG section as notes. If the Pages run fails all the same, start a fresh one (`gh workflow run pages.yml --ref production`), never a re-run of the failed one (card 263) |
| Release extras | the control room runs the release from its own clone, never from Sven's working copy (no `git checkout`, no `git pull` there); where the session cannot push or create a release, it says so and gives Sven the commands, as before: `git fetch origin main && git push origin <full 40-character merge sha>:production`, `git show <sha>:CHANGELOG.md \| awk '/^## X.Y.Z/{f=1} /^## <previous>/{f=0} f' > notes.md` and `gh release create vX.Y.Z --target <sha> --title vX.Y.Z --notes-file notes.md`, then checks the result |
| Tags | `vX.Y.Z`, with `CHANGELOG.md` and a GitHub release |
| Agents | none; card chats instead |

## Team memory

| | |
|---|---|
| Location | `docs/memory/` on the branch `main` of the private repo `5v3n/loop-and-ship-memory` (card 191: team memory is not public and left this repo before it opened; git replaces the lock, see `team-memory`) |
| Files | `context.md`, `decisions.md`, `open-questions.md` |
| Lock file | none: git; on a rejected push fetch, re-apply, push again, never force |
| Decisions channel | the control-room chat (one-person setup) |

## Language

Issues, comments, cards and scenarios in English. Code, skills, docs and commit messages in English. Sven and the agent talk in German in the chat.

## Chat start

Every chat in this project takes the chat start in `ground-rules` before its first answer, on any model; the claude.ai project instruction "Loop and Ship" only points here (cards 110 and 113). Product addition: read this file from `main`; `production` is the default branch and lags behind. For the team memory, attach `5v3n/loop-and-ship-memory` without cloning, next to this repo (card 191); a chat without access to it says so and fills nothing from memory.

## Project rules

- **Never directly on `main` or `production`:** branch from `main`, pull request to `main`, Sven merges (or the agent after his explicit go). GitHub proposes `production` as the target of a new pull request: always change it to `main`.
- **Settings from `main`:** `production` is the default branch, so a fresh clone and the GitHub API without `ref` give the released state. Read `docs/loop-and-ship.md` and the team memory's sources from `main` (e.g. `gh api repos/5v3n/loop-and-ship/contents/docs/loop-and-ship.md?ref=main`).
- **Every skill change** raises the version in `plugins/loop-and-ship/.claude-plugin/plugin.json` (patch for wording, minor for new behaviour, major for breaking renames) and adds a section to `CHANGELOG.md` in the same pull request.
- **Spec = eval.** For a skill card the failing spec is one or more eval cases in `evals/<skill>/<case-name>/` (`case.yaml`, `prompt.md`, `graders/`, input files in `files/` placed by `place-files.sh`), in the layout `skill-creator` writes and `claude plugin eval` runs. At the top of the repository, not in the plugin: a marketplace installs the plugin's whole folder, and people get only what they use (card 250). `bin/eval` puts plugin and cases together when they run; it is the one way to run them. Run: see README, "Evals". Red = the skill text on `main` fails the graders; green = the branch's skill text passes them. The eval commit comes before the skill change and is approved first (see `story-first`).
- **Evals before the merge.** Nothing is merged into `main` before the card's evals are green on the branch and Sven has accepted the pull request. The pull request reports the eval results (pass rate with and without the change). `production` is the second gate: nothing reaches users before Sven's go to release, after which the control room fast-forwards it.
- **Eval pre-flight before any eval request to Sven** (from #52, Kaizen; card chat 2, 2026-12-12: paid green runs tested 0.14.0 because the commit was never pushed, and a case with an invalid grader dropped out silently): before asking Sven to run evals on his Mac, (1) the local branch equals the pushed branch (`git status` clean, no commits ahead of `origin`), (2) the version in `plugin.json` is the one the pull request names, (3) every case loads on exactly the pushed commit: `bin/eval` checks this itself with a free validation run (`--max-cost-usd 0`) and stops at every case that does not load; in a cloud session, run `bin/eval <NN> <branch> --trust-plugin --max-cost-usd 0` before asking (without a terminal, nobody can answer the question whether to trust the plugin). Name the commit hash in the request.
- **Evals with `bin/eval`, never in a shared working copy** (from #52, Kaizen; 2026-12-12, 16:51: release commands from the control room ran `git checkout main` in Sven's checkout while a card chat's red pilot ran in it, and two arms of the run were lost). `bin/eval <NN> <branch> [flags]` runs a card's evals in a git worktree of its own, next to the repo (`../worktrees/<NN>`, or `$LOOP_AND_SHIP_WORKTREES/<NN>`), at the commit pushed to that branch, and makes the free validation run (pre-flight step 3) before the paid one; a case that does not load stops it. On Sven's Mac the worktrees land in `~/Dropbox/Claude/Digital Product Factory/worktrees/<NN>`, readable through the device bridge. An eval request to Sven names the `bin/eval` call with its flags. Release commands never check out or pull (see "Release extras").
- **Lessons from products** (e.g. PhoDoodle3000, Team-Scan) come as a pull request with `Source: <product>` in the CHANGELOG. Before the merge, check them critically: contradictions with central rules, product-specific values that belong in a product's `docs/loop-and-ship.md`, and the same names everywhere.
- **Rules for posts and threads** live only in `ground-rules`, section "Talk in the chat". Commands only name their step.
