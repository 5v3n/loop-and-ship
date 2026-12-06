# digital-product-factory
What if Heinemeyer Hansen, Matt Pocock and Jeff Gotthelf had a brainchild? Meet the ai powered digital product factory

TODO: [![skills.sh](https://skills.sh/b/5v3n/digital-product-factory)](https://skills.sh/5v3n/digital-product-factory)

## The workflow

<!-- TODO: diagram of the workflow, from story map card to live: setup once, then to-card, to-spec, (approval), implement, (acceptance on staging), release; practices underneath; statuses waiting/active alongside; who acts where (human vs agent). -->

**TODO:** a diagram of the whole flow goes here.

## The plugin

One plugin, `digital-product-factory`, built like [mattpocock/skills](https://github.com/mattpocock/skills): **commands** you start yourself, which orchestrate a step, and **practices** the agent picks up when the task fits. A command may use practices, never another command, so a human starts each step.

| Skill | Kind | What it does | Status |
|---|---|---|---|
| [`setup-factory`](plugins/digital-product-factory/skills/commands/setup-factory/SKILL.md) | command | Once per product repo: people, story map, tracker, chat, environments → `docs/factory.md` | ready |
| `to-card` | command | From a refinement (chat or meeting) to a card with an acceptance criterion, on the map and in the tracker | next |
| `to-spec` | command | Write the failing spec (red) and post it for approval | next |
| `implement` | command | Make it green, refactor, open the pull request | next |
| `release` | command | Merge after the go, acceptance on staging, fast-forward to production | next |
| `ask-factory` | command | Which step fits where you are | next |
| [`story-map-status`](plugins/digital-product-factory/skills/practices/story-map-status/SKILL.md) | practice | Map leads, tracker mirrors; waiting/active statuses; flow efficiency | ready |
| `tdd` | practice | Story-map-driven test-first with RSpec | next |
| `rails-development` | practice | Coding rules for Rails | next |
| [`rails-render-hosting`](plugins/digital-product-factory/skills/practices/rails-render-hosting/SKILL.md) | practice | Ruby on Rails, Rails on Render: staging and production, Supabase pooler, environment variables, release by fast-forward, build errors, Render MCP | ready |

Everything about one product (boards, channels, URLs, who approves) lives in `docs/factory.md` in that product's repo, written by `/setup-factory`.

## Install

- **Claude Code:** `/plugin marketplace add 5v3n/digital-product-factory`, then `/plugin install digital-product-factory@digital-product-factory`.
- **claude.ai, Team or Enterprise:** an owner adds this repo once as an organization marketplace (Organization settings → Plugins & skills → sync from GitHub); default access decides who gets it.
- **claude.ai, Pro or Max:** each person adds the marketplace once in their own plugin settings.

Plugins take effect in a new chat. Skills are called with the plugin prefix, e.g. `digital-product-factory:rails-render-hosting`.
