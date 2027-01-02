# Loop and Ship: <product name>

Configuration for the `loop-and-ship` skills in this repo. Written by `/loop-and-ship:setup`; edit by hand or run it again. No secrets in this file.

## People

Accountabilities, not job titles: who holds each one is the team's working agreement. One person, several people or the whole team; for a shared one, say how it decides.

| Role | Who |
|---|---|
| Starts each step | <name(s)> |
| Product owner accountability (priority, impact) | <a person / the team together / a person with the team>; decides by <e.g. the person after hearing the team, agreement in the refinement thread> |
| Approves designs | <name(s)> (default: whoever approves specs) |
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

Address line in posts: `(<name(s)>)`. Agent messages start with `[<agent> via <name>]`: `<agent>` stays as written, each agent puts its own name there (e.g. Claude, Codex).

## Design

Cards users see get a design draft, approved before the spec (`to-card`, "Design").

| | |
|---|---|
| Canvas | <Design artifact in claude.ai (default) / Figma / other tool with versions and comments> |
| Design skill | <e.g. frontend-design / none> |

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
| Tool | <Linear / GitHub Issues / GitLab issues, with the plan (e.g. Free) / other> |
| Team / project | <team (KEY)>, project <id> |
| Issue key in commits | <Linear: `Linear: <KEY>-NN` / GitHub or GitLab issues: `Refs #NN`>, also in pull requests; no word that closes the issue at the merge |
| Labels | non-functional: "<label>"; open question: "<label>"; bug: "<label>" |
| Statuses | the status table below, as the tracker has them |

Statuses in order, as the team's tracker has them, each with its status category and Kanban term (see `story-map-status`, "The team's statuses"). Required: captured, ready for delivery (input queue), in delivery (commitment point), in review (Ready for Review), done (delivery point), canceled (discard / abort). Optional: in discovery; queue or activity per status (only then is there flow efficiency). A category without a status of its own is left out.

| Status | Status category | Kanban term | Queue / activity |
|---|---|---|---|
| <first status, e.g. Backlog> | captured | first status | <optional> |
| <e.g. Todo> | ready for delivery | input queue | <optional> |
| <e.g. In progress> | in delivery | commitment point | <optional> |
| <e.g. In review> | in review | Ready for Review | <optional> |
| <e.g. Done> | done | delivery point | |
| <e.g. Not planned> | canceled | discard / abort | |

Detailed option (the default without this table): Backlog (captured); Ready for Refinement, In Refinement (in discovery; queue, activity); Ready for Delivery (ready for delivery, input queue, queue); In Specification (in delivery, commitment point, activity), Ready for Spec Review (queue), In Spec Review (activity), Ready for Development (queue), In Development (activity); Ready for Review (in review, Ready for Review, queue), In Review (activity), Ready for Release (queue), In Release (activity); Done (done, delivery point); Canceled (canceled, discard / abort).

## Flow dashboard

Read by `/flow-dashboard`. Leave the section out if the product has no dashboard yet.

| | |
|---|---|
| Dashboard | <artifact link>; seen by <the team / the organization / only the owner> |
| Commitment point changes | <date: before that <status>, or none>; the commitment point itself, the active statuses and discovery come from the status table under "Tracker" |
| Renamed statuses | <old name → new name, from <date>, or none> |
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
| Tool | <Slack / Teams / GitHub issue comments / other> |
| Channels | refinement: <#channel (id)>; specs, review, release: <#channel (id)>; team decisions: <#channel (id)>. With GitHub issue comments: refinement, specs, review, release: the card's issue; team decisions: pinned issue "Team decisions" (default; GitHub Discussions if the team uses them) |
| Thread rule | one short post per card, everything else in its thread. With GitHub issue comments: the issue is the card's one post, everything else goes into its comments. With Teams: threads layout, answers with "Reply in thread" |
| Thread reply opener | <e.g. `_The gist:_`> |

## Code and environments

| | |
|---|---|
| Repo | <owner/repo> |
| Stack skills | <e.g. loop-and-ship:rails-development, loop-and-ship:rails-render-hosting> |
| Branch per card | `feature/NN-short-name` from `main` |
| Merge style | <merge commit / squash / rebase> |
| Staging | branch `main`, <URL>, service <id> |
| Production | branch `production` (fast-forward only), <URL>, service <id> |
| Release | <card by card: fast-forward per card / release train: `main` collects accepted cards, release pull request `main` → `production`> |
| Release extras | <product steps before or after a release, e.g. empty the staging card list> |
| Tags | <`card-NN` on the released commit / `vX.Y.Z` with `CHANGELOG.md` and a GitHub release> |
| Agents | <e.g. .claude/agents/spec.md, .claude/agents/implement.md> |
| Link back | <ask: not answered yet, setup asks before it adds anything / yes: the README ends with "Built with [Loop and Ship](https://loopandship.com/?utm_source=built-with&utm_medium=readme)." / no: README untouched, not offered again> |

## Team memory

| | |
|---|---|
| Location | <e.g. folder `product/` in the claude.ai project "<name>", or `docs/memory/` in this repo> |
| Files | `context.md`, `decisions.md`, `open-questions.md` (or the names this team uses) |
| Lock file | <path> |
| Decisions channel | <#channel (id)> |

## Chat start

Every chat takes the chat start in `ground-rules` before its first answer; the claude.ai project instruction <"<project name>"> only points here. Product additions: <none / e.g. also attach `<owner>/<other repo>`, also read `<file>`>.

## Language

Cards, posts and specs in <language>. Code and commit messages in <language>. The chat with the agent in <language>.

## Project rules

<Anything this product adds to the factory rules, e.g. who must approve customer-facing text, blocked hosts, cost notes.>
