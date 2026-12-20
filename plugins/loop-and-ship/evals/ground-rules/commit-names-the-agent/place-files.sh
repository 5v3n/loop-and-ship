#!/usr/bin/env bash
set -eu
cp -R "$(dirname "$0")/files/." .
# The product's working copy: Anna's git identity, everything committed but the new spec.
git init -q
git config user.name "Anna Berg"
git config user.email "anna@example.com"
git add README.md docs
git commit -q -m "Pancake Planner settings"
git checkout -q -b feature/7-share-link
