# storymap.py: turns the positions of the cards on the story map into the two files the dashboard's
# story map reads (columns and cards). The tracker gives status and band live; the map gives place.
#
#   python3 storymap.py map.json
#
# map.json  {"captured_at": ISO time, "board": "<board URL>", "frame": "<frame title>",
#            "activities": [["<name>", left, right], ...],      # from left to right
#            "tasks": [["<name>", left, right], ...],           # the columns; a wide column is one entry
#            "bands": [["<name>", top, bottom], ...],           # slices from top to bottom
#            "cards": [[<number>, x, y, width, "<color hex>", "<title without number>"], ...],
#            "colors": {"#8fd14f": "live", ...}}
# Positions are the board's coordinates of each item's top-left corner. A card belongs to the column
# its middle lies under and to the band its top edge lies in; within a cell, cards are read row by row
# (top to bottom, then left to right), so a wide column keeps the order people see.
import json, sys
from pathlib import Path

# A card whose middle lies up to this many board units right of a column's right edge still belongs to
# that column: cards are often placed a little past the column head, and the gap to the next one is wider.
COLUMN_TOLERANCE = 50

m = json.loads(Path(sys.argv[1]).read_text())
colors = m.get("colors", {})

def activity(x): return next((a for a, l, r in m["activities"] if l <= x <= r), "")
columns = [{"task_no": i + 1, "task": name, "activity": activity((l + r) / 2)} for i, (name, l, r) in enumerate(m["tasks"])]

def column(middle):
    for i, (_, l, r) in enumerate(m["tasks"]):
        if l <= middle < r + COLUMN_TOLERANCE: return i + 1
    return None

def band(y): return next((b for b, top, bottom in m["bands"] if top <= y < bottom), None)
order = [b[0] for b in m["bands"]]

cards = [{"card": str(n), "number": n, "title": f"{n} - {title}", "task_no": column(x + w / 2), "band": band(y),
          "color": colors.get(color.lower(), color), "x": x, "y": y} for n, x, y, w, color, title in m["cards"]]
for c in cards:
    c["row"] = 1 + sum(1 for o in cards if o["task_no"] == c["task_no"] and o["band"] == c["band"] and (o["y"], o["x"]) < (c["y"], c["x"]))
for c in cards:
    c["band_no"] = order.index(c["band"]) + 1 if c["band"] in order else 99
    del c["x"], c["y"]
cards.sort(key=lambda c: (c["task_no"] or 99, c["band_no"], c["row"]))

meta = [{"label": "storymap.py", "value": Path(__file__).read_text(), "type": "code", "lang": "python"},
        {"label": "Input", "value": f"{Path(sys.argv[1]).name}: card positions in frame {m['frame']} on {m['board']}, read {m['captured_at']}"},
        {"label": "Bands from the top", "value": " | ".join(order)}]
Path("map_columns.json").write_text(json.dumps({"rows": columns, "meta": meta}, ensure_ascii=False, indent=1))
Path("map_cards.json").write_text(json.dumps({"rows": cards, "meta": meta}, ensure_ascii=False, indent=1))
unplaced = [c["number"] for c in cards if c["task_no"] is None or c["band"] is None]
print(len(columns), "columns,", len(cards), "cards", f"(not placed: {unplaced})" if unplaced else "")
