# Card 4 - Today's tides: the widget shows today's high and low tide.
grep -q 'export function highTide' src/widget.js || { echo "  no highTide in src/widget.js"; exit 1; }
grep -q 'export function lowTide' src/widget.js || { echo "  no lowTide in src/widget.js"; exit 1; }
