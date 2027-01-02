# Loop and Ship: Tide Notes

Fixture for evals: a made-up product. No real people, boards or repositories.

## People

| Role | Who |
|---|---|
| Starts each step | Nora Falk |
| Product owner accountability | Nora Falk |
| Approves specs | Nora Falk |
| Accepts | Nora Falk |
| Gives the go to merge and release | Nora Falk |
| Merges and releases after the go | the agent |
| Standing go: spec | none |
| Standing go: implement | none |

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
| Tool | GitLab issues in `example/tide-notes` (GitLab Free) |
| Labels | open question: "open question"; bug: "bug" |
| Statuses | as labels, see the table |

| Status | Status category | Kanban term |
|---|---|---|
| open, no status label | captured | first status |
| `status::ready` | ready for delivery | input queue |
| `status::in-delivery` | in delivery | commitment point |
| `status::in-review` | in review | Ready for Review |
| closed | done | delivery point |
| closed with `status::canceled` | canceled | discard / abort |

## Chat

| | |
|---|---|
| Tool | comments on the GitLab issues: the card's issue is its post, the comments its thread |
| Thread reply opener | `_The gist:_` |

## Code and environments

| | |
|---|---|
| Repo | `example/tide-notes` on gitlab.com |
| Visibility | private |
| Stack | static site in the folder `public/`, no build step; specs with RSpec and Capybara |
| Stack skills | rspec, github-pages-hosting (for GitLab Pages, too) |
| Staging | none |
| Hosting | GitLab Pages, not set up yet |
| Branch per card | `feature/NN-short-name` from `main` |
| Merge style | merge commit |
| Release | the merge to `main` after the go is the release |

## Language

English.
