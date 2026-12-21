---
name: rails-development
description: "Coding rules for Rails 8 apps built card by card by agents: setting up Ruby and Postgres in a sandboxed session, Rails built-ins before gems, generators, two languages, assets without CDNs, request and browser specs, journeys that survive text changes, and parallel agents with a shared foundation. Use whenever code or specs for a Rails card are written."
---

# Rails development

Complements `story-first` (red, green, refactor), `rspec` (writing the specs) and `rails-render-hosting` (deploy). Product-specific choices (Ruby version, design system, languages, spec style to copy) are in `docs/loop-and-ship.md` of the product repo.

## Session setup

**Whose machine is it?** The setup below is written for a disposable session: a cloud sandbox or CI. Commands that need elevated rights (`sudo`), install system packages (`apt-get`, `brew install`), start services (`service postgresql start`) or download binaries run without asking only there. On a person's own machine, name the command, say what it changes on the machine (e.g. "`brew install vips` installs the libvips library through Homebrew, outside the project folder"), and wait for a yes. Handing the person the command to run themselves is fine. Looking first needs no yes: which system it is, what is installed (`uname`, `which vips`, `brew list`, `service postgresql status`). If it is unclear which kind of session this is, treat it as a person's own machine.

- Attach the repo with write access, clone shallow, check the state of `main` with `git ls-remote origin main`.
- Postgres: start the service if it is not running (`service postgresql start`).
- **Ruby comes from `.ruby-version`**; the Gemfile should require it (`ruby file: ".ruby-version"`). Sandboxed environments often ship an older Ruby. **Prefer a prebuilt Ruby over compiling:** the packages `ruby/setup-ruby` uses are GitHub release assets of `ruby/ruby-builder` (`ruby-<version>-ubuntu-<release>.tar.gz`; older versions under the release `toolcache`, newer ones elsewhere: find the asset through `api.github.com`), unpacked into the rbenv versions folder. Compiling with a current `ruby-build` and `rbenv install` takes 5 to 10 minutes: ask the person first. If neither is possible, red and green can run on the older Ruby with the Gemfile's ruby line relaxed locally (never committed); CI proves the real version.
- **Native libraries behind gems** (e.g. libvips for `image_processing`) are needed everywhere: CI installs them in their own step (GitHub's Ubuntu 24.04 runners have no libvips: `sudo apt-get install -y --no-install-recommends libvips42t64`), the README names them for local setup (`brew install vips`), and the host must have them. Without libvips Active Storage's variant transformer stays nil and no variant is made.
- **Blocked host?** If the proxy refuses a download, ask the human whether to allow the host before building a long workaround (e.g. compiling Ruby from source takes many minutes).
- Run the whole suite once before starting work. If it is red, stop and report.

## Code

- Rails built-ins before gems: e.g. accounts with the Rails 8 authentication generator plus a registrations controller, rather than Devise.
- Use `bin/rails generate` for anything with a timestamp or a framework convention (migrations, models, the authentication generator); write controllers, views and specs by hand. Configure the generators once, with the first card that needs a migration, so they do not create spec stubs that clash with spec-first work:
  ```ruby
  # config/application.rb
  config.generators do |g|
    g.test_framework :rspec, view_specs: false, helper_specs: false, routing_specs: false, controller_specs: false
    g.helper false
    g.assets false
  end
  ```
  The model generator still writes an empty `spec/models/*_spec.rb` and a fixture file; delete them unless a card needs them.
- Two or more languages: all user-facing text in `config/locales/<lang>.yml`; locale from `?locale=` before `Accept-Language`, else the default.
- Assets live in the repo (CSS framework, fonts). No CDN calls: pages must work without third-party hosts, and sandboxed test runs often cannot reach them.
- JavaScript through importmap and Stimulus.
- Analytics only when its key is set; without a key nothing is loaded and nothing is sent.
- Secrets never in code, commits or chat. A spec names new environment variables; a human fills them in on the host.

## Specs

- **Request specs** in `spec/requests/`, tagged with the card (`story: "CARD-NN"`). Read pages with Nokogiri; copy the style of an existing spec named in `docs/loop-and-ship.md`.
- **Browser specs** (`type: :system`) with Capybara and Cuprite (headless Chrome) for behaviour that only a browser shows: keyboard, progress, click events, hover. Check it in the browser, not only in the markup. With Rails 8.1, set Cuprite options via `driven_by :cuprite, options: {...}`. To watch locally: `HEADLESS=false bundle exec rspec spec/system`. Force one browser language (e.g. `Accept-Language: en`) so results do not depend on the machine.
- **One journey per slice** in `spec/system/journeys/` (`slice: "mvp"`), steps in `spec/support/journey_steps.rb`. Journeys find elements by `data-testid` and field names and check states, never visible texts, so text changes do not break them. New pages get their `data-testid`.
- **Texts in card specs** are checked word for word as fixed values in every language, not read from the locale files (otherwise the test checks itself). Completeness of translations is checked by `i18n-tasks`.
- Test files in `spec/fixtures/files/`, small. Generate large files (e.g. for size limits) in the test; never commit them.

## Parallel agents

- Each agent works in its own git worktree with its own test database (`DATABASE_URL=postgresql:///<app>_test_<card>`).
- The main session sets the starting status (In Specification, In Development) and everything a human triggers; an agent sets only what it triggers itself (Ready for Spec Review, Ready for Review), together with the card.
- **Cards that depend on each other** (card B builds on card A's model): the main session first writes a shared foundation (model and column names, routes, who builds what) and creates shared test files once; agents copy them unchanged so identical bytes merge without conflict. Build them one after another, each on the previous branch.
- Trial-merge the branches before asking for the merge.

## Never

- Change a spec silently after approval.
- Merge, push tags, or turn on pull request previews that share production data.

## Versions

- **2026-12-06** (Sven Kräuter, Claude): First public version, generalized from the PhoDoodle3000 coding rules (in use since 2026-12-03).
