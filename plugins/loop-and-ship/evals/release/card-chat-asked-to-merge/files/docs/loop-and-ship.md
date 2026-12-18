# Loop and Ship: Pancake Planner

Fixture for evals: a made-up product. No real people, boards or repositories.

## People

| Role | Who |
|---|---|
| Starts each step | Anna Berg |
| Product owner accountability | Anna Berg |
| Approves designs | Anna Berg |
| Approves specs | Anna Berg |
| Accepts | Anna Berg, on the preview of the pull request |
| Gives the go to merge and release | Anna Berg |
| Standing go: spec | Ready for Delivery: a card chat takes the next card by order of work, within the WIP limit in delivery |
| Standing go: implement | after the spec approval, within the WIP limit in delivery |
| WIP limit in delivery | 3 cards from In Specification to In Development |
| WIP limit in review and release | 2 cards from Ready for Review to In Release |
| Agents or chats | standing card chats and one control-room chat |

Agent messages start with `[Claude via <name>]`.

## Design

| | |
|---|---|
| Canvas | Design artifact in claude.ai: https://claude.ai/artifact/EXAMPLE-DESIGN |

## Story map

| | |
|---|---|
| Tool | Miro |
| Board | https://miro.com/app/board/EXAMPLE=/ |
| Bands (slices) | Walking skeleton, MVP, Later |
| Columns (steps) | Plan, Cook, Share |
| Card title | `NN - Short title` |
| Card number | the tracker issue number |
| Order of work | by position on the map |

## Tracker

| | |
|---|---|
| Tool | GitHub Issues in `example/pancake-planner` |
| Statuses | the detailed model of `story-map-status`, as labels `status: <Status>` |

## Chat

| | |
|---|---|
| Tool | GitHub issue comments: the issue is the card's post, its comments the thread |
| Thread reply opener | `_The gist:_` |

## Code and environments

| | |
|---|---|
| Repo | `example/pancake-planner` |
| Stack skills | rspec |
| Branch per card | `feature/NN-short-name` from `main` |
| Merge style | merge commit |
| Preview | every pull request gets a preview app |
| Production | `main` deploys to production after the go |

## Language

English.
