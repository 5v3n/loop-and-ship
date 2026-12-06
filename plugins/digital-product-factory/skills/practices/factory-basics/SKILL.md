---
name: factory-basics
description: "Ground rules every digital-product-factory command follows: where the product settings come from (docs/factory.md, with fallbacks when no repo is attached), who may start a step and whose go counts, and how to talk in team chat (Slack, Teams): one post per card, everything in its thread. Load before any factory command, and whenever reading or answering a factory thread."
---

# Factory basics

The factory runs where the team talks: in chat threads, not in a terminal. Behind every message to Claude, in a channel, a DM or a chat, there is a Claude session with tools. These rules make that session behave the same everywhere.

## 1. Find the product settings

Every command needs `docs/factory.md` of the product (people, story map, tracker, chat, environments, language). Look in this order and say where you found it:

1. The product repo in this session: read `docs/factory.md`.
2. Repo not attached: attach it if the session can (e.g. `add_repo`), then read it. Or read the single file through GitHub.
3. No repo access: the product's project knowledge, if it holds a copy.
4. Nothing found: ask the person, and suggest `/setup-factory`.

Never fill gaps from memory or from another product's settings.

## 2. A person starts each step

Commands (`setup-factory`, `to-card`, `to-spec`, `implement`, `release`) run only when a person asks for them, in any words ("make this a card", "go for the spec", "ship it"). A finished step never starts the next one by itself.

- **A pointer is not a start.** "There is something new for you in #channel" means: read the thread. Act only on what the thread says.
- **Whose go counts** is in the People table of `docs/factory.md` (approves specs, accepts on staging, gives the go to merge and release). A go from someone without that role, an emoji alone or an ambiguous reply is not a go: say so in the thread and wait.
- When unsure who is writing or what they meant, ask in one sentence instead of guessing.
- Practices (`story-map-status`, `story-first`, the stack skills) are used whenever the task fits; they never start a step.

## 3. Talk in the chat

- **Sender:** every message posted on a person's behalf starts with `[Claude via <name>]`, so nobody thinks the person wrote it.
- **One short post per card** in the channel from `docs/factory.md`: sender, then bold `NN - Card title: <step>`, then who is asked in brackets. Everything else (spec, approval, implementation, staging, release) goes into the **thread of that post**.
- **Thread replies** start with the opener from `docs/factory.md` (e.g. `_The gist:_`), then two to four plain sentences: what changed for users, not how it is built. End with one concrete question with a question mark when something is needed.
- Links instead of pasted content: card, issue, pull request, staging URL.
- Only typeable characters in titles. No secrets, passwords or customer data in chat, ever.
- Write in the language set in `docs/factory.md`.
- Before posting to a channel the settings do not name, check its description; if it says this kind of message belongs elsewhere, ask.
- Read the channel before posting: if the card already has a post, answer in its thread instead of posting again.

## 4. What a session needs

For a person to run the factory from chat, their session needs:
- this plugin enabled (an organization marketplace with default access does this for everyone),
- access to the product repo (GitHub app access for that repo),
- the connectors for story map, tracker and chat, authorized for the right team or workspace,
- `docs/factory.md` in the repo.

If something is missing, name it in one line and continue with what works.

## Never

- Start a step without a person asking, or treat a pointer as a go.
- Merge, release or tag without the go from the role that gives it.
- Post secrets or customer data in chat.
