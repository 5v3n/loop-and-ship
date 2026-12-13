---
name: setup-factory
description: "Use when a person asks to set up a product (repo) for the digital product factory, or to change its settings: check write access to the repo first (without it, give the GitHub app install link and stop), ask for people and roles, story map, tracker, chat, environments and language, check what the connected tools can see, and write docs/factory.md plus a pointer in CLAUDE.md and, unless the team says no, a link back to the factory at the end of the README. Run once per product repo, and again when something changes."
---

# /setup-factory

Command: runs only when a person asks for it (see `factory-basics`).

Every other factory skill reads `docs/factory.md` in the product repo for names, URLs and rules. This command writes it. The skills stay generic; everything about one product lives in that file.

## First: write access

Before anything else, before questions, reading or writing, check that this session can **write** to the product repo (e.g. `gh api repos/<owner>/<repo> --jq .permissions.push`, or a `git push --dry-run` of a new branch). Reading is not enough: the setup ends in a branch and a pull request.

- **Write access:** go on.
- **No write access** (push false, 403, "Permission denied", "Resource not accessible by integration"): stop and give the person exactly this link, nothing else for granting access (no GitHub Marketplace, no organization or repository settings):
  https://github.com/apps/claude/installations/new
  with the steps: 1. choose the account or organization that owns the repo; 2. choose "Only select repositories" and pick the repo; 3. install. Then say that the setup goes on once access is granted, and wait. Create nothing meanwhile: no `docs/factory.md`, no `CLAUDE.md`, no branch, commit or pull request, also not as a draft "for later". Answers the person already gave are kept for when access is there.
- **Cannot check** (e.g. no shell and no GitHub tool in this session): say so and ask the person to confirm write access, or give the link above.

## Before asking

1. Find the product repo (the repo in this session, or ask which one). If `docs/factory.md` exists, read it: this is an update, ask only about what is missing or what the person wants to change.
2. Collect what you can without asking:
   - repo owner and name, default branch, whether a `production` branch exists (`git ls-remote --heads origin`)
   - `CLAUDE.md`, `README.md`, `.claude/agents/` for existing rules, agents and stack
   - which connectors this session has (story map, tracker, chat, hosting). A missing connector is not a blocker; note it in the file.

## Ask

Ask in small batches, at most four questions at a time, with your best guess as the first option. Never ask for secrets.

1. **Product and people:** product name; who starts steps, approves designs (default: whoever approves specs), approves specs, accepts on staging, gives the go to merge and release; whether the agent may merge and release after that go; whether the merge to staging needs a go or happens on green CI; a WIP limit for delivery, if any; who sets tags.
2. **Story map:** board URL, frame, bands and what they mean (they become tracker milestones), the non-functional column, how card numbers are assigned.
3. **Tracker:** tool, team and project, labels for non-functional, open question and bug; the team's statuses in order, each with its status category and Kanban term (status table in the template), at least the commitment point and the delivery point.
4. **Chat:** Slack, Teams, or GitHub issue comments (a team that works only on GitHub, e.g. open source: the card's issue is its post, the comments are its thread); channels for refinement, for specs/review/release, for team decisions; the name in the `[Claude via <name>]` prefix; the opener for thread replies. With issue comments, write these defaults as settings, not as TODO or "proposed": team decisions in a pinned issue "Team decisions" (GitHub Discussions only when the person says the team uses them), opener `_The gist:_`; the person changes them later if they like.
5. **Design:** where design drafts live, with versions and comments (default: a Design artifact in claude.ai; or e.g. Figma), and the design skill for the look (e.g. `frontend-design`), if any. A team that wants no design step leaves the section out.
6. **Code and environments:** stack skills, staging and production branches and URLs, hosting service IDs, merge style, tag format, agents.
7. **Team memory:** where the shared memory files live (a shared claude.ai project folder or a folder in the repo), their names, the lock file, the channel for team decisions.
8. **Language** for cards, posts and specs, for code and commits, and for the chat with the agent.
9. **Chat start:** whether the team works from a claude.ai project (its name), and what the product adds to the chat start in `factory-basics` (e.g. a second repo to attach, another file to read; default: nothing). The steps themselves are never copied into the file.
10. **Flow dashboard** (optional): whether the team wants one; if yes, the values of the section "Flow dashboard" in the template (bands first, unit, percentile lines, history reliable since; the commitment point and the active statuses come from the status table). `/flow-dashboard` builds it.

## Check

Use the connectors to confirm what the answers claim, and report gaps instead of guessing:
- **Story map:** the board opens and the frame exists. A "board access denied" usually means the connector was authorized for the wrong team or workspace.
- **Tracker:** list the team's statuses and compare them with the status table from question 3. Do not ask the team to add statuses: a required category without a status of its own is left out (the card stays in the status before, the thread names the step). Only a team that wants the detailed model creates its statuses in the tracker; connectors usually cannot, so list the missing ones and ask the human.
- **Chat:** the channels exist and the agent can post there (read only; do not post a test message unless asked). With issue comments: the agent can comment on issues in the repo.
- **Hosting:** the services exist and deploy from the stated branches.

## Write

1. Fill `factory-template.md` (next to this file) and write it to `docs/factory.md`. Keep placeholders that the person left open, marked `TODO`.
2. **Link back** (setting "Link back", default yes; opt-out, no question of its own):
   - `docs/factory.md` already says "Link back: no", or the person said no (in their answers, or after the note below: then remove the line again): leave the README untouched, write "Link back: no", and do not offer, mention or ask about it again, also on later runs.
   - Otherwise, if the repo has a README: append as its last line, in the language that `docs/factory.md` sets for cards and posts (wording in English, translate it for other languages): `Built with the [Digital Product Factory](https://5v3n.github.io/digital-product-factory/).` The link always goes to the landing page, never to the repo. Leave everything else in the README as it is; if the line is already there, do not add it twice. Write "Link back: yes". In the same answer, say in one sentence that you added the line and that a no removes it again and records "Link back: no"; ask no separate question and do not wait.
   - No README: create none for it; the setting stays yes.
3. Add or update a short block in the repo's `CLAUDE.md`:
   ```markdown
   ## Digital product factory
   This repo uses the `digital-product-factory` skills. Product settings: `docs/factory.md`.
   ```
4. Commit on a branch (`chore/setup-factory`), open a pull request and show the person the result. Never push to `main` or `production` directly.

## Finish

Tell the person in a few lines: what was written, which checks failed or were skipped, and what they must do by hand (e.g. create tracker statuses).

Then hand over the pointer text for the instruction of the team's claude.ai project (also when no project was named, for later), with the product's values filled in and no placeholders, ready to paste:

```markdown
This project develops <product> (repo `<owner>/<repo>`). Before the first answer:
- load the skill `digital-product-factory:factory-basics`
- attach the repo (without cloning)
- follow the section "Chat start" in docs/factory.md (branch <branch with the settings>).

All other rules are there and in the skills.
```

Products set up before get it on their next run. Then point to the next step: `/to-card` for the first card.
