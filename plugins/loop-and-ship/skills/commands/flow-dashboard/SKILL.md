---
name: flow-dashboard
description: "Use when a person asks for a flow dashboard of a product, or to refresh one (\"refresh\", \"update the dashboard\"): story map progress toward the next slice, cumulative flow, ageing of the cards in work, and a table per card, built from the tracker's status history and the story map, with all product settings from docs/loop-and-ship.md. Reads the board and the tracker; changes no card."
---

# /flow-dashboard

Command: runs only when a person asks. It reads the story map and the tracker and writes only the dashboard; it never changes a card, an issue or a status.

**Settings:** everything product-specific comes from the section "Flow dashboard" in `docs/loop-and-ship.md` (see `ground-rules`, 1), together with "Story map" and "Tracker": the dashboard link, tracker team, board and frame, band order, interval, unit, percentile lines, the date from which the history is reliable, and the headline. **Statuses, commitment point, delivery point, exits and active statuses come from the status table under "Tracker"** (status category, Kanban term, queue / activity; see `story-map-status`, "The team's statuses"): first status, the commitment point and every later status, the delivery point as done, the statuses in the category canceled as dropped, the statuses marked activity as active, discovery from the category in discovery. Do not ask for these when the table has them. Without a status table, the lines "Commitment point", "Active in delivery" and "Discovery" of an older section "Flow dashboard" still count, and without those the detailed model applies. If the section "Flow dashboard" is missing, ask for its values and offer to write them there; never copy them from another product's dashboard.

## What the dashboard shows

From top to bottom, in the product's language:

1. **Headline sentence and tiles:** cards live, delivery time median, flow efficiency median, cards begun and not done. Delivery time (Lead Time) and flow efficiency are always shown: they are what the dashboard is for. While the settings say the history is not reliable yet, or few cards are done, mark both as not meaningful yet and say why in one line next to them. **Flow efficiency needs statuses marked queue or activity:** without these marks it is shown as not available, with that reason, and no value; never guess which statuses are active.
2. **Story map progress:** one sentence per leading band (e.g. "Walking skeleton: 9 of 9 live. In the MVP 4 of 12 live, 2 in work, 3 ready."), a bar live / in work / ready / open, and the map itself: columns and order from the board, band (milestone) and status live from the tracker. Bands in the order the settings give, then the rest, the inbox last. A band with no cards yet shows "0 of 0", so check the live data before trusting it.
3. **Cumulative flow:** cards per status per interval. Done is stacked at the bottom, Backlog at the top; the **legend and the tooltip read in workflow order** (Backlog first, Done last), not in stacking order.
4. **Ageing** (Vacanti, Zheglov): only cards in work, one dot per card in the column of its current status, age since the commitment point. Dashed lines for 50 and 85 % of the delivery times of done cards, a dot above 85 % in the critical color; no lines when the history is not reliable. Time in the current status goes into the tooltip and the table, not on the axis. Log axis when ages span minutes to days. Labels must not overlap (the check fails otherwise): try positions above and below each dot, skip the label if none is free.
5. **Per card:** card, status, time in status, discovery, delivery, active, flow efficiency, live at. Sorted by status, done cards first.
6. **How the numbers come about:** source, capture time, commitment point and how it changed, known gaps in the history.

## Steps

**Keep it to few rounds** (see "Cost-effective by default" in `ground-rules`).

1. **Settings and tools in one round:** `docs/loop-and-ship.md`, the tracker's issue list (id, title, status, milestone, labels), and the board items of the frame (cards with position, width, color; column heads; band labels). The free Miro plan allows about 100 calls a day: search the frame with one regex per kind and page through it, do not open cards one by one.
2. **History:** the tracker's status history for every issue that left the backlog (Linear: `get_issue` with `stateHistory`). An issue still in Backlog needs no call: write it with one entry from its creation time. Map renamed statuses with the setting "Renamed statuses"; the tracker returns current names. Set `first`, `done` and `dropped` in `flow-config.json` from the status table (first status, delivery point, every status in the category canceled), and `active_delivery` only from statuses marked activity; leave it out when none is marked, and `flow.py` reports flow efficiency as not available.
3. **Compute in code, not in prose:** write `history.json` and `map.json` as the scripts' headers describe, a `flow-config.json` from the settings, then run `scripts/flow.py` and `scripts/storymap.py`. They write `cfd.json`, `cards.json`, `map_columns.json` and `map_cards.json`, each with the script and its input as meta, so every reader can check a number.
4. **Build or update the page:** a Data (dashboard) artifact when the session offers that type, otherwise a self-contained page. The story map's status and band come from a **live query** of the tracker with the viewer's own access (the files only give place and order), so the map stays current between refreshes; the four files are uploaded as data. On a refresh, replace the files and change the page only where the settings or the board changed.
5. **Check:** run the artifact's own check if there is one; compare three numbers with the tracker by hand (cards live, one delivery time, one card in work); open the page.
6. **Report** in two or three lines: what changed since the last refresh (cards live, new cards in work, the oldest card in work and how long), and any mismatch between map and tracker (`story-map-status`, two-way sync). Do not fix the mismatch here; name it.

## Refresh

"Refresh" repeats steps 1 to 5 with the history and the board. When the board cannot be read (daily limit, no access), keep the last map snapshot, say so in "How the numbers come about" with its date, and refresh the rest. A viewer who sees old values while the files are new has a cached live query: reload the page.

## Reading the numbers

- **Delivery** runs from the commitment point to the delivery point (Lead Time, or System Lead Time, in "Essential Kanban Condensed"); for open cards it is the age since the commitment point. **Discovery** (the statuses in the category in discovery, up to the input queue) is reported separately. Flow efficiency = time in active delivery statuses ÷ delivery time (`story-map-status`), only where statuses are marked activity.
- The commitment point is a set: its first status and every later one. A card that never passed the first one (e.g. built before In Specification existed) is committed at the first later status it reached; note the date of such a change in the settings.
- A status that is not used regularly yet (e.g. In Review before the team started setting it) makes flow efficiency too low for those cards; name them under "How the numbers come about".
- Bulk status changes (a new status model introduced in one go) make the history before that moment unreliable: set "History reliable since", mark delivery time and flow efficiency as not meaningful yet, and leave only the percentile lines out until enough cards finished after it. The same holds when statuses are set after the work instead of when it starts.

## Never

- Change a card, an issue or a status from this command.
- Take statuses, thresholds or names from another product's dashboard.
- Estimate a number in prose instead of computing it from the history.
