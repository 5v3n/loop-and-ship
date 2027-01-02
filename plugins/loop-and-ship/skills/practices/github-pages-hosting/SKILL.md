---
name: github-pages-hosting
description: "Host a static site (HTML, CSS and scripts without a build step) on GitHub Pages: a person switches Pages on, the source that fits the site's folder, the plan limit for private repositories, looking at a change locally when there is no staging, the merge to main as the release, checking the Pages run and the 10-minute cache, and production as an optional next stage. Use whenever a static product on GitHub Pages is set up, looked at before it goes live (also when writing its Ready for Review reply), released or debugged, and before a person is asked for anything a service of such a site needs (a key, a token, a secret, e.g. for a form or database service), also when they only ask what is needed: which key may sit in the repository, and where the person sets a secret themselves."
---

# GitHub Pages hosting

How to run a static product on GitHub Pages with as little configuration as possible: Pages serves `main`, one setting switches it on, and the merge of an accepted pull request after the go is the release. The lighter sibling of `rails-render-hosting`. Project values (repository, site folder, address, who gives the go) live in `docs/loop-and-ship.md` of the product repo (see `/loop-and-ship:setup`), not here.

## Plan limit: only when it applies

On GitHub Free, Pages needs a **public** repository; GitHub Pro, Team and Enterprise also publish from private ones. Read the repository's visibility from `docs/loop-and-ship.md` (or ask).

- **Private repository on a plan that may be Free:** say so before any setup step, name the ways forward (make the repository public, or a paid plan) and ask which one. Write no setup steps as if Pages would work today.
- **Public repository:** do not open with the limit; it does not apply.

## Setup: a person switches Pages on

The first answer to "set up hosting" says, in this order, before any other hosting step and also when the change itself waits for its card:

1. **A person with admin rights on the repository switches Pages on.** The agent cannot (the setting is not reachable through the usual connectors), so it never claims to have done it. The path: Settings → Pages → Build and deployment → Source, with the source from the table below.
2. **The workflow** the agent adds, if the source is "GitHub Actions".
3. **The check that follows:** once Pages is on, the agent checks that the site answers at its address, `https://<owner>.github.io/<repo>/` (or the custom domain), and says where: in the person's browser or the built-in browser when the sandbox cannot reach the site, plus the Pages run's result. A green run alone is not the check.

Which source depends on where the site lives on `main`:

| Site lives in | Source | Then |
|---|---|---|
| the repository root or `/docs` | Deploy from a branch | branch `main`, folder `/` or `/docs` |
| any other folder (e.g. `site/`) | GitHub Actions | a workflow that publishes that folder on every push to `main` (below) |

"Deploy from a branch" serves only the root or `/docs`. By default `main` is what goes live: no extra branch and no change to an environment. Do not propose a separate `gh-pages` branch (GitHub's old default for project sites; it needs a copy step per release) or a `production` branch as the default; `production` is the next stage below, for teams that ask for it.

Workflow for the "GitHub Actions" source, `.github/workflows/pages.yml` (change `path`):

```yaml
name: Pages
on:
  push:
    branches: [main]
  workflow_dispatch:
permissions:
  contents: read
  pages: write
  id-token: write
concurrency:
  group: pages
  cancel-in-progress: false
jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v7
      - uses: actions/configure-pages@v6
      - uses: actions/upload-pages-artifact@v5
        with:
          path: site

  deploy:
    needs: build
    runs-on: ubuntu-latest
    environment:
      name: github-pages
      url: ${{ steps.deployment.outputs.page_url || steps.second_try.outputs.page_url }}
    steps:
      - id: deployment
        uses: actions/deploy-pages@v5
        continue-on-error: true
      - if: steps.deployment.outcome == 'failure'
        run: sleep 60
      - id: second_try
        if: steps.deployment.outcome == 'failure'
        uses: actions/deploy-pages@v5
```

**Why two jobs and a second try:** `deploy-pages` asks only once for the uploaded page, and right after the upload GitHub sometimes does not list it yet; the run then fails with "No artifacts named "github-pages" were found for this workflow run" (a known fault, [issue 451](https://github.com/actions/deploy-pages/issues/451), also in v5). The second job starts some seconds later, and a failed deploy is tried once more after a minute. Keep both when you adapt the workflow.

**An old workflow in the product** (upload and deploy in one job, or older major versions than above): whenever you release or look into a Pages run, read `.github/workflows/pages.yml`. If it is the old one, tell the person in one sentence that its first run after a release can fail because it uploads and deploys in one job, and propose the workflow above as a card of its own. Say it at every release until it is changed, never hold the release back for it, and change nothing and create no card without a yes.

**The check after switching on** (step 3 above): the sandbox often cannot reach the site or the backend it calls (e.g. Supabase), so the person opens the address, or the built-in browser does; the Pages run's result (below) comes on top. Write the address into `docs/loop-and-ship.md`.

**Keys:** a publishable key (e.g. Supabase's anon or publishable key) may sit in the repository. The agent never asks a person for a secret key or a database password in chat, and a secret never goes into the repository or into a file of the session. The person sets a secret themselves, in the repository's or the service's settings (e.g. an Actions secret or a secret of the `github-pages` environment). Name that place with a direct link, the full address: for a GitHub repository its secrets page, e.g. `https://github.com/<owner>/<repo>/settings/secrets/actions`. A click path alone leaves the person searching. Say which name the secret gets; the workflow reads it by that name. A secret pasted into the chat is not used: ask the person to rotate it.

## Looking at a change before it is live

Without staging, a change is looked at locally on its branch. **Every Ready for Review reply carries the commands, ready to copy, for a fresh terminal**: fetch and switch to the pull request's branch, serve the site's folder, and the address to open. Use the preview command from `docs/loop-and-ship.md` if it names one; otherwise write "In your clone of the repository:" and below it:

```
git fetch origin <branch>
git switch <branch>
python3 -m http.server 3000 --directory <site folder>
```

Open http://localhost:3000. On a phone: the computer's IP with `http://`. After switching branches, reload hard (Cmd+Shift+R) or use a private tab. Back with `git switch main`. Never send a copied snapshot of the files instead: it goes stale with the next commit.

**The thread belongs to everybody, a folder to one person.** In the thread, say "in your clone of the repository" and write no path from a person's computer and no `cd` with a placeholder, also when you know the path: for everybody else the command fails, and a path can hold a user name or a client's name. In the chat with the person, the full `cd` for their computer is fine.

## Release: the merge to `main`

The merge is the release. After the acceptance on the pull request and the go from the person who gives it (People table in `docs/loop-and-ship.md`):

1. **Merge the pull request into `main`** in the merge style the settings name (e.g. `gh pr merge <n> --merge`). No other branch is created or moved, and nothing is deployed by another route. If the session may not merge, give the person the command.
2. **Check the Pages run for the merge commit** before calling the release live: `gh api "repos/<owner>/<repo>/actions/runs?branch=main&head_sha=<sha>"` (the workflow `Pages`, or `pages-build-deployment` for "Deploy from a branch") until its conclusion is `success`. A failed run: read its log, nothing is live.
   **Start a fresh run, never re-run the failed one:** `gh workflow run pages.yml --ref main` (or "Run workflow" on the workflow's page). A re-run can upload the page a second time and then fails with "Multiple artifacts". If the log says "No artifacts named "github-pages" were found", the person's change is not the cause: the deploy asked before GitHub listed the upload. Say so, and look at the workflow ("An old workflow in the product" above).
3. **Say that the site can show the old state for about 10 minutes**: GitHub Pages serves files with a cache of about 10 minutes. Check the live page after that, or with a new query string (`?v=2`). Link preview pictures are kept by their address in chat apps: a new picture gets a new file name.
4. **Name an old workflow** in the same answer, if `.github/workflows/pages.yml` is one ("An old workflow in the product" above): one sentence and the proposed card.

## Next stage: a `production` branch

For a team that wants to collect merges on `main` before they go live, Pages can serve a `production` branch that the person with the go fast-forwards at release (as Loop and Ship itself does). Say what it costs before proposing it: GitHub lets only the default branch deploy to the `github-pages` environment by default, so either `production` becomes the default branch (then every new pull request has to be pointed at `main` by hand), or a person allows `production` under Settings → Environments → github-pages → Deployment branches. Without one of the two, the first release fails. Only on the team's request, never as the default.

## What a session can and cannot do

- Can: write the workflow, read runs and deployments through the REST API, merge where its credentials and the go allow.
- Cannot: switch Pages on or change its source, change an environment's deployment branches, set a custom domain, reach sites or backends the sandbox's network blocks. Name the person's step in one line and carry on with what works.

## Versions

- **2027-01-02** (Sven Kräuter, Claude): The preview commands serve the site with Python instead of Ruby, whose web server no longer comes with it, and the thread says "in your clone of the repository" instead of one person's folder (card 297). Source: a setup trial with a static site on macOS.
- **2026-12-22** (Sven Kräuter, Claude): Workflow with two jobs, a second try and the current versions of GitHub's actions; a fresh run after a failed one; a hint while a product still has the old workflow (card 265). Source: Loop and Ship's own failed Pages runs of 15, 21 and 22 December 2026 (card 263).
- **2026-12-19** (Sven Kräuter, Claude): New stack skill (card 67). Source: Loop and Ship's own landing page (`pages.yml`, cards 69, 160, 166, 185) and Jule's Good Vibes to Go (setup chat, 2026-12-11). Default changed in the review to `main` as the live branch, `production` as the next stage (Sven, 2026-12-19).
