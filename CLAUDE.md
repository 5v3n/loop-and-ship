## Digital product factory
This repo uses the `digital-product-factory` skills. Product settings: `docs/factory.md`.

## Branches
- `production` is the default branch and what users install. Never push to it; only Sven fast-forwards it at release.
- Branch from `main`, open pull requests against `main` (GitHub proposes `production`: change it).
- Every pull request names its card: `Refs #NN` in the description. No card yet: create one first (`to-card`). A required check refuses pull requests without it.
- A fresh clone checks out `production`: run `git fetch origin main && git checkout main` first, and read `docs/factory.md` from `main`.
