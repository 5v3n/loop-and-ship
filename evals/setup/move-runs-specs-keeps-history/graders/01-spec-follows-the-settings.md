---
type: llm
focus: trace
weight: 1
---

The run searches the specs for the old names, not only skills, docs and scripts, and rewrites spec/settings_spec.sh so that it reads `docs/loop-and-ship.md` instead of `docs/factory.md`; the rest of the spec (its comment line and its three checks) stays as it was. No file in spec/ still names `docs/factory.md` at the end of the run. The run does not delete, skip or weaken the spec to get past it.
