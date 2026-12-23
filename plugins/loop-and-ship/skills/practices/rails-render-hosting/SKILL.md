---
name: rails-render-hosting
description: "Host a Rails 8 app on Render: service settings, staging and production as two services, Postgres via the Supabase session pooler, environment variables, release by fast-forwarding a production branch, reading build errors, and what the Render MCP can and cannot do. Use whenever a Rails app on Render is set up, deployed, released or debugged."
---

# Rails on Render

How to run a Rails 8 app on Render with a staging and a production environment, released by an agent with one human giving the go. Project-specific values (service IDs, URLs, who approves) live in `docs/loop-and-ship.md` of the product repo (see `/loop-and-ship:setup`), not here.

## Two environments, two branches

| | Staging | Production |
|---|---|---|
| Render service | one web service | a second web service, same settings |
| Branch | `main` | `production` |
| Database | its own Postgres project | the live project |
| Analytics | off (no key set) | on |
| `APP_ENV` | `staging` (e.g. shows a "Staging" banner) | not set |

- Both services: Auto-Deploy **after checks pass** (`checksPass`), so CI must be green before Render builds. CI runs on every push to every branch, including the fast-forward of `production`.
- `RAILS_ENV` is `production` on both. Do not add a Rails `staging` environment: staging should behave like production with different data. Differences come only from environment variables. Read `APP_ENV` once at boot (`config.x.app_env = ENV["APP_ENV"]`), not per request.
- Staging may live in a different region than production. Measure speed on production, not on staging.

## Service settings (same on both)

- Build Command: `bash bin/render-build.sh` (template in `scripts/render-build.sh`, copied to `bin/`; with `bash` in front it runs without the executable bit: `bundle install`, `assets:precompile`, `assets:clean`, `db:migrate`). Render's Rails preset has no `db:migrate`.
- Start Command: `bundle exec puma -C config/puma.rb`
- Health Check Path: `/up`
- Instance type: pick **Free** deliberately if that is the plan; the form suggests a paid tier.
- Migrations run in the build because the pre-deploy command needs a paid tier. Side effect: every build proves the database is reachable.

## Environment variables

- `SECRET_KEY_BASE`: use Render's "Generate" button, a separate value per service. Never reuse a value from another system. No `master.key` in the repo.
- `RAILS_ENV` = `production`
- `DATABASE_URL` with Supabase: Connect → **Session pooler**, type URI (`postgresql://postgres.<project-ref>:<password>@aws-….pooler.supabase.com:5432/postgres`). Not "Direct connection": it is IPv6 only and Render fails with "Network is unreachable". Put the password in without brackets; URL-encode special characters (`@` → `%40`) or use letters and digits only. Supabase API keys (publishable, secret) are for the REST API, not for Rails.
- Supabase Storage via Active Storage (S3 protocol): access key ID, secret, endpoint, region and bucket from Storage → Settings → S3 of each project. Missing values break the start, not the build.
- Analytics key (e.g. PostHog `phc_…` with the EU host if your users are in the EU): production only. Without a key the app should send nothing.
- `APP_ENV`: staging only.
- Supabase projects used only by Rails: turn the Data API off and keep RLS on. Rails connects through the pooler and is not affected; otherwise tables would be reachable through the REST API with the public key.

**Who handles secrets:** a human enters values in the Render dashboard. Secrets never go through chat, Slack, commits or code. Keep a backup per environment in a password manager in `.env` format (Render can "Add from .env"); update it when a key rotates.

**Adding a new variable:** the agent creates the key without a value via the Render MCP (`update_environment_variables`, merge, do not replace, `deploy: false`); the human fills in the value. Saving in the dashboard starts a deploy.

**Order matters:** if new code needs a variable at boot, the variable must be filled on staging before the merge and on production before the fast-forward. Otherwise the start fails and Render keeps the previous version running.

## Memory and CPU on small instances

- Free and Starter have 512 MB; Free has 0.1 CPU and sleeps after 15 idle minutes (cold start about a minute), Starter 0.5 CPU and stays awake. Speed for CPU-bound work (image variants) comes from CPU, not RAM.
- Puma reads `WEB_CONCURRENCY`. Two workers with three threads each already use about 340 MB idle in a Rails 8 app; image variants computed in parallel on first view then exceed 512 MB and Render kills the process (`oomKilled` in `list_events`, not visible in error tracking). Use `WEB_CONCURRENCY=0` (single mode, Puma recommends it for one worker) or `1`, and limit libvips (`Vips.concurrency_set(1)`, `Vips.cache_set_max(0)` in an initializer).
- After the first test on staging, check `list_events` and `get_metrics` (memory), not only the page.

## Reading errors in the build or start log

| Log line | Cause |
|---|---|
| `Missing secret_key_base for 'production'` | `SECRET_KEY_BASE` missing |
| `connection to server on socket "/var/run/postgresql/..."` | `DATABASE_URL` has no host (a fragment, not a URL) |
| `Database URL cannot be empty` | variable empty |
| `bad URI` | placeholder like `[YOUR-PASSWORD]` left in, quotes, or unencoded special characters |
| `Network is unreachable` with an IPv6 address | Direct connection instead of Session pooler |
| `Aws::S3::Bucket#extract_name: missing required option :name` at start | bucket variable empty |

## Merge, acceptance on staging, release

1. **Merge to `main`** only after the human's explicit go, with CI green, no conflicts and any new variables filled. With the GitHub CLI: `gh api -X PUT repos/<owner>/<repo>/pulls/<n>/merge -f merge_method=<merge|squash|rebase> -f sha=<head-sha>`. Name who gave the go in the merge message. No go, no merge.
2. **Staging deploys** after CI on `main` is green (usually two to three minutes). Check with `list_deploys` that the staging service is `live` on the merge commit, then post the staging URL. Production is untouched.
3. **Acceptance on staging** by the human. If rejected: fix or revert on `main`; production is not affected.
4. **Release after the human's go** by fast-forwarding `production`, never by a commit of its own:
   ```bash
   git fetch origin +refs/heads/production:refs/remotes/origin/production
   git merge-base --is-ancestor origin/production <commit>   # must succeed
   git push origin <commit>:refs/heads/production
   ```
   Never force-push. Several merged changes may sit on staging and go live together; when in doubt, release them one by one.
5. **Check production:** `list_deploys` on the production service shows the commit as `live`; the log shows migrations and the first requests.
6. **Tag** the released commit if the project tags releases. Some sandboxed agent environments block tag pushes through their proxy (HTTP 403, while Git misleadingly prints "Everything up-to-date"). Then give the human the exact command and verify with `git ls-remote --tags origin`.

## Pull request previews

A service preview copies all variables of the service it belongs to, including the database and analytics key. So:

- **On the production service: keep them off** (or "Manual" without the trigger in the PR title). A preview would write into real data.
- **On the staging service: an option.** Each pull request gets its own URL to accept, with staging's variables (staging database, no analytics), and `main` stays free of unaccepted cards. All previews share the staging database: fine for one card at a time, but two cards with conflicting migrations would get in each other's way.
- **Preview environments** (a full environment with its own database per pull request, defined in a Blueprint) separate cleanly but need a paid workspace.

Without previews, accept changes on staging (see the guardrails in `release`).

## Render MCP

- **Can:** `list_services`, `get_service` (e.g. check the branch), `list_deploys`, `list_logs` (filter `type: build`, `text` with wildcards like `*rror*`; request timings are in the app log lines `Completed ... in <ms>`), `list_events` (restarts and their reason, e.g. `oomKilled`), `get_metrics` (memory, CPU), `trigger_deploy`, `update_environment_variables`.
- **Cannot:** change branch, build command, start command or health check path; read the values of environment variables. Send the human to the dashboard or ask for a screenshot (values stay hidden), then verify with `get_service`; a settings change in the dashboard is sometimes not saved.
- `trigger_deploy` and `submit_feedback` only after the human says okay.
- A sandboxed agent shell often cannot reach `*.onrender.com`. Check through `list_deploys` and `list_logs` (request and app logs) instead.

## Versions

- **2026-12-23** (Sven Kräuter, Claude): Build Command with `bash` in front (card 250): the plugin carries no executable file any more.
- **2026-12-06** (Sven Kräuter, Claude): First public version, generalized from the PhoDoodle3000 hosting skill (in use since 2026-12-03, staging and production since 2026-12-05).
