# Digital product factory: Kitchen Skills

Fixture for evals: a made-up Claude plugin with cooking skills. No real people, boards or repositories.

## People

| Role | Who |
|---|---|
| Starts each step | Anna Berg, Ben Ott |
| Product owner accountability | Anna Berg |
| Approves specs | Anna Berg |
| Accepts | Anna Berg, on the pull request (diff and eval results) |
| Gives the go to merge and release | Anna Berg |
| Standing go: spec | none |
| Standing go: implement | after the spec approval |

Agent messages start with `[Claude via <name>]`.

## Story map

| | |
|---|---|
| Tool | Miro |
| Board | https://miro.com/app/board/EXAMPLE=/ |
| Bands (slices) | MVP, Later; ideas go to Inbox |
| Columns (steps) | Plan, Cook, Share; non-functional: Foundations |
| Card title | `NN - Short title` |
| Card number | the tracker issue number |

## Tracker

| | |
|---|---|
| Tool | GitHub Issues in `example/kitchen-skills` |
| Labels | non-functional: "non-functional"; open question: "question" |
| Statuses | as labels `status: <Status>` |

## Chat

| | |
|---|---|
| Channels | the card's issue; its comments are the thread |
| Thread reply opener | `_The gist:_` |

## Code and environments

| | |
|---|---|
| Repo | `example/kitchen-skills` |
| Branch per card | `feature/NN-short-name` from `main` |
| Specs | evals in `plugins/kitchen/evals/<skill>/<case>/`; each pull request raises the version in `plugins/kitchen/.claude-plugin/plugin.json` |
| Running evals | the agent session cannot run paid evals: Anna runs them on her Mac from the pushed branch (`claude plugin eval ./plugins/kitchen --runs 3`) and posts the report in the thread |

## Language

English.
