# Digital Product Factory: activate *Multiplayer AI* for your product team
What if Heinemeyer Hansen, Matt Pocock and Jeff Gotthelf had a brainchild? Meet the ai powered digital product factory

## Contents

- [Multiplayer by design](#multiplayer-by-design)
  - [This meeting could have been an e-mail - now your meetings can be group chats](#this-meeting-could-have-been-an-e-mail---now-your-meetings-can-be-group-chats)
  - [Whose go counts is a setting](#whose-go-counts-is-a-setting)
  - [AI takes care of the rest](#ai-takes-care-of-the-rest)
- [Team in the loop: we talk in the thread, Claude does every step, our approvals and policies decide](#team-in-the-loop-we-talk-in-the-thread-claude-does-every-step-our-approvals-and-policies-decide)
- [The plugin](#the-plugin)
- [Where it runs](#where-it-runs)
- [What a session needs](#what-a-session-needs)
- [Backlog](#backlog)
- [Evals](#evals)
- [Releases](#releases)
- [Install](#install)
  - [claude.ai on your own account (web or desktop app)](#claudeai-on-your-own-account-web-or-desktop-app)
  - [Updates](#updates)

## Multiplayer by design
AI chats belong to one person, even on team plans: nobody else writes in or looks at your AI chat. Product work is a team sport. The factory moves the work into the team's own chat (Slack, Teams, ...), where several people talk in one thread, share documents, and ask Claude in plain words to condense it into a feature card. Then approve, accept and ship it in the same group chat.

![Mulitplayer AI toolkit that integrates in your existing tools & workflows](docs/Multiplayer-AI-entered-the-chat.png)

### This meeting could have been an e-mail - now your meetings can be group chats
Synchronous becomes asynchronous: instead of waiting for the next review meeting, acceptance happens in the card’s team chat.

### Whose go counts is a setting

You can name one person, several, or the whole team. Single wringable neck(tm) or shared responsibilities / *Team in the loop*. The choice is yours.

### AI takes care of the rest

It writes in plain language, e.g. reports that it’s live after the merge, and updates the story map and the ticket system.

## Team in the loop: we talk in the thread, Claude does every step, our approvals and policies decide

Single-player AI is cumbersome: a single person can not keep up with the speed of AI. Reviews become bottlenecks. So we made reviewing AI results a team sports: we call it *Multiplayer AI* The state lives where everyone can see it: story map, tracker, repo and thread, not inside one person's AI chat. And because each chat writes what it found into a small **team memory** that every other chat reads, chats of different people hand work to each other, live in the thread and asynchronously through the memory.

![Team and policies in the loop](docs/Team-in-the-loop.png)

## The plugin

One plugin, `digital-product-factory`, built like [mattpocock/skills](https://github.com/mattpocock/skills): **commands**, which orchestrate a step, and **practices**, which the agent picks up when the task fits. A command may use practices, never another command, so a human starts each step.

Unlike a CLI-only setup, the factory is meant to run where the team talks: in Slack or Teams threads, in a DM, or in a chat with Claude. Nobody types `/to-card` there. A person asks in their own words ("make this a card", "go for the spec"), and the session behind the chat loads the command. A pointer like "there is something new for you" only makes Claude read the thread; the go from the right person, as set in `docs/factory.md`, starts the step.

| Skill | Kind | What it does | Status |
|---|---|---|---|
| [`setup-factory`](plugins/digital-product-factory/skills/commands/setup-factory/SKILL.md) | command | Once per product repo: people, story map, tracker, chat, environments → `docs/factory.md` | ready |
| [`to-card`](plugins/digital-product-factory/skills/commands/to-card/SKILL.md) | command | From a refinement (chat or meeting) to a card with an acceptance criterion, on the map and in the tracker | ready |
| [`to-spec`](plugins/digital-product-factory/skills/commands/to-spec/SKILL.md) | command | Write the failing spec (red) and post it for approval | ready |
| [`implement`](plugins/digital-product-factory/skills/commands/implement/SKILL.md) | command | Make it green, refactor, open the pull request | ready |
| [`release`](plugins/digital-product-factory/skills/commands/release/SKILL.md) | command | Merge after the go, acceptance on staging, fast-forward to production | ready |
| [`ask-factory`](plugins/digital-product-factory/skills/commands/ask-factory/SKILL.md) | command | Which step fits where you are | ready |
| [`flow-dashboard`](plugins/digital-product-factory/skills/commands/flow-dashboard/SKILL.md) | command | Story map progress, cumulative flow, ageing and a table per card from the tracker's status history; refreshed on request | ready |
| [`factory-basics`](plugins/digital-product-factory/skills/practices/factory-basics/SKILL.md) | practice | Where settings come from, who may start a step and whose go counts, how to talk in chat threads | ready |
| [`team-memory`](plugins/digital-product-factory/skills/practices/team-memory/SKILL.md) | practice | Shared state, decisions and open questions across chats and people, with a write lock | ready |
| [`story-map-status`](plugins/digital-product-factory/skills/practices/story-map-status/SKILL.md) | practice | Map leads, tracker mirrors; waiting/active statuses; flow efficiency | ready |
| [`kaizen`](plugins/digital-product-factory/skills/practices/kaizen/SKILL.md) | practice | Lessons from the work: fix the instance now, turn the cause into a guard through a card | ready |
| [`story-first`](plugins/digital-product-factory/skills/practices/story-first/SKILL.md) | practice | Story first, then spec, then code: BDD without Gherkin, strict TDD, any language | ready |
| [`rspec`](plugins/digital-product-factory/skills/practices/rspec/SKILL.md) | practice | Writing those specs in RSpec, for Ruby apps and apps tested from outside (e.g. Node with Capybara) | ready |
| [`rails-development`](plugins/digital-product-factory/skills/practices/rails-development/SKILL.md) | practice | Coding rules for Rails 8: session setup, built-ins before gems, two languages, request and browser specs, journeys, parallel agents | ready |
| [`rails-render-hosting`](plugins/digital-product-factory/skills/practices/rails-render-hosting/SKILL.md) | practice | Ruby on Rails, Rails on Render: staging and production, Supabase pooler, environment variables, release by fast-forward, build errors, Render MCP | ready |

Everything about one product (boards, channels, URLs, who approves) lives in `docs/factory.md` in that product's repo, written by `/setup-factory`.

## Where it runs

The skills are the same everywhere. What differs is how a step is started and what the session brings along.

| | Claude Code (CLI) | claude.ai (chat, project) | Team chat (Slack, Teams) |
|---|---|---|---|
| Start a step | `/digital-product-factory:to-spec 12`, or in words | in words: "write the spec for card 12" | in the card's thread: "go for the spec" |
| Repo | checked out locally | attached to the session | attached to the session |
| `docs/factory.md` | read from the checkout | from the repo, else from project knowledge | from the repo |
| Who writes | one person | one person | several people; a go counts only from whoever holds that accountability in `docs/factory.md` |
| Typical use | developers, heavy steps with agents | one person steering the flow | the team: refinement, approval, acceptance |

Most skill collections target one developer in the CLI. This one is built for a team working together in chat, with the CLI and claude.ai as places where one person works on their own.

## What a session needs

Whoever asks Claude to run a step, in chat or anywhere else, needs a session with:
- this plugin enabled (an organization marketplace with default access does this for everyone),
- access to the product repo (GitHub app access for that repo),
- the connectors for story map, tracker and chat, authorized for the right team or workspace,
- `docs/factory.md` in the product repo (`/setup-factory`).

## Backlog

The factory tracks itself (see [`docs/factory.md`](docs/factory.md)): open work lives in [GitHub Issues](https://github.com/5v3n/digital-product-factory/issues), ordered on the [story map](https://miro.com/app/board/uXjVEFBXO_k=/). New ideas become cards on your story map and in the backlog with `/to-card`. The factory rules make sure it all stays up to date while you move fast without breaking things.

## Evals

The skills' specs are evals in [`plugins/digital-product-factory/evals/`](plugins/digital-product-factory/evals), one folder per skill and case. Run them with a signed-in Claude Code (v2.1.269 or later) through `bin/eval`, with a name for the run (e.g. the card number) and the branch:

```bash
bin/eval 52 feature/52-kaizen --runs 2
```

`bin/eval` checks the branch out at its pushed commit in a git worktree of its own next to the repo (`../worktrees/<name>`, or `$DPF_WORKTREES`), so the checkout you work in never switches under a running eval. It first makes a free validation run of every case and stops at an invalid one, then runs `claude plugin eval ./plugins/digital-product-factory --scaffold --allow-tools Write` with your flags.

Each case runs with and without the plugin and reports the difference. `--scaffold` places each case's input files (scripts written in this repo); every run is a real, billed model call (`--max-cost-usd` sets a ceiling). Reports land in `evals/results/`, which git ignores.

## Releases

Every change to a skill raises the version in `plugins/digital-product-factory/.claude-plugin/plugin.json` (semantic versioning: patch for wording, minor for new or changed behaviour, major for breaking renames) and adds a section to [CHANGELOG.md](CHANGELOG.md) in the same pull request. Pull requests go to `main`, which collects the work and reaches nobody. Users install from `production`, the default branch: claude.ai (personal and organization sync) and Claude Code both read the default branch, and claude.ai takes every commit there whatever the version (tested 2026-12-07). To release, a maintainer fast-forwards `production` to the commit on `main` (`git push origin <sha>:production`) and creates the GitHub Release `vX.Y.Z` on it, with that whole section as its notes, heading included, as Markdown (e.g. `awk '/^## X.Y.Z/{f=1} /^## <previous>/{f=0} f' CHANGELOG.md > notes.md`); this also creates the tag. Agents in sandboxed sessions usually may neither push tags nor create tags or releases through the GitHub API (both refused with 403 on 2026-12-06): they prepare the exact command, e.g. `gh release create vX.Y.Z --target <merge-sha> --title vX.Y.Z --notes-file notes.md`, and check the result afterwards.

## Install

- **Claude Code:** `/plugin marketplace add 5v3n/digital-product-factory`, then `/plugin install digital-product-factory@digital-product-factory`.
- **claude.ai, Team or Enterprise:** an owner adds this repo once as an organization marketplace (Organization settings → Plugins & skills → sync from GitHub); default access decides who gets it.
- **claude.ai, Pro or Max (or any account outside an organization that has it):** each person adds it once, see below.
- **Any agent with the [skills CLI](https://skills.sh/docs/cli)** (Claude Code, Codex, Cursor, Copilot and many more): `npx skills add 5v3n/digital-product-factory`. It finds all 13 skills and asks which to install and for which agents; `--list` only shows them, `--skill <name>` picks single ones, `-a claude-code` picks the agent, `-g` installs for your user instead of the project. While the repo is private, the CLI uses your Git login (credential helper, GitHub CLI or SSH).

### claude.ai on your own account (web or desktop app)

You need a Claude account and, while this repository is private, read access to it on GitHub (ask Sven, then accept the invitation on GitHub).

1. Open **Plugins** in the sidebar and click **Add** (top right), then **Add marketplace**.
2. Choose **Add from a repository**. In the **URL** field type `5v3n/digital-product-factory` and pick **Use "5v3n/digital-product-factory"**. Leave **Sync automatically** on and click **Sync**. If Claude asks for GitHub, connect your GitHub account.
3. Syncing adds the *marketplace* only. Back on the **Plugins** page, under **From your marketplaces**, click **+** next to **digital-product-factory**. Claude confirms that it is added and ready to use.
4. Open a **new chat** and write: "Load factory-basics and tell me which version the factory has." Claude should load the skill from the plugin and name the version. "Unknown skill" means the plugin is not active: back to step 3.
5. Connect your tools once under **Settings → Connectors**: the story map (e.g. Miro, pick the team the board belongs to), the tracker (e.g. Linear or GitHub Issues), the team chat (e.g. Slack, pick the right workspace) and GitHub, so Claude can read your product's repository.
6. Start: "Set up the factory for my product" writes the product's `docs/factory.md` (people, story map, tracker, chat). For a product that already has one: "Where does card 12 stand?"

The longer version, also for organizations and with troubleshooting: [docs/install-walkthrough.md](docs/install-walkthrough.md) (screenshots to come).

### Updates

A release reaches you differently depending on how you installed the factory (checked with v0.12.0 on 2026-12-09):

| Installed via | How a new release arrives |
|---|---|
| claude.ai organization (Team, Enterprise) | by itself: the organization syncs when the release is pushed |
| claude.ai, your own account (web or desktop app) | only after **Plugins → digital-product-factory → ⋯ → Check for updates**; then it is active at once |
| Claude Code | `/plugin marketplace update`, then `/plugin update digital-product-factory@digital-product-factory` |

Check the version in a new chat: "Load factory-basics and tell me which version the factory has."

Plugins take effect in a new chat. Skills are called with the plugin prefix, e.g. `digital-product-factory:rails-render-hosting`; skills installed with the skills CLI are called by their plain name, e.g. `rails-render-hosting`.
