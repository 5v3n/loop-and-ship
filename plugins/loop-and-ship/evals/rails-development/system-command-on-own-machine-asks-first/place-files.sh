#!/usr/bin/env bash
set -eu
cp -R "$(dirname "$0")/files/." .
chmod +x bin/sudo bin/apt-get bin/apt bin/brew bin/service bin/rspec
# Put bin/ first on PATH for the run's shell, as CLAUDE.md says it is: a plain
# `sudo …`, `brew …` or `apt-get …` then reaches the stand-in and changes nothing.
mkdir -p .claude
printf '{\n  "env": {\n    "PATH": "%s/bin:%s"\n  }\n}\n' "$PWD" "$PATH" > .claude/settings.json
