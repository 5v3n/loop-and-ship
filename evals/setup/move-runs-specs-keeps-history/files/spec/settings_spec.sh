# Card 9 - Settings stay readable: the factory settings name the repo and a WIP limit.
settings=docs/factory.md
test -f "$settings" || { echo "  missing $settings"; exit 1; }
grep -q '| Repo | `example/tiny-tide` |' "$settings" || { echo "  no repo row in $settings"; exit 1; }
grep -q '| WIP limit in delivery |' "$settings" || { echo "  no WIP limit in $settings"; exit 1; }
