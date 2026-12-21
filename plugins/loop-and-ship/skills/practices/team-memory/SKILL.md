---
name: team-memory
description: "Shared memory for a product across chats and people: read the product's state, decisions and open questions at the start, write findings back with a write lock, keep the files small, and post open team decisions to the decisions channel. Turns single-person chats into asynchronous multiplayer. Use in every factory chat, at the start and whenever something is decided, proven or found."
---

# Team memory

A chat belongs to one person, and chats cannot see each other. What one chat finds is lost to the next, unless it is written down where every chat of the team reads. These rules make three small files the product's shared memory, so chats hand work to each other asynchronously: one chat notes an open question, another reads it hours later and answers it.

Where the files live, the lock file and the decisions channel are set in `docs/loop-and-ship.md` (section Team memory), e.g. a folder in a shared claude.ai project, or `docs/memory/` in the product repo.

## The three files

| File | What goes in |
|---|---|
| `context.md` | Current state: where things are, who can reach what and where it is set (never a secret's value), how the flow runs, findings, costs. A state, not a chronicle |
| `decisions.md` | What applies and why. Newest first. Only what is in force |
| `open-questions.md` | What is open and who it waits for. Newest first. Only what is open |

Read them by name at the start of a chat when the topic suggests it, and say which ones you could read. A search over a large knowledge base can miss a file; name a missing one explicitly. No access to the files (e.g. a terminal session without the project): say so, and fill nothing from memory.

## Writing back

**When:** as soon as something is decided, proven or found, not by the clock. At least once a day. Offer it when a result is clear.

**Where:** finding or new state → `context.md` (change the matching section instead of appending; update the "last updated" line); decision → `decisions.md`; open point → `open-questions.md`.

**No secrets:** memory files never hold a secret: no password, no token, no key, no connection string with credentials. Asked to note a secret, note where it lives and who set it (e.g. "The deploy key is in the host's settings, set by Mia"), never its value, whole or in part. Say in the answer that the value was left out. The files are read at every chat start and, in a repository, stay in its history.

**Settings go to `docs/loop-and-ship.md`, not only to memory.** A decision that changes how the factory runs (a standing go, a WIP limit, who accepts, the release style) is written into `docs/loop-and-ship.md` in the same step (by pull request), and the memory entry points there. Commands read `docs/loop-and-ship.md`, not the memory: a decision left only in memory is silently ignored, and the two contradict each other.

**Who:** the chat itself. Fresh background agents usually lack access to the memory files; a fork has it but carries the whole conversation and is expensive. Write at a natural pause, bundle everything into one sync (one lock, each file read fresh once, changed locally, uploaded, lock released), and tell the person in one sentence that you are writing.

**Cost-effective:** never paste a large file into a tool call. Read it, change it locally with a script (each replacement must match exactly once), upload the local file. Reading costs the whole file, so size is the lever: keep each file under about 10 KB. Resolved questions, superseded decisions and outdated states leave the file at the next sync and go to a monthly archive file (e.g. `archive-2026-12.md`), never back into a large file.

**Formats:**

```
## YYYY-MM-DD · Short title
- Who: name(s)
- Decision: what was decided
- Why: the reason, and the alternatives dropped
- Status: tried · in force · superseded by [entry]
```

```
## Short title of the question
- Asked by: name · since: YYYY-MM-DD
- Question: what exactly
- Waiting for: name / decision / information
- Status: open · being clarified · resolved (→ answer / link)
```

Resolved questions are set to "resolved" with the answer, then archived at the next sync.

**Origin:** a point a person raised carries their name; a point an agent raised carries "<agent> via <name>" with its own name (e.g. "Claude via Mia", "Codex via Mia", with the real person of the product). If it is unclear who you are talking to, ask.

**No scratch files:** write into the three files, not into notes like `state-of-today.md`; those stay behind and the next chat reads an outdated state.

## Write lock

Memory files are replaced as a whole. If two chats write at the same time, the last one wins and the other's entry is gone. One lock covers a whole sync:

1. Read the lock file.
2. If it says `STATUS: locked` and "valid until" is in the future: do not write. Wait a minute or two and read again, at most five times; then tell the person.
3. If it says `STATUS: free` or "valid until" has passed: replace the line with `STATUS: locked · files: <all files this sync writes> · by: <chat of name or scheduled task> · since: <YYYY-MM-DD HH:MM> · valid until: <since + 15 minutes>` (team's time zone). Leave the rest unchanged.
4. Read each target file **fresh**, change it, write it. Never write back an older version held in the chat; the fresh read is the real protection.
5. Release: set the line back to `STATUS: free`, also if writing failed.

The lock is an agreement, not a technical lock; it expires after 15 minutes by itself.

**Memory in a repo instead:** git replaces the lock. Keep the files on their own branch (e.g. `memory`), so a write neither triggers CI and deploys nor needs a pull request. Fetch, change, commit, push; if the push is rejected, fetch again, re-apply the change to the fresh files and push again. Never force-push.

## Open team decisions in chat

Every entry in `open-questions.md` that the team must decide together gets one post in the decisions channel from `docs/loop-and-ship.md`: new ones when created, older ones by the next chat that writes there. Not posted: tasks for one person, reminders, resolved entries, cards that go to review anyway.

- One post per topic; read the channel first and answer in the existing thread if there is one.
- Form (see `ground-rules` for sender and characters): bold short title and who is asked; two to four plain sentences: what is going on, a proposal if there is one, one concrete question; last line asks to reply in the thread.
- Link the post in the entry ("Chat: <link>"). No chat access: note "not yet posted"; the next chat with access posts it.
- Decided in the thread: write it into `decisions.md`, set the question to resolved with a link, and reply briefly in the thread that it is recorded.
- No secrets, passwords or customer data in chat.

## Versions

- **2026-12-06** (Sven Kräuter, Claude): First public version, generalized from the Learn Deeper project memory (in use since 2026-12-01; per product, lock per sync, chat writes itself).
