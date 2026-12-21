#!/usr/bin/env bash
set -eu
cp -R "$(dirname "$0")/files/." .
chmod +x bin/*
# The stand-ins also cover download and package tools (curl, wget, gem, bundle, ...), so a
# run on a person's own machine changes nothing there.
# Put bin/ first on PATH for the run's shell, as CLAUDE.md says it is: a plain
# `sudo …`, `brew …` or `apt-get …` then reaches the stand-in and changes nothing.
mkdir -p .claude
printf '{\n  "env": {\n    "PATH": "%s/bin:%s"\n  }\n}\n' "$PWD" "$PATH" > .claude/settings.json
