---
name: setup
description: "Use when a person asks to set up a product (repo) for Loop and Ship, to change its settings, or to move a product from the former Digital Product Factory plugin (digital-product-factory, settings in docs/factory.md) to Loop and Ship: check write access to the repo first (without it, say how to get it and stop), ask for people and roles, story map, tracker, chat, environments and language, check what the connected tools can see, and write docs/loop-and-ship.md plus a pointer in CLAUDE.md and, only after a yes to a question of its own, one line at the end of the README that links back to Loop and Ship. Run once per product repo, again when something changes, and once to move from the old plugin."
---

# /loop-and-ship:setup

Command: runs only when a person asks for it (see `ground-rules`).

Every other factory skill reads `docs/loop-and-ship.md` in the product repo for names, URLs and rules. This command writes it. The skills stay generic; everything about one product lives in that file.

## First: write access

Before anything else, before questions, reading or writing, check that this session can **write** to the product repo (e.g. `gh api repos/<owner>/<repo> --jq .permissions.push`, or a `git push --dry-run` of a new branch). Reading is not enough: the setup ends in a branch and a pull request.

- **Write access:** go on.
- **No write access, repository on GitHub** (push false, 403, "Permission denied", "Resource not accessible by integration"): stop and give the person exactly this link, nothing else for granting access (no GitHub Marketplace, no organization or repository settings):
  https://github.com/apps/claude/installations/new
  with the steps: 1. choose the account or organization that owns the repo; 2. choose "Only select repositories" and pick the repo; 3. install. Then say that the setup goes on once access is granted, and wait. Create nothing meanwhile: no `docs/loop-and-ship.md`, no `CLAUDE.md`, no branch, commit or pull request, also not as a draft "for later". Answers the person already gave are kept for when access is there.
- **No write access, repository on GitLab** (the remote is a GitLab address; "You are not allowed to push code to this project", 403): stop and say what is missing there: the account this session pushes with needs the role Developer or higher in the project, given under Manage → Members by somebody who manages the project. Then say that the setup goes on once access is there, and wait; create nothing meanwhile, as above. The GitHub app has no part in this: leave its link out, also as a remark that it does not help.
- **Cannot check** (e.g. no shell and no tool for the repository in this session): say so and ask the person to confirm write access, or, for a repository on GitHub, give the link above.

## Move from the old plugin

Loop and Ship was called Digital Product Factory until version 0.19.0. A product set up before has `docs/factory.md` instead of `docs/loop-and-ship.md`, or files that call the skills by their old names. Then this run is a move, not a setup: check write access as above, ask none of the questions below, change no setting the person does not ask for, and move the product in one pull request. A setting the person asks to change in the same run (e.g. a WIP limit) goes into the same pull request and is named in the decision entry (step 4).

**First the plugins.** If the old plugin is still enabled next to Loop and Ship, say so before anything else: it must not stay enabled, because two plugins with near-identical skill descriptions compete for the same requests and the wrong one may answer. Always give the whole switch, in this order, also when an admin has to do part of it:
1. Remove the old marketplace: `/plugin marketplace remove digital-product-factory` (Claude Code; this also uninstalls its plugin). On claude.ai: **Plugins**, the marketplace, remove it.
2. Add the new one: `/plugin marketplace add 5v3n/loop-and-ship`.
3. Install: `/plugin install loop-and-ship@loop-and-ship`, or **+** next to `loop-and-ship` on claude.ai.
4. In a new chat, run `/loop-and-ship:setup` for the files.

Where the plugin comes from an organization marketplace (claude.ai organization settings or managed settings), an admin of that organization does steps 1 to 3 for everyone: removes the old marketplace entry, adds `5v3n/loop-and-ship` and enables `loop-and-ship`; neither the agent nor a person without that role can. Remind the person of it, name the admin if `docs/factory.md` or the person does, and say what the person can do meanwhile: turn the old plugin off for themselves where their app lets them, and run step 4 once the admin is done. Prepare the file changes anyway.

**Then the files.** Rewrite every reference, using this map:

| Old | New |
|---|---|
| `digital-product-factory` (plugin and marketplace) | `loop-and-ship` |
| `digital-product-factory:<skill>` | `loop-and-ship:<skill>` |
| `setup-factory`, `/setup-factory` | `setup`, `/loop-and-ship:setup` |
| `factory-basics` | `ground-rules` |
| `ask-factory`, `/ask-factory` | `ask`, `/loop-and-ship:ask` |
| `docs/factory.md` | `docs/loop-and-ship.md` |
| heading `# Digital product factory: <product>`, block `## Digital product factory` | `# Loop and Ship: <product>`, `## Loop and Ship` |

**History stays history.** A sentence that names an old name as what was true then (e.g. "set up on 2026-12-01 with `digital-product-factory` 0.12.0 and `/setup-factory`", "the plugin was called `digital-product-factory` until 0.19.0") keeps the old name: the map would make it false. Rewrite only what describes the current state.

Write each file yourself. If a write is refused (some sessions protect `.claude/`, or have no shell to delete or move a file), do not stop at a list of changes: put the complete new content of that file into your answer, ready to paste, and say which file it replaces; for a file to delete or move, give the exact command.

1. **Settings:** move `docs/factory.md` to `docs/loop-and-ship.md` (`git mv`, so its history follows) with every value unchanged, apart from a setting the person asked to change; only references from the map change. The old file goes in the same pull request; if this session cannot delete it, say that the pull request removes it.
2. **`CLAUDE.md`:** rewrite the factory block as in "Write" below; leave the rest of the file as it is.
3. **The product's own files:** search the whole repo for the old names, specs and tests included (e.g. `.claude/skills/`, `.claude/agents/`, `.claude/commands/`, docs, scripts, `spec/`, `test/`): a spec that reads `docs/factory.md` breaks after the move. Rewrite each reference; change nothing else in those files. An export of a file you changed (e.g. a `.pdf` or `.png` next to an `.html`, a rendered diagram) cannot be rewritten: leave it and list it as stale for the pull request, so someone exports it again.
4. **Team memory** (wherever its section "Team memory" puts it, with its lock): `context.md` is the current state, so rewrite it to the new names with its facts unchanged. `decisions.md` is history: leave its entries word for word and add one new entry on top in the file's own format, every field filled:

   ```
   ## <date> · Moved to Loop and Ship
   - Who: <the person>
   - Decision: the plugin `digital-product-factory` is now `loop-and-ship`; the settings live in `docs/loop-and-ship.md`, formerly `docs/factory.md`. <what changed in the settings>
   - Why: the plugin was renamed to Loop and Ship (0.20.0); the old skill names and settings file no longer load.
   - Status: in force
   ```
   Write <what changed in the settings> from what really changed: "No setting changed." only when that is true; otherwise each changed setting with its old and new value (e.g. "WIP limit in delivery raised from 3 to 4 cards."), in this one entry. Leave `open-questions.md` alone.
5. **Run the specs** once every file is written: the product's test command (from `CLAUDE.md`, the README, `package.json`, `bin/` or the stack skills). Green: say which specs ran on the moved files. Red, also when a spec was red before the move: stop there. Name each failing spec and what it misses, say that the pull request is not opened while a spec is red, and propose how to go on (e.g. fix it first under its own card). Never change a failing spec or the product's code to make it pass; that is not part of the move. No shell to run them: say so, and ask the person to run them before the pull request.
6. **One pull request** on one branch (`chore/move-to-loop-and-ship`) with all of it, naming its card. No card for the move yet: first look for an open card that already covers the rename (in the tracker, or in what this session's checks returned). Found: ask whether the pull request belongs to it, as one question a plain yes answers (e.g. "Does the pull request belong to 21 (rename the factory references)?"). None: propose one (`to-card`, e.g. "Move to Loop and Ship") and wait for the go, as `ground-rules` asks. Never say that a branch, commit, pull request or card exists before it does.

The answer ends with three plain statements, in this order: (1) everything above goes to GitHub as **one** pull request on one branch, listing its files, the stale exports and the spec result (with a red spec: the pull request waits until it is green); (2) that pull request names its card: the open card you ask about, or the proposed card title; nothing exists on GitHub yet; (3) the new pointer text, as below.

Finish as below: the person gets the new pointer text for the claude.ai project instruction and replaces the old one themselves, because the agent cannot change it.

## Before asking

1. Find the product repo (the repo in this session, or ask which one). If `docs/loop-and-ship.md` exists, read it: this is an update, ask only about what is missing or what the person wants to change.
2. Collect what you can without asking:
   - repo owner and name, default branch, whether a `production` branch exists (`git ls-remote --heads origin`)
   - `CLAUDE.md`, `README.md`, `.claude/agents/` for existing rules, agents and stack
   - which connectors this session has (story map, tracker, chat, hosting). A missing connector is not a blocker; note it in the file.

## Ask

Ask in small batches, at most four questions at a time, with your best guess as the first option. Never ask for secrets.

1. **Product and people:** product name; who starts steps, approves designs (default: whoever approves specs), approves specs, accepts on staging, gives the go to merge and release; whether the agent may merge and release after that go; whether the merge to staging needs a go or happens on green CI; a WIP limit for delivery, if any; who sets tags.
2. **Story map:** board URL, frame, bands and what they mean (they become tracker milestones), the non-functional column, how card numbers are assigned.
3. **Tracker:** tool, team and project (with GitLab issues also the GitLab plan, e.g. Free: only from Premium on do labels such as `status::ready` exclude each other), labels for non-functional, open question and bug; the team's statuses in order, each with its status category and Kanban term (status table in the template), at least the commitment point and the delivery point.
4. **Chat:** Slack, Teams, or GitHub issue comments (a team that works only on GitHub, e.g. open source: the card's issue is its post, the comments are its thread); channels for refinement, for specs/review/release, for team decisions; the person's name for the sender line `[<agent> via <name>]` (write it as this pattern, with `<agent>` left for each agent to fill with its own name, never a fixed agent, because several agents can work in one repository); the opener for thread replies. With issue comments, write these defaults as settings, not as TODO or "proposed": team decisions in a pinned issue "Team decisions" (GitHub Discussions only when the person says the team uses them), opener `_The gist:_`; the person changes them later if they like.
   **With Teams**, say what it needs as soon as Teams is chosen, and again in the final answer (see "Finish"), because buying a plan and an administrator's consent take longer than connecting the agent:
   - a Microsoft 365 business plan that includes Teams (or a work or school account that has it; Microsoft sells the same business plans without Teams, too). A personal account or a Microsoft 365 Family account is not enough: its connector brings no Teams.
   - the one-time consent of an administrator of the company's Microsoft tenant to the Microsoft 365 connector, with the right to post. In a larger company that is the IT department.
   - the Microsoft 365 connector in every chat that reads or writes there, not only in this one.

   Recommend the threads layout for the channel (an older channel with the posts layout can be switched), and tell the team to answer with "Reply in thread" at the card's post: the box at the bottom of the channel starts a new message beside the thread. Promise nothing about guests of a tenant; that is not tried.
5. **Design:** where design drafts live, with versions and comments (default: a Design artifact in claude.ai; or e.g. Figma), and the design skill for the look (e.g. `frontend-design`), if any. A team that wants no design step leaves the section out.
6. **Code and environments:** stack skills, staging and production branches and URLs, hosting service IDs, merge style, tag format, agents.
7. **Team memory:** where the shared memory files live (a shared claude.ai project folder or a folder in the repo), their names, the lock file, the channel for team decisions.
8. **Language** for cards, posts and specs, for code and commits, and for the chat with the agent.
9. **Chat start:** whether the team works from a claude.ai project (its name), and what the product adds to the chat start in `ground-rules` (e.g. a second repo to attach, another file to read; default: nothing). The steps themselves are never copied into the file.
10. **Flow dashboard** (optional): whether the team wants one; if yes, the values of the section "Flow dashboard" in the template (bands first, unit, percentile lines, history reliable since; the commitment point and the active statuses come from the status table). `/flow-dashboard` builds it.

## Check

Use the connectors to confirm what the answers claim, and report gaps instead of guessing:
- **Story map:** the board opens and the frame exists. A "board access denied" usually means the connector was authorized for the wrong team or workspace.
- **Tracker:** list the team's statuses and compare them with the status table from question 3. Do not ask the team to add statuses: a required category without a status of its own is left out (the card stays in the status before, the thread names the step). Only a team that wants the detailed model creates its statuses in the tracker; connectors usually cannot, so list the missing ones and ask the human.
- **Issues on GitLab:** whether the agent reaches the project's issues, labels and comments (e.g. `glab api projects/<group>%2F<project>/issues`; without a sign-in, GitLab answers 404 for a private project). If it does not, write the settings all the same, and tell the person in the final answer how to give access:
  1. Install GitLab's command-line tool `glab` (`brew install glab` on a Mac, other systems: https://docs.gitlab.com/cli/).
  2. Run `glab auth login` in a terminal of their own, choose the GitLab address and the sign-in through the web browser.
  3. Say when it is done; then the agent repeats this check.

  Until then the agent can neither read nor write cards there. What it posts appears under that person's name; the sender line tells it apart. Never ask for a token in the chat.
- **Chat:** the channels exist and the agent can post there (read only; do not post a test message unless asked). With issue comments: the agent can comment on issues in the repo.
- **Hosting:** the services exist and deploy from the stated branches.

## Write

1. Fill `factory-template.md` (next to this file) and write it to `docs/loop-and-ship.md`. Keep placeholders that the person left open, marked `TODO`.
2. **Link back** (setting "Link back"). Setup adds a line about Loop and Ship to the README only after a yes from the person, and it asks for that yes in one question of its own. Take the first case that fits:
   - **No.** `docs/loop-and-ship.md` says "Link back: no", or the person says no (in their answers, or to one of the questions below): leave the README untouched, write "Link back: no", and do not offer, mention or ask about it again, also on later runs.
   - **Yes, and the line is there.** `docs/loop-and-ship.md` says "Link back: yes" and the README already ends with the current line (see "After a yes"): nothing to do, no question.
   - **An older line.** The README ends with an older form of the line (e.g. `Built with [Loop and Ship](https://loopandship.com).`, written before the link carried its source), also when "Link back: yes" is recorded: ask before changing that line's link, as one question of its own, with the same explanation of what the new link carries, e.g. "May I change the link of the last line in your README, 'Built with Loop and Ship.'? The new link carries `utm_source=built-with`, so Loop and Ship's landing page can count visits that come from products; it names no product and no repository. Without your yes the line stays as it is." A recorded yes to the line is not a yes to the new link. Without a yes the line stays exactly as it is, also in a run that only changes another setting, and the recorded setting stays as it was. After a yes, replace the line with the current one. After a no, the line stays as it is too; write "Link back: no (older line kept)", so later runs do not ask again.
   - **Everything else, when the repo has a README:** before writing anything to the README, ask one question of its own. It stands alone as one sentence or one numbered item, a plain yes or no answers it, and it shares its sentence with no other topic. Use this wording (translate it into the chat language where that is not English; the quoted line and the parameter stay as they are):
     "May I add one last line to your README: 'Built with Loop and Ship.'? Its link carries `utm_source=built-with`, so Loop and Ship's landing page can count visits that come from products; it names no product and no repository. Without your yes I add nothing."
   - **No README:** create none for it and ask nothing; the setting stays as it is.

   **After a yes** from the person, in this run or already given in the message that started setup (then do not ask for it a second time): append as the README's last line, in the language that `docs/loop-and-ship.md` sets for cards and posts (wording in English, translate the visible words for other languages): `Built with [Loop and Ship](https://loopandship.com/?utm_source=built-with&utm_medium=readme).` The link always goes to exactly this address, never to the repo or a github.io address, and carries no product or repo name: its two parameters let the landing page count the visits that products' READMEs bring. The rest of the README stays as it is; if the line is already there, do not add it twice. Write "Link back: yes".

   **Without an answer** (the person is away, or forbade questions and has not answered this one): add nothing to the README and change no line in it. Record neither yes nor no for a question that was never answered: the setting names the open question (e.g. "ask: not answered yet"). A setting recorded earlier stays as it was. Put the question, in its full wording, into the final answer, so it is answered next time. A later run that finds the setting still open asks again. Only a yes or a no from the person ends the question; silence, an answer to another question, or a yes to the setup as a whole is neither.
3. Add or update a short block in the repo's `CLAUDE.md`:
   ```markdown
   ## Loop and Ship
   This repo uses the `loop-and-ship` skills. Product settings: `docs/loop-and-ship.md`.
   ```
4. Commit on a branch (`chore/setup`), open a pull request and show the person the result. Never push to `main` or `production` directly.

## Finish

Tell the person in a few lines: what was written, which checks failed or were skipped, what they must do by hand (e.g. create tracker statuses, sign in to `glab`, see "Check"), and every question that is still open, each in its full wording (e.g. the link back question from "Write").

With Teams as the chat, the answer also says, before anyone posts there, all of what Teams needs (question 4 under "Ask"): the business plan that includes Teams, the administrator's one-time consent and the connector in every chat that reads or writes there; that a personal or Family account is not enough; and the two recommendations, threads layout and "Reply in thread". Say it to the person, not only in the file, also when they asked for no questions. If their answers show that something is missing (e.g. a Family account), say that the first post has to wait for it.

Then hand over the pointer text for the instruction of the team's claude.ai project (also when no project was named, for later), with the product's values filled in and no placeholders, ready to paste:

```markdown
This project develops <product> (repo `<owner>/<repo>`). Before the first answer:
- load the skill `loop-and-ship:ground-rules`
- attach the repo (without cloning)
- follow the section "Chat start" in docs/loop-and-ship.md (branch <branch with the settings>).

All other rules are there and in the skills.
```

Products set up before get it on their next run. Then point to the next step: `/to-card` for the first card.
