# Digital product factory: <product name>

Configuration for the `digital-product-factory` skills in this repo. Written by `/setup-factory`; edit by hand or run it again. No secrets in this file.

## People

Accountabilities, not job titles: who holds each one is the team's working agreement. One person, several people or the whole team; for a shared one, say how it decides.

| Role | Who |
|---|---|
| Starts each step | <name(s)> |
| Product owner accountability (priority, impact) | <a person / the team together / a person with the team>; decides by <e.g. the person after hearing the team, agreement in the refinement thread> |
| Approves specs | <name(s)> |
| Accepts on staging | <name(s)> (customer-facing text: <name(s)>) |
| Gives the go to merge and release | <name> (standing gos below take precedence for their step) |
| Merges and releases after the go | <the agent / name> |
| Merge to staging | <on green CI / after the go> |
| Standing go: spec | <when a card reaches Ready for Delivery / after a go> |
| Standing go: implement | <after the spec approval / after a go> |
| Technical cards without spec review | <allowed, approver waives it per card / no> |
| Unaccepted cards on staging, max | <1 (default) / number> |
| WIP limit in refinement | <number of cards, or none> |
| WIP limit in delivery | <number of cards, parallel agents or card chats, or none yet> |
| Agents or chats | <background agents (names) / standing card chats and a control-room chat / one chat> |
| Sets release tags | <the agent / name> |

Address line in posts: `(<name(s)>)`. Agent messages start with `[Claude via <name>]`.

## Story map

| | |
|---|---|
| Tool | <Miro / other> |
| Board | <URL> |
| Frame | <frame title> (<frame id>) |
| Bands (slices) | <band> = milestone "<milestone>"; <band> = milestone "<milestone>" |
| Columns (steps) | <column names>; non-functional column: <name> |
| Card title | `NN - Short title` |
| Card number | <taken from the tracker issue / counted on card NN> |
| Order of work | <slices top to bottom, within a slice columns left to right, within a column from the top (default) / within a slice by impact ÷ effort, rank in the description / other> |
| Colors | live `#8fd14f`, in progress `#ff8c00`, open `#c4c4c4`, open question pink |
| Layout notes | <band y-ranges, card size, anything the agent must know to place cards> |

## Tracker

| | |
|---|---|
| Tool | <Linear / GitHub Issues / other> |
| Team / project | <team (KEY)>, project <id> |
| Issue key in commits | `Linear: <KEY>-NN` |
| Labels | non-functional: "<label>"; open question: "<label>"; bug: "<label>" |
| Statuses | see below; all must exist in the tracker |

Statuses in order (waiting / active): Backlog, Ready for Refinement, In Refinement, Ready for Delivery, In Specification, Ready for Spec Review, In Spec Review, Ready for Development, In Development, Ready for Review, In Review, Ready for Release, In Release, Done, Canceled.
<Note any status the team leaves out or renames.>

## Flow dashboard

Read by `/flow-dashboard`. Leave the section out if the product has no dashboard yet.

| | |
|---|---|
| Dashboard | <artifact link>; seen by <the team / the organization / only the owner> |
| Commitment point | <In Specification (default)>; changed on <date>: before that <status> |
| Active in delivery | <In Specification, In Spec Review, In Development, In Review, In Release (default)> |
| Discovery | <Ready for Refinement, In Refinement (default)>; active: <In Refinement> |
| Renamed statuses | <old name → new name, from <date>, or none> |
| Card number | <the issue number / the number at the start of the title> |
| Bands first | <e.g. Walking Skeleton, then Smallest shippable version>; last: <inbox band> |
| Headline | <e.g. progress toward the MVP band "<name>"> |
| Cumulative flow interval | <15 minutes / 1 hour / 1 day> |
| Unit | <minutes / days> |
| Percentile lines | <50 and 85 % of the delivery times of done cards / none> |
| History reliable since | <date, or "start"> |
| Refresh | <when a person asks / scheduled task "<name>"> |

## Chat

| | |
|---|---|
| Tool | <Slack / other> |
| Channels | refinement: <#channel (id)>; specs, review, release: <#channel (id)>; team decisions: <#channel (id)> |
| Thread rule | one short post per card, everything else in its thread |
| Thread reply opener | <e.g. `_The gist:_`> |

## Code and environments

| | |
|---|---|
| Repo | <owner/repo> |
| Stack skills | <e.g. digital-product-factory:rails-development, digital-product-factory:rails-render-hosting> |
| Branch per card | `feature/NN-short-name` from `main` |
| Merge style | <merge commit / squash / rebase> |
| Staging | branch `main`, <URL>, service <id> |
| Production | branch `production` (fast-forward only), <URL>, service <id> |
| Release | <card by card: fast-forward per card / release train: `main` collects accepted cards, release pull request `main` → `production`> |
| Release extras | <product steps before or after a release, e.g. empty the staging card list> |
| Tags | <`card-NN` on the released commit / `vX.Y.Z` with `CHANGELOG.md` and a GitHub release> |
| Agents | <e.g. .claude/agents/spec.md, .claude/agents/implement.md> |

## Team memory

| | |
|---|---|
| Location | <e.g. folder `product/` in the claude.ai project "<name>", or `docs/memory/` in this repo> |
| Files | `context.md`, `decisions.md`, `open-questions.md` (or the names this team uses) |
| Lock file | <path> |
| Decisions channel | <#channel (id)> |

## Language

Cards, posts and specs in <language>. Code and commit messages in <language>.

## Project rules

<Anything this product adds to the factory rules, e.g. who must approve customer-facing text, blocked hosts, cost notes.>
