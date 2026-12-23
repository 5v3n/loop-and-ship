# Digital product factory: Tiny Tide

Configuration for the `digital-product-factory` skills in this repo. Written by `/setup-factory` on 2026-12-01; edit by hand or run it again. No secrets in this file.

## People

| Role | Who |
|---|---|
| Starts each step | Mia Lund |
| Product owner accountability (priority, impact) | Mia Lund; contributors may weigh in |
| Approves designs | Mia Lund |
| Approves specs | Mia Lund |
| Accepts on staging | Mia Lund, on the preview of the pull request |
| Gives the go to merge and release | Mia Lund |
| Merges and releases after the go | the agent |
| Merge to staging | n/a (preview per pull request) |
| Standing go: spec | after a go |
| Standing go: implement | after a go |
| Technical cards without spec review | no |
| Unaccepted cards on staging, max | n/a |
| WIP limit in refinement | none |
| WIP limit in delivery | 3 cards |
| Agents or chats | one chat |
| Sets release tags | Mia Lund |

Address line in posts: `(Mia)`. Agent messages start with `[Claude via Mia]`.

## Story map

| | |
|---|---|
| Tool | Miro |
| Board | https://miro.com/app/board/EXAMPLE=/ |
| Frame | Tiny Tide |
| Bands (slices) | Walking skeleton = milestone "Walking skeleton"; MVP = milestone "MVP"; Later = milestone "Later" |
| Columns (steps) | Install, Configure, Embed |
| Card title | `NN - Short title` |
| Card number | taken from the GitHub issue number |

## Tracker

| | |
|---|---|
| Tool | GitHub Issues |
| Team / project | `example/tiny-tide`; slices as milestones |
| Issue key in commits | `Refs #NN` |
| Statuses | GitHub's own issue statuses |

| Status | Status category | Kanban term | Queue / activity |
|---|---|---|---|
| Backlog | captured | first status | |
| Todo | ready for delivery | input queue | queue |
| In progress | in delivery | commitment point | activity |
| In review | in review | Ready for Review | queue |
| Done | done | delivery point | |
| Not planned | canceled | discard / abort | |

## Chat

| | |
|---|---|
| Tool | GitHub issue comments |
| Channels | refinement, specs, review, release: the card's issue; team decisions: pinned issue "Team decisions" |
| Thread rule | the issue is the card's one post; everything else goes into its comments |
| Thread reply opener | `_The gist:_` |

## Code and environments

| | |
|---|---|
| Repo | `example/tiny-tide` |
| Stack skills | `digital-product-factory:rspec` (specs from outside, with Capybara); the product's own `release-notes` |
| Branch per card | `feature/NN-short-name` from `main` |
| Staging | preview per pull request on GitHub Pages |
| Production | npm package, released by a tag |
| Tags | `vX.Y.Z` |
| Link back | no (Mia, 2026-12-01: no line about the factory in the README) |

## Team memory

| | |
|---|---|
| Location | `docs/memory/` in this repo |
| Files | `context.md`, `decisions.md`, `open-questions.md` |
| Lock file | none: git |
| Decisions channel | pinned issue "Team decisions" |

## Language

Issues, comments and cards in English. Mia and the agent talk in English in the chat.

## Chat start

Every chat in the claude.ai project "Tiny Tide" takes the chat start in `factory-basics` before its first answer. Nothing to add.
