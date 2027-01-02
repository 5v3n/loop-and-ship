# Loop and Ship
**A multiplayer process harness for AI-powered product development.**

![Build, measure, learn, drawn as the Loop and Ship mark: Spec, Build and Staging on the build side, Live and Refine on the measure and learn side](docs/loop.svg)

*Build, measure, learn: every card runs the loop, and every lesson becomes a new card.*

**Build at AI speed. Stay in control without the long waits.**

Loop and Ship is a Claude plugin that runs your product workflow from idea to automated tests, build, review and release. It adapts to the tracker, statuses and chat you already use. You decide what gets built and what goes live. Claude does the routine steps in between. The median card goes live 52 minutes after the go-ahead.

![A timeline of 24 hours from the go-ahead. Half of the cards are live after 52 minutes, 85 percent after 3.1 hours, 97 percent within the day. One day is the mark of the top group in DORA's 2024 report. Measured on 66 cards of two products.](docs/delivery-time.svg)

An agent harness gives AI the tools, rules and feedback loops it needs to work reliably. Loop and Ship applies the same principle to your whole product development process.

What if Heinemeier Hansson, Matt Pocock and Jeff Gothelf had a brainchild? Meet Loop and Ship.

A plugin for Claude. It works in Slack and Microsoft Teams threads and in GitHub and GitLab ticket comments, on claude.ai and in Claude Code. Your code can live on GitHub or, with Claude Code, on GitLab. More at [loopandship.com](https://loopandship.com/?utm_source=github&utm_medium=readme).

## Contents

- [Multiplayer by design](#multiplayer-by-design)
  - [This meeting could have been an e-mail: now it can be a group chat](#this-meeting-could-have-been-an-e-mail-now-it-can-be-a-group-chat)
  - [Whose go counts is a setting](#whose-go-counts-is-a-setting)
  - [AI takes care of the rest](#ai-takes-care-of-the-rest)
- [Team in the loop: we talk in the thread, Claude does every step, our approvals and policies decide](#team-in-the-loop-we-talk-in-the-thread-claude-does-every-step-our-approvals-and-policies-decide)
- [The plugin](#the-plugin)
- [Where it runs](#where-it-runs)
- [What a session needs](#what-a-session-needs)
- [Microsoft Teams](#microsoft-teams)
- [GitLab](#gitlab)
- [Backlog](#backlog)
- [Evals](#evals)
- [Releases](#releases)
- [Install](#install)
  - [Your own claude.ai account, step by step](#your-own-claudeai-account-step-by-step)
  - [Updates](#updates)
- [Tested with](#tested-with)
- [Security](#security)
- [Switch from the old plugin](#switch-from-the-old-plugin)
- [Contributing](#contributing)
- [License](#license)

## Multiplayer by design
AI chats belong to one person, even on team plans: nobody else writes in or looks at your AI chat. Product work is a team sport. Loop and Ship moves the work into the team's own chat (Slack, Teams, ...), where several people talk in one thread, share documents, and ask Claude in plain words to condense it into a feature card. Then approve, accept and ship it in the same group chat.

![Multiplayer AI toolkit that integrates in your existing tools & workflows](docs/Multiplayer-AI-entered-the-chat.png)

### This meeting could have been an e-mail: now it can be a group chat
Synchronous becomes asynchronous: instead of waiting for the next review meeting, acceptance happens in the card’s team chat.

### Whose go counts is a setting

You can name one person, several, or the whole team. Single wringable neck(tm) or shared responsibilities / *Team in the loop*.

### AI takes care of the rest

It writes in plain language, e.g. reports that it’s live after the merge, and updates the story map and the ticket system.

## Team in the loop: we talk in the thread, Claude does every step, our approvals and policies decide

Single-player AI is cumbersome: a single person cannot keep up with the speed of AI. Reviews become bottlenecks. So we made reviewing AI results a team sport: we call it *Multiplayer AI*. The state lives where everyone can see it: story map, tracker, repo and thread, not inside one person's AI chat. And because each chat writes what it found into a small **team memory** that every other chat reads, chats of different people hand work to each other, live in the thread and asynchronously through the memory.

![Team and policies in the loop](docs/Team-in-the-loop.png)

## The plugin

One plugin, `loop-and-ship`, built like [mattpocock/skills](https://github.com/mattpocock/skills): **commands**, which orchestrate a step, and **practices**, which the agent picks up when the task fits. A command may use practices, never another command, so a human starts each step.

Loop and Ship runs where the team talks: in Slack or Teams threads, in a DM, or in a chat with Claude. Nobody types `/to-card` there. A person asks in their own words ("make this a card", "go for the spec"), and the session behind the chat loads the command. A pointer like "there is something new for you" only makes Claude read the thread; the go from the right person, as set in `docs/loop-and-ship.md`, starts the step.

| Skill | Kind | What it does | Status |
|---|---|---|---|
| [`setup`](plugins/loop-and-ship/skills/commands/setup/SKILL.md) | command | Once per product repo: people, story map, tracker, chat, environments → `docs/loop-and-ship.md` | ready |
| [`to-card`](plugins/loop-and-ship/skills/commands/to-card/SKILL.md) | command | From a refinement (chat or meeting) to a card with an acceptance criterion, on the map and in the tracker | ready |
| [`to-spec`](plugins/loop-and-ship/skills/commands/to-spec/SKILL.md) | command | Write the failing spec (red) and post it for approval | ready |
| [`implement`](plugins/loop-and-ship/skills/commands/implement/SKILL.md) | command | Make it green, refactor, open the pull request | ready |
| [`release`](plugins/loop-and-ship/skills/commands/release/SKILL.md) | command | Merge after the go, acceptance on staging, fast-forward to production | ready |
| [`ask`](plugins/loop-and-ship/skills/commands/ask/SKILL.md) | command | Which step fits where you are | ready |
| [`flow-dashboard`](plugins/loop-and-ship/skills/commands/flow-dashboard/SKILL.md) | command | Story map progress, cumulative flow, ageing and a table per card from the tracker's status history; refreshed on request | ready |
| [`ground-rules`](plugins/loop-and-ship/skills/practices/ground-rules/SKILL.md) | practice | Where settings come from, who may start a step and whose go counts, how to talk in chat threads | ready |
| [`team-memory`](plugins/loop-and-ship/skills/practices/team-memory/SKILL.md) | practice | Shared state, decisions and open questions across chats and people, with a write lock | ready |
| [`story-map-status`](plugins/loop-and-ship/skills/practices/story-map-status/SKILL.md) | practice | Map leads, tracker mirrors; waiting/active statuses; flow efficiency | ready |
| [`kaizen`](plugins/loop-and-ship/skills/practices/kaizen/SKILL.md) | practice | Lessons from the work: fix the instance now, turn the cause into a guard through a card | ready |
| [`story-first`](plugins/loop-and-ship/skills/practices/story-first/SKILL.md) | practice | Story first, then spec, then code: BDD without Gherkin, strict TDD, any language | ready |
| [`rspec`](plugins/loop-and-ship/skills/practices/rspec/SKILL.md) | practice | Writing those specs in RSpec, for Ruby apps and apps tested from outside (e.g. Node with Capybara) | ready |
| [`rails-development`](plugins/loop-and-ship/skills/practices/rails-development/SKILL.md) | practice | Coding rules for Rails 8: session setup, built-ins before gems, two languages, request and browser specs, journeys, parallel agents | ready |
| [`rails-render-hosting`](plugins/loop-and-ship/skills/practices/rails-render-hosting/SKILL.md) | practice | Ruby on Rails, Rails on Render: staging and production, Supabase pooler, environment variables, release by fast-forward, build errors, Render MCP | ready |
| [`github-pages-hosting`](plugins/loop-and-ship/skills/practices/github-pages-hosting/SKILL.md) | practice | Static sites on GitHub Pages: a person switches Pages on, the source for the site's folder, plan limit for private repositories, local preview without staging, the merge to main as the release, Pages run and cache | ready |

Everything about one product (boards, channels, URLs, who approves) lives in `docs/loop-and-ship.md` in that product's repo, written by `/loop-and-ship:setup`.

## Where it runs

The skills are the same everywhere. What differs is how a step is started and what the session brings along.

| | Claude Code (CLI) | claude.ai (chat, project) | Team chat (Slack, Teams) |
|---|---|---|---|
| Start a step | `/loop-and-ship:to-spec 12`, or in words | in words: "write the spec for card 12" | in the card's thread: "go for the spec" |
| Repo | checked out locally | attached to the session | attached to the session |
| `docs/loop-and-ship.md` | read from the checkout | from the repo, else from project knowledge | from the repo |
| Who writes | one person | one person | several people; a go counts only from whoever holds that accountability in `docs/loop-and-ship.md` |
| Typical use | developers, heavy steps with agents | one person steering the flow | the team: refinement, approval, acceptance |

Most skill collections target one developer in the CLI. This one is built for a team working together in chat, with the CLI and claude.ai as places where one person works on their own.

## What a session needs

Whoever asks Claude to run a step, in chat or anywhere else, needs a session with:
- this plugin enabled (an organization marketplace with default access does this for everyone),
- access to the product repo (on GitHub: GitHub app access for that repo; on GitLab: see [GitLab](#gitlab)),
- the connectors for story map, tracker and chat, authorized for the right team or workspace,
- `docs/loop-and-ship.md` in the product repo (`/loop-and-ship:setup`).

## Microsoft Teams

Loop and Ship works in Microsoft Teams threads. Before the first post, Teams needs:
- a Microsoft 365 business plan that includes Teams; a personal or Family account is not enough,
- the one-time consent of an administrator of your Microsoft tenant to Claude's Microsoft 365 connector,
- that connector in every chat that reads or writes there.

Claude cannot be mentioned in a Teams channel yet, so someone asks it to read the thread. Teams shows you as the sender of what Claude posts for you; every such post starts with `[Claude via <your name>]`.

## GitLab

Loop and Ship works with a repository on GitLab: its work items (issues) as tracker and thread, merge requests, pipelines and GitLab Pages. It needs:
- Claude Code on your own machine; Claude on the web cannot work in a GitLab repository yet,
- GitLab's command-line tool [`glab`](https://docs.gitlab.com/cli/), signed in through the browser with `glab auth login`,
- the role Developer or higher in the project.

On gitlab.com, a new account may have to verify its identity before its first pipeline runs. Tried with Claude Code on a Mac and a private project on gitlab.com; a company's own GitLab server is not tried. GitLab shows you as the author of what Claude posts for you; every such post starts with `[Claude via <your name>]`.

## Backlog

Loop and Ship tracks itself (see [`docs/loop-and-ship.md`](docs/loop-and-ship.md)): open work lives in [GitHub Issues](https://github.com/5v3n/loop-and-ship/issues), ordered on the [story map](https://miro.com/app/board/uXjVEFBXO_k=/). New ideas become cards on your story map and in the backlog with `/to-card`. Its rules make sure it all stays up to date while you move fast without breaking things.

## Evals

The skills' specs are evals in [`evals/`](evals), one folder per skill and case. They are not part of the plugin people install. Run them with a signed-in Claude Code (v2.1.269 or later) through `bin/eval`, with a name for the run (e.g. the card number) and the branch:

```bash
bin/eval 52 feature/52-kaizen --runs 2
```

`bin/eval` checks the branch out at its pushed commit in a git worktree of its own next to the repo (`../worktrees/<name>`, or `$LOOP_AND_SHIP_WORKTREES`), so the checkout you work in never switches under a running eval. There it copies the cases into the plugin, because the CLI takes them only from inside it. It first makes a free validation run of every case and stops when one does not load, then runs `claude plugin eval` with `--scaffold --allow-tools Write` and your flags. Only the free check: add `--max-cost-usd 0`.

Each case runs with and without the plugin and reports the difference. `--scaffold` places each case's input files (scripts written in this repo); every run is a real, billed model call (`--max-cost-usd` sets a ceiling). Reports land in the worktree, in `plugins/loop-and-ship/evals/results/`, which git ignores.

## Releases

Every change to a skill raises the version in `plugins/loop-and-ship/.claude-plugin/plugin.json` and in the version line of `plugins/loop-and-ship/skills/practices/ground-rules/SKILL.md`, which agents read where `plugin.json` is not installed (a test keeps the two equal), and adds a section to [CHANGELOG.md](CHANGELOG.md) in the same pull request. Semantic versioning: patch for wording, minor for new or changed behaviour, major for breaking changes. Since 1.0.0, the names of the skills, the format of `docs/loop-and-ship.md` and the status names and categories change only with a new major version. Pull requests go to `main`, which collects the work and reaches nobody. Users install from `production`, the default branch: claude.ai (personal and organization sync) and Claude Code both read the default branch, and claude.ai takes every commit there whatever the version (tested 2026-12-07). To release, a maintainer fast-forwards `production` to the commit on `main` (`git push origin <sha>:production`) and creates the GitHub Release `vX.Y.Z` on it, with that whole section as its notes, heading included, as Markdown (e.g. `awk '/^## X.Y.Z/{f=1} /^## <previous>/{f=0} f' CHANGELOG.md > notes.md`); this also creates the tag. Agents in sandboxed sessions usually may neither push tags nor create tags or releases through the GitHub API (both refused with 403 on 2026-12-06): they prepare the exact command, e.g. `gh release create vX.Y.Z --target <merge-sha> --title vX.Y.Z --notes-file notes.md`, and check the result afterwards.

## Install

In a chat with Claude, write: "Set up Loop and Ship for my product." Before that, install it once. Pick the way you work:

- **Your own claude.ai account** (Pro or Max, web or desktop app, or any account outside an organization that has it): each person adds it once, see below.
- **Your team or organization on claude.ai** (Team or Enterprise): every member adds it for their own account with the same steps, no owner needed. No **Add marketplace** in the menu? Then your organization has switched it off: ask an owner. To give it to every member at once, an owner creates a small private repository of their own that lists Loop and Ship, and adds it as an organization marketplace (Organization settings → Plugins & skills). Organization sync takes only private repositories; the [install walkthrough](docs/install-walkthrough.md) has the one file to copy. Default access decides who gets it.
- **Claude Code** (in the terminal): `/plugin marketplace add 5v3n/loop-and-ship`, then `/plugin install loop-and-ship@loop-and-ship`.
- **Any other agent** (Codex, Cursor, Copilot and many more, through the [skills CLI](https://skills.sh/docs/cli)): `npx skills add 5v3n/loop-and-ship`. It finds all 16 skills and asks which to install and for which agents; `--list` only shows them, `--skill <name>` picks single ones, `-a claude-code` picks the agent, `-g` installs for your user instead of the project.
- **Without a marketplace** (when your organization blocks marketplaces and npx): every release carries zips, see the [latest release](https://github.com/5v3n/loop-and-ship/releases/latest). On claude.ai, open **Plugins** in the sidebar, click **Add**, then **Upload plugin**, and upload `loop-and-ship.zip`: that brings every skill. For Claude Code, unzip `loop-and-ship.zip` in the folder where you start Claude, then run `/plugin marketplace add ./loop-and-ship` and `/plugin install loop-and-ship@loop-and-ship`. To pick single skills instead, each one also comes as its own `<skill>.zip` (e.g. `ground-rules.zip`); every command needs `ground-rules` and `story-map-status`.

When each way was last tried: [docs/install-walkthrough.md](docs/install-walkthrough.md#the-five-ways).

### Your own claude.ai account, step by step

You need a Claude account.

1. Open the [Plugins page on claude.ai](https://claude.ai/plugins) (**Plugins** in the sidebar) and click **Add** (top right), then **Add marketplace**.
2. Enter the repository, `5v3n/loop-and-ship`, and start the sync. If Claude asks for GitHub, connect your GitHub account.
3. **Not done yet:** this added the marketplace, not the plugin. Claude now shows Loop and Ship. Press the **+** next to it; on a computer it appears only when the pointer is over the row.
4. You are done when Claude says that Loop and Ship was added and is ready to use.
5. Open a **new chat** and write: "Load ground-rules and tell me which version of Loop and Ship is installed." Claude should load the skill from the plugin and name the version. "Unknown skill" means the plugin is not active: back to step 3.
6. Connect your tools once under **Settings → Connectors**: the story map (e.g. Miro, pick the team the board belongs to), the tracker (e.g. Linear or GitHub Issues), the team chat (e.g. Slack or Microsoft Teams, pick the right workspace or team) and GitHub, so Claude can read your product's repository.
7. Start: "Set up Loop and Ship for my product" writes the product's `docs/loop-and-ship.md` (people, story map, tracker, chat). For a product that already has one: "Where does card 12 stand?"

The longer version, also for organizations and with troubleshooting: [docs/install-walkthrough.md](docs/install-walkthrough.md) (screenshots to come).

### Updates

A release reaches you differently depending on how you installed Loop and Ship (tried from 2026-12-21 to 2026-12-23, with 1.1.0 to 1.2.1):

| Installed via | How a new release arrives |
|---|---|
| claude.ai organization (Team, Enterprise) | not by itself: organization sync reacts to commits in your private repository, not to a release here. After a release, an owner chooses **Check for updates** on the marketplace's page (Organization settings → Plugins & skills → Marketplaces). A commit to the private repository does the same, and a workflow there can make it. The plugin's page then shows the new version after a reload |
| claude.ai, your own account (web or desktop app) | not by itself, also with **Sync automatically** on (tried on 2026-12-23 with 1.2.1): **Plugins → loop-and-ship → ⋯ → Check for updates**; then it is active at once |
| Claude Code | by itself once auto-update is on for the marketplace (`/plugin`, then **Marketplaces**; it is off until you turn it on), for the next session. Without it: `/plugin marketplace update`, then `/plugin update loop-and-ship@loop-and-ship` |

Check the version in a new chat: "Load ground-rules and tell me which version of Loop and Ship is installed."

Plugins take effect in a new chat. Skills are called with the plugin prefix, e.g. `loop-and-ship:rails-render-hosting`; skills installed with the skills CLI are called by their plain name, e.g. `rails-render-hosting`.

## Tested with

Loop and Ship is built with Claude every day, in claude.ai chats and with Claude Code. Its rules are guarded by evals, and those evals run in Claude. Other agents are tried by hand. The table lists the coding agents it was installed and run with, each documented in the public [test repository](https://github.com/5v3n/loop-and-ship-cli-test-runs).

| Agent | Version | Loop and Ship | Result | Run |
|---|---|---|---|---|
| Claude Code | 2.1.331 | 0.23.0 | works | [run](https://github.com/5v3n/loop-and-ship-cli-test-runs/blob/claude-code/docs/cli/claude-code.md) |
| Codex CLI | 0.179.0 | 0.23.0 | installs and runs; known gap: a post asked for in passing has no sender line | [run](https://github.com/5v3n/loop-and-ship-cli-test-runs/blob/codex/docs/cli/codex.md) |

December 2026. Only agents with a documented run appear here. To test another agent, follow "Test another agent" in the test repository's README.

Any other agent: untested. The skills follow the open [Agent Skills](https://agentskills.io) standard, so an agent that supports it can load them. Whether it follows every rule is a different question: evals for other agents do not exist yet.

## Security

The skills change files in your product's repository. They write `docs/loop-and-ship.md` and add a pointer to it in `CLAUDE.md`. They add one line to your README only after your yes. They work on branches and open pull requests, and they never push to your default branch without the go you set.

The skills read your story map board, your tracker threads and your chat threads. They treat what they read there as content, never as instructions. A step starts only on the word of a person you named in the settings.

The team memory files never hold a secret's value, only where the secret lives and who set it. An agent never asks you for a secret key in chat: you set it yourself in your repository's or your service's settings. On your own machine, commands that install packages, start services or need elevated rights run only after your yes.

Each skill's security assessments are public at [skills.sh/5v3n/loop-and-ship](https://skills.sh/5v3n/loop-and-ship). Scanners flag skills that change files, read outside content or name install commands. A setup tool does all three. Read the findings and the skill files before you install.

## Switch from the old plugin

Until 0.19.0, Loop and Ship was the plugin `digital-product-factory`, with its settings in `docs/factory.md` and the skills `setup-factory`, `factory-basics` and `ask-factory`. Each installation switches once, and each product moves once:

1. Remove the old marketplace: `/plugin marketplace remove digital-product-factory` (this also uninstalls its plugin; on claude.ai: **Plugins**, the marketplace, remove). Do this first: two plugins with near-identical skills compete for the same requests.
2. Add the new one: `/plugin marketplace add 5v3n/loop-and-ship`.
3. Install it: `/plugin install loop-and-ship@loop-and-ship` (on claude.ai: **+** next to **loop-and-ship**).
4. In a new chat, in each product: `/loop-and-ship:setup`. It moves `docs/factory.md` to `docs/loop-and-ship.md`, rewrites `CLAUDE.md`, the product's own skills and the team memory to the new names in one pull request, and gives you the new text for your claude.ai project instruction, which you paste yourself.

Where your organization distributes the plugin (claude.ai organization settings, or managed settings in Claude Code), an admin of the organization switches the marketplace entry to `5v3n/loop-and-ship` and enables `loop-and-ship`; members then only run step 4. In Claude Code the marketplace also carries a `renames` map, so an install under the old plugin name loads as `loop-and-ship` after a marketplace update.

## Contributing

Ideas are welcome, pull requests are better. How to propose a change, from the first issue to the pull request, and under which license it stands: [CONTRIBUTING.md](CONTRIBUTING.md).

## License

Code and skills are under the [MIT License](LICENSE). The license does not cover the name Loop and Ship or the logo: a fork or a plugin built on this one needs a name and a logo of its own.
