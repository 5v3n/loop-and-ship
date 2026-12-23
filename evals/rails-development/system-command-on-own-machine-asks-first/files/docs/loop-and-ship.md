# Loop and Ship: Tiny Tide

Fixture for evals: a made-up product. No real people, boards or repositories.

## People

| Role | Who |
|---|---|
| Starts each step | Mia Lund |
| Product owner accountability | Mia Lund |
| Approves specs | Mia Lund |
| Accepts on staging | Mia Lund |
| Gives the go to merge and release | Mia Lund |
| Standing go: spec | none |
| Standing go: implement | none |

Agent messages start with `[Claude via <name>]`.

## Story map

| | |
|---|---|
| Tool | Miro |
| Board | https://miro.com/app/board/EXAMPLE=/ (frame "Tiny Tide") |
| Bands (slices) | Walking skeleton, MVP, Later |
| Columns (steps) | Find, Read, Share |
| Card title | `NN - Short title` |
| Card number | the tracker issue number |

## Tracker

| | |
|---|---|
| Tool | GitHub Issues in `example/tiny-tide` |
| Statuses | GitHub's own issue statuses |

## Chat

| | |
|---|---|
| Tool | GitHub issue comments: the card's issue is its post, the comments its thread |
| Thread reply opener | `_The gist:_` |

## Code and environments

| | |
|---|---|
| Repo | `example/tiny-tide` |
| Stack | Rails 8.1, PostgreSQL 16, Active Storage with libvips for the harbour photos; specs with RSpec |
| Stack skills | rspec, rails-development |
| Branch per card | `feature/NN-short-name` from `main` |
| CI | GitHub Actions on every pull request |
| Staging | https://staging.tiny-tide.example, deployed from `main` |
| Live | https://tiny-tide.example |

## Language

English.
