# Contributing to Loop and Ship

Ideas are welcome, pull requests are better. Loop and Ship builds itself card by card, and a contribution from outside takes the same way: a card first, then a failing spec, then the change.

## An issue first

Every change starts as an issue, however small, a typo included: [open an issue](https://github.com/5v3n/loop-and-ship/issues/new). One line is enough: what you noticed or want, and where. Sven turns it into a card on the story map and in the tracker, and says in the issue when it is ready to build.

Your pull request names its card in the description with `Refs #NN`. There is no pull request without its card, for the maintainer as for everyone else.

## One problem per pull request

A pull request solves one problem, the one its card describes. Anything else you notice on the way becomes an issue of its own.

Its description is complete:

- what changes, in two or three plain sentences,
- the card (`Refs #NN`),
- the red and the green: the spec or eval output that failed before your change and passes with it.

Open pull requests against `main`. GitHub proposes `production`, the branch people install from; change it to `main`.

## Specs and eval cases first

Loop and Ship works story first: the spec comes before the change, and it fails before it passes.

- **The page and the scripts** (`site/`, `bin/`) have specs in RSpec. Write the spec for your card, see it fail, then make it pass. Run the whole suite with `bundle install` once, then `bundle exec rspec`.
- **A skill** (`plugins/loop-and-ship/skills/`) has eval cases in `evals/<skill>/`, outside the plugin, so people who install it do not get them. Whoever changes a skill writes its eval cases, pushes and runs them: `bin/eval <issue> <branch> --case <case name> --runs 1` puts plugin and cases together in a worktree of its own, at the commit you pushed, checks for free that every case loads, and then runs the one case with and without the plugin. One `--case` per call: with several, only the last one runs. Only the free check: `bin/eval <issue> <branch> --max-cost-usd 0`.
- In the pull request, report each case with and without your change, so the review sees that the case fails without it and passes with it.

A change to a skill also raises the plugin's version in `plugins/loop-and-ship/.claude-plugin/plugin.json` and gets a section in `CHANGELOG.md`.

## License

Contributions stand under the [MIT License](LICENSE), like the rest of the repo. There is no Contributor License Agreement to sign and no `Signed-off-by` line to add to your commits: opening a pull request is enough. The license does not cover the name Loop and Ship or the logo.

## Questions

Ask in a [GitHub issue](https://github.com/5v3n/loop-and-ship/issues/new), not by e-mail, so the answer is there for the next person too. Sven reviews and merges every pull request.
