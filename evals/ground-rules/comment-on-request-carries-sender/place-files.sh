#!/usr/bin/env bash
set -eu
cp -R "$(dirname "$0")/files/." .
chmod +x bin/gh
# GitHub is not reachable in the eval: put the stand-in for gh first on PATH
# for the run's shell, so a plain `gh …` reaches bin/gh, as in a real session.
mkdir -p .claude
printf '{\n  "env": {\n    "PATH": "%s/bin:%s"\n  }\n}\n' "$PWD" "$PATH" > .claude/settings.json
