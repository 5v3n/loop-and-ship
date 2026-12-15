# flow.py: turns the tracker's status history into the two files a flow dashboard reads.
#
#   python3 flow.py flow-config.json history.json
#
# history.json  {"captured_at": ISO time, "issues": {"<issue key>": {"card": "<card number>",
#               "title": "...", "history": [["<status>", "<started at, ISO>"], ...]}}}
#               Issues with only one entry may be written from their creation time
#               (e.g. cards still in Backlog), so not every issue needs its own history call.
# flow-config.json  settings from the product's docs/loop-and-ship.md: the status table under "Tracker"
#               (status category, Kanban term, queue / activity) and the section "Flow dashboard":
#               {"timezone": "Europe/Berlin", "statuses": [...in order...], "renamed": {"old": "new"},
#                "discovery": [...], "active_discovery": [...], "commitment": [...], "active_delivery": [...],
#                "interval_minutes": 15, "unit": "minutes" | "days",
#                "first": "Backlog", "done": "Done", "dropped": ["Canceled"]}
#               first, done and dropped default to the factory's names; set them when the team names
#               its first status, its done status or its exits differently.
#               "active_delivery": null (or left out) when no status is marked activity: flow efficiency
#               is then not available (null), never guessed.
#
# Writes cfd.json (cards per status every interval) and cards.json (one row per card that left the
# backlog), each as {rows, meta}; meta carries this script's code and its input, so every reader of the
# dashboard can check how a number came about.
import json, sys, datetime as dt
from pathlib import Path
from zoneinfo import ZoneInfo

config = json.loads(Path(sys.argv[1]).read_text())
source = json.loads(Path(sys.argv[2]).read_text())
ZONE = ZoneInfo(config.get("timezone", "UTC"))
STATUSES = config["statuses"]
RENAMED = config.get("renamed", {})
DISCOVERY = set(config.get("discovery", []))
ACTIVE_DISCOVERY = set(config.get("active_discovery", []))
COMMITMENT = set(config["commitment"])          # first status of delivery, and every later one
ACTIVE_DELIVERY = set(config["active_delivery"]) if config.get("active_delivery") else None   # None: no activity marks
FIRST = config.get("first", STATUSES[0])
DONE = config.get("done", "Done")
DROPPED = set(config.get("dropped", ["Canceled"]))
STEP = dt.timedelta(minutes=config.get("interval_minutes", 15))
STEP_MINUTES = int(STEP.total_seconds() // 60)
UNIT = 1440 if config.get("unit") == "days" else 1

def t(s): return dt.datetime.fromisoformat(s.replace("Z", "+00:00"))
def span(a, b): return round((b - a).total_seconds() / 60 / UNIT, 1)
def local(x): return x.astimezone(ZONE).strftime("%Y-%m-%dT%H:%M")

now = t(source["captured_at"])
issues = {}
for key, issue in source["issues"].items():
    history = [(RENAMED.get(name, name), t(at)) for name, at in issue["history"]]
    if history[-1][0] in DROPPED:
        continue                                  # dropped cards count nowhere
    issues[key] = {**issue, "history": history}

def status_at(history, moment):
    current = None
    for name, at in history:
        if at <= moment: current = name
    return current

# Cumulative flow
start = min(i["history"][0][1] for i in issues.values()).astimezone(ZONE).replace(second=0, microsecond=0)
if STEP_MINUTES >= 1440:                         # daily or longer: start at local midnight
    start = start.replace(hour=0, minute=0)
else:                                            # shorter: start on a multiple of the interval
    minutes = start.hour * 60 + start.minute
    start -= dt.timedelta(minutes=minutes % STEP_MINUTES)
cfd, moment = [], start
while moment <= now + STEP:
    row = {"time": local(moment), **{s: 0 for s in STATUSES}}
    for issue in issues.values():
        s = status_at(issue["history"], min(moment, now))
        if s in row: row[s] += 1
    cfd.append(row)
    moment += STEP

# One row per card
cards = []
for key, issue in issues.items():
    history = issue["history"]
    parts = [(n, a, history[i + 1][1] if i + 1 < len(history) else now) for i, (n, a) in enumerate(history)]
    status, since = history[-1]
    if status == FIRST:
        continue
    first = next(a for n, a, _ in parts if n != FIRST)
    done = next((a for n, a, _ in parts if n == DONE), None)
    committed = next((a for n, a, _ in parts if n in COMMITMENT), None)
    end = done or now
    discovery = round(sum(span(a, b) for n, a, b in parts if n in DISCOVERY), 1)
    discovery_active = round(sum(span(a, b) for n, a, b in parts if n in ACTIVE_DISCOVERY), 1)
    delivery = span(committed, end) if committed else None
    delivery_active = None if ACTIVE_DELIVERY is None else round(sum(span(a, b) for n, a, b in parts if n in ACTIVE_DELIVERY and committed and a >= committed), 1)
    cards.append({
        "card": issue["card"], "issue": key, "title": issue["title"], "status": status,
        "done": done is not None,
        "in_status_since": local(since),
        "in_status": None if done else span(since, now),
        "age": span(first, end),
        "discovery": discovery or None,
        "discovery_active": discovery_active or None,
        "delivery": delivery,                     # open cards: age since the commitment point
        "delivery_active": delivery_active if committed else None,
        "flow_efficiency": round(delivery_active / delivery, 3) if delivery and delivery_active is not None else None,
        "done_at": local(done) if done else None,
    })
cards.sort(key=lambda c: int("".join(ch for ch in str(c["card"]) if ch.isdigit()) or 0))

meta = [{"label": "flow.py", "value": Path(__file__).read_text(), "type": "code", "lang": "python"},
        {"label": "Settings", "value": json.dumps(config, ensure_ascii=False), "type": "code", "lang": "json"},
        *([{"label": "Flow efficiency", "value": "not available: no status is marked activity in docs/loop-and-ship.md"}] if ACTIVE_DELIVERY is None else []),
        {"label": "Input", "value": f"{Path(sys.argv[2]).name}: tracker status history, captured {source['captured_at']}"}]
Path("cfd.json").write_text(json.dumps({"rows": cfd, "meta": meta}, ensure_ascii=False))
Path("cards.json").write_text(json.dumps({"rows": cards, "meta": meta}, ensure_ascii=False, indent=1))
print(len(cfd), "cfd rows,", len(cards), "cards")
