# digital-product-factory
What if Heinemeyer Hansen, Matt Pocock and Jeff Gotthelf had a brainchild? Meet the ai powered digital product factory

**TODO**: [![skills.sh](https://skills.sh/b/5v3n/digital-product-factory)](https://skills.sh/5v3n/digital-product-factory)

**Multiplayer by design.** Claude chats belong to one person, even on team plans: nobody else writes in your chat. Product work is a team sport. The factory moves the work into the team's own chat (Slack, Teams), where several people talk in one thread, ask Claude in plain words, and approve, accept and ship. Accountabilities the team agrees on decide whose go counts: a person, several people or the whole team, Kanban style rather than prescribed roles. Not human in the loop, but **team in the loop**: single-player AI becomes multiplayer AI. The state lives where everyone can see it: story map, tracker, repo and thread, not inside one person's chat. And because each chat writes what it found into a small **team memory** that every other chat reads, chats of different people hand work to each other, live in the thread and asynchronously through the memory.

## The workflow

![From story map card to live: the team talks in team chat, Claude runs each step (draft)](docs/workflow-draft.png)

Draft. Also as [PDF](docs/workflow-draft.pdf); source: [docs/workflow-draft.html](docs/workflow-draft.html).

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
| [`factory-basics`](plugins/digital-product-factory/skills/practices/factory-basics/SKILL.md) | practice | Where settings come from, who may start a step and whose go counts, how to talk in chat threads | ready |
| [`team-memory`](plugins/digital-product-factory/skills/practices/team-memory/SKILL.md) | practice | Shared state, decisions and open questions across chats and people, with a write lock | ready |
| [`story-map-status`](plugins/digital-product-factory/skills/practices/story-map-status/SKILL.md) | practice | Map leads, tracker mirrors; waiting/active statuses; flow efficiency | ready |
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

## TODO

Until the factory tracks itself (see the last item), open work lives here.

- [ ] **Workflow diagram**: the draft is in the README (`docs/workflow-draft.*`). Content about 80% ready; the look is still too generic.
- [ ] **Agent-neutral wording**, so the skills also run in Codex, Copilot and other agents: sender prefix `[<agent> via <name>]` instead of `[Claude via <name>]`; no Claude-only tool names (`add_repo`, `.claude/agents/`) without a neutral fallback; connectors described by job (story map, tracker, chat), not by product.
- [x] **Does the merge to staging need a human?** No (decided 2026-12-06): "Merge to staging: on green CI" is a setting in `docs/factory.md`; the human stays for acceptance and release (0.8.0).
- [x] **WIP limit instead of a go after the spec:** standing gos for spec and implement, each bound by a WIP limit (0.10.0).
- [ ] **Order by impact/effort or WSJF** (cherry on top; impact ÷ effort tried at PhoDoodle3000 and in `story-map-status` since 0.10.0, WSJF still open): an alternative "Order of work" in `docs/factory.md`, ranking **within the current slice** (across slices it would break the walking skeleton). Scores are settled in refinement and part of the definition of ready: **effort** led by whoever builds it, **impact** (for WSJF: business value, time criticality, risk reduction / opportunity enablement) led by whoever holds the product owner accountability: a product owner, the team together (as at Learn Deeper), or both (a product owner who decides with the team); set in the People table as a working agreement. In a one-person setup (e.g. PD3K) that is a refinement between the person and the agent. Scores go on the card and are mirrored to the tracker (e.g. effort or job size as estimate). Claude computes the ranking (impact ÷ effort, or cost of delay ÷ job size), proposes it in the thread and, after a go, writes the rank into the card descriptions (cards are not moved for it); the map stays leading.
- [ ] **Feature flags** (medium term): every visible change ships behind a flag that is off in production; acceptance switches it on. Deploy and release become two steps, and unaccepted cards no longer block `main`. Possible tool: PostHog feature flags, if the product already uses PostHog.
- [ ] **A private "shop window" repo for public plugins in an organization.** The problem: organization sync only accepts private or internal repositories (seen 2026-12-07: the public fork `5v3n/humanizer` does not show up, the private repos do). Adding a public repo for your own account works (walkthrough part B), but then everyone has to do it once. And once this repo goes public, organizations cannot sync it directly either.
  Approach: one small private repository per organization, e.g. `Learn-Deeper/claude-plugins`, that contains no plugin code, only a `.claude-plugin/marketplace.json` that points to the public repositories:
  ```json
  {
    "name": "learn-deeper",
    "owner": { "name": "Learn Deeper" },
    "plugins": [
      { "name": "humanizer", "source": { "source": "github", "repo": "5v3n/humanizer" } },
      { "name": "digital-product-factory", "source": { "source": "git-subdir", "url": "https://github.com/5v3n/digital-product-factory.git", "path": "plugins/digital-product-factory" } }
    ]
  }
  ```
  The owner syncs this private repo once (walkthrough part A); organization sync then fetches the public plugins without credentials, and with automatic sync, updates come along. Own private plugins can sit in the same repo as folders (`"source": "./plugins/<name>"`). Steps: create the repo (a human), add the file, sync it, check that both plugins appear in the Inventory, then document it under "Install" and in the walkthrough. To check on the way: the exact `git-subdir` fields in the marketplace reference, and whether a plugin from a public source keeps syncing automatically.
- [ ] **Clarify the license** before going public: MIT for now; check whether it fits skills that are mostly prose (alternatives: Apache 2.0, CC BY 4.0 for docs), and who holds the copyright.
- [ ] **Brute-force install: download a .zip**: a plain download for when marketplace, plugin settings and npx are not an option. Every GitHub Release carries the plugin (and each skill) as a .zip asset, built by a small GitHub Action on release so it never drifts from the tag. Then: download, unzip into `~/.claude/skills/` or the project's `.claude/skills/`, or upload a skill .zip in the claude.ai skill settings. Link it from "Install" and from the walkthrough. Check: which zip layout claude.ai accepts for an upload (one folder with `SKILL.md` per zip?).
- [ ] **Install walkthrough for non-techies**, with screenshots. Text draft: [docs/install-walkthrough.md](docs/install-walkthrough.md); screenshots to come (from the team). Covers claude.ai settings step by step (organization marketplace for Team and Enterprise, own plugin settings for Pro and Max), checking that the plugin is active in a new chat, connecting the connectors for story map, tracker and chat. No terminal, no npx.
- [ ] **skills.sh badge** under the title when the repo goes public. `npx skills add 5v3n/digital-product-factory --list` lists all 13 skills (checked 2026-12-07, skills CLI, private repo with Git login).
- [ ] **Idea: an AI maturity model for self-assessment**, derived from the Kanban Maturity Model (personal optimization, then team optimization, and onward): single-player AI with a human in the loop, multiplayer AI with the team in the loop, and what comes after.
- [ ] **Team memory in the repo or in a claude.ai project?** Project: every chat in the project reads it without repo access, but no history and claude.ai only. Repo (own branch): versioned, readable from any agent and surface, git replaces the lock, but everyone needs repo access. Try the repo variant with the factory for the factory.
- [ ] **Watch the new Claude Projects** (coordinator, parallel threads, project memory; beta for Pro and Max since September 2026, Team and Enterprise planned). Still single-player today. Once a team can share one: can `team-memory` write into the project memory instead of its own files, and can `to-spec` and `implement` run as threads instead of agent files?
- [ ] **Compare our USPs and offer with what the platforms ship** (team in the loop, team memory, chat-first, story first): Claude first (MVP), then ChatGPT and Microsoft Copilot. What do they already cover, where do we stay different?
- [ ] **Stable channel: `main` is not production** (before going public). Today every merge with a version bump reaches every user at once; until then, green evals and Sven's acceptance on the pull request are the only gate (`docs/factory.md`). First a spike with a personal Pro account: does the claude.ai sync honour the `version` in `plugin.json`, and a `ref`/`sha` on a `git-subdir` source? Then one of two ways: **A** raise the version only in a release pull request (cheap, changes the rule "bump in every skill pull request"); **B** pin the marketplace source to the release tag and add a second entry `digital-product-factory-edge` on `main` for testing (cleaner, fits the shop window repo, which uses `git-subdir` anyway). Change the bump rule only together with this card.
- [ ] **A ticket system for the DPF (the factory for the factory):** run `/setup-factory` on this repo with GitHub Issues as the tracker, and move this list there. Good test for a tracker other than Linear.

## Releases

Every change to a skill raises the version in `plugins/digital-product-factory/.claude-plugin/plugin.json` (semantic versioning: patch for wording, minor for new or changed behaviour, major for breaking renames) and adds a section to [CHANGELOG.md](CHANGELOG.md) in the same pull request. After the merge, a maintainer creates the GitHub Release `vX.Y.Z` on the merge commit, with that whole section as its notes, heading included, as Markdown (e.g. `awk '/^## X.Y.Z/{f=1} /^## <previous>/{f=0} f' CHANGELOG.md > notes.md`); this also creates the tag. Agents in sandboxed sessions usually may neither push tags nor create tags or releases through the GitHub API (both refused with 403 on 2026-12-06): they prepare the exact command, e.g. `gh release create vX.Y.Z --target <merge-sha> --title vX.Y.Z --notes-file notes.md`, and check the result afterwards.

## Install

- **Claude Code:** `/plugin marketplace add 5v3n/digital-product-factory`, then `/plugin install digital-product-factory@digital-product-factory`.
- **claude.ai, Team or Enterprise:** an owner adds this repo once as an organization marketplace (Organization settings → Plugins & skills → sync from GitHub); default access decides who gets it.
- **claude.ai, Pro or Max:** each person adds the marketplace once in their own plugin settings.
- **Any agent with the [skills CLI](https://skills.sh/docs/cli)** (Claude Code, Codex, Cursor, Copilot and many more): `npx skills add 5v3n/digital-product-factory`. It finds all 13 skills and asks which to install and for which agents; `--list` only shows them, `--skill <name>` picks single ones, `-a claude-code` picks the agent, `-g` installs for your user instead of the project. While the repo is private, the CLI uses your Git login (credential helper, GitHub CLI or SSH).

Plugins take effect in a new chat. Skills are called with the plugin prefix, e.g. `digital-product-factory:rails-render-hosting`; skills installed with the skills CLI are called by their plain name, e.g. `rails-render-hosting`.
