## Loop and Ship
This repo uses the `loop-and-ship` skills. Product settings: `docs/loop-and-ship.md`.

## Branches
- `production` is the default branch and what users install. Only the control room moves it, after Sven's go to release: fast-forward to the accepted commit on `main`, never a force-push, never a commit of its own; no standing go. Where the session cannot push, it gives Sven the commands (card 196).
- Branch from `main`, open pull requests against `main` (GitHub proposes `production`: change it).
- Every pull request names its card: `Refs #NN` in the description. No card yet: create one first (`to-card`), before the work starts.
- A fresh clone checks out `production`: run `git fetch origin main && git checkout main` first, and read `docs/loop-and-ship.md` from `main`.
