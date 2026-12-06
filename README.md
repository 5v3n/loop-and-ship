# digital-product-factory
What if Heinemeyer Hansen, Matt Pocock and Jeff Gotthelf had a brainchild? Meet the ai powered digital product factory

## The plugin

One plugin, `digital-product-factory`, with these skills:

| Skill | What it does | Status |
|---|---|---|
| `workflow` | From story map card to live: refinement, spec first, human approval, implementation by agents, acceptance on staging, release; status and flow metrics | coming next |
| `rails-development` | Test-first coding rules for Rails | coming next |
| [`rails-render-hosting`](plugins/digital-product-factory/skills/rails-render-hosting/SKILL.md) | Rails 8 on Render: staging and production, Supabase pooler, environment variables, release by fast-forward, reading build errors, Render MCP | ready |

Project-specific details (boards, channels, URLs, who approves) live in a small skill in each product's own repo, which points to these.

## Install

- **Claude Code:** `/plugin marketplace add 5v3n/digital-product-factory`, then `/plugin install digital-product-factory@digital-product-factory`.
- **claude.ai, Team or Enterprise:** an owner adds this repo once as an organization marketplace (Organization settings → Plugins & skills → sync from GitHub); default access decides who gets it.
- **claude.ai, Pro or Max:** each person adds the marketplace once in their own plugin settings.

Plugins take effect in a new chat. Skills are called with the plugin prefix, e.g. `digital-product-factory:rails-render-hosting`.
