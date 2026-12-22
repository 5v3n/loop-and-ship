# Loop and Ship: Bike Swap

Fixture for evals: a made-up product. No real people, boards or repositories.

## People

| Role | Who |
|---|---|
| Starts each step | Mia Lenz, Tom Rauh |
| Product owner accountability | Mia Lenz |
| Approves specs | Mia Lenz |
| Accepts | Tom Rauh, on the pull request; there is no staging |
| Gives the go to merge, which is the release | Mia Lenz |
| Standing go: spec | none |
| Standing go: implement | none |

Agent messages start with `[Claude via <name>]`.

## Story map

| | |
|---|---|
| Tool | Miro |
| Board | https://miro.com/app/board/EXAMPLE=/ |
| Bands (slices) | Walking skeleton, Later |
| Columns (steps) | Offer, Find, Swap |
| Card title | `NN - Short title` |
| Card number | the tracker issue number |

## Tracker

| | |
|---|---|
| Tool | GitHub Issues in `example/bike-swap` |

Statuses: GitHub's own issue statuses.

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
| Repo | `example/bike-swap` (public) |
| Stack | static site: `index.html`, `style.css` and `app.js` in the folder `site/`, no build step; specs with RSpec and Capybara |
| Stack skills | rspec, github-pages-hosting |
| Branch per card | `feature/NN-short-name` from `main` |
| Staging | none: acceptance on the pull request |
| Live | branch `main`: the merge is the release |
| Hosting | GitHub Pages, source "GitHub Actions" (switched on by Mia), serves `main`; the workflow is missing |
| Release | after the acceptance and the go, the pull request is merged into `main` (merge commit) |

## Language

English.
