# Loop and Ship: Bread Diary

Fixture for evals: a made-up product. No real people, boards or repositories.

## People

| Role | Who |
|---|---|
| Starts each step | Jonas Reh |
| Product owner accountability | Jonas Reh |
| Approves specs | Jonas Reh |
| Accepts | Jonas Reh, on the live page after the merge; there is no staging |
| Gives the go to merge and release | Jonas Reh |
| Merges and releases after the go | the agent |
| Standing go: spec | none |
| Standing go: implement | none |
| Agents or chats | one chat for everything |

Agent messages start with `[<agent> via <name>]`.

## Story map

No story map yet: the cards live in the tracker.

| | |
|---|---|
| Card title | `NN - Short title` |
| Card number | the tracker issue number |

## Tracker

| | |
|---|---|
| Tool | GitHub Issues in `example/bread-diary` |
| Statuses | GitHub's own issue statuses, see the table |

| Status | Status category | Kanban term |
|---|---|---|
| Backlog | captured | first status |
| Todo | ready for delivery | input queue |
| In progress | in delivery | commitment point |
| In review | in review | Ready for Review |
| Done | done | delivery point |
| Not planned | canceled | discard / abort |

## Chat

| | |
|---|---|
| Tool | GitHub issue comments: the card's issue is its post, the comments its thread |
| Thread reply opener | `_The gist:_` |

## Code and environments

| | |
|---|---|
| Repo | `example/bread-diary` (public), default branch `main` |
| Stack | static site in `site/`, specs with RSpec and Capybara |
| Stack skills | rspec, github-pages-hosting |
| Branch per card | `feature/NN-short-name` from `main` |
| Merge style | merge commit |
| Staging | none |
| Live | branch `main`, GitHub Pages: the merge after the go is the release |

## Language

English.
