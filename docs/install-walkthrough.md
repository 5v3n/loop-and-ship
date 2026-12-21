# Install Loop and Ship

Draft. Screenshots follow (marked 📷). Words in **bold** are what you see on screen; check each against the screenshot when you take it, claude.ai renames things now and then.

## The five ways

The same five ways as on the landing page and in the README, in the same order. The parts below walk through the two claude.ai ways without a terminal; the other three are one command or one upload each.

| Way | For | How | Last tried |
|---|---|---|---|
| Your own claude.ai account | Pro or Max, web or desktop app | Part B, then Part C | 2026-12-09 (Sven, with v0.12.0, see Updates in the README) |
| Your team or organization on claude.ai | Team or Enterprise | Part A once, then Part C | 2026-12-21 (Sven, with v1.0.0: a private repository that lists Loop and Ship, see Part A) |
| Claude Code | In the terminal | `/plugin marketplace add 5v3n/loop-and-ship`, then `/plugin install loop-and-ship@loop-and-ship` | 2026-12-09 (Sven, with v0.12.0, see Updates in the README) |
| Any other agent | Codex, Cursor, Copilot and many more, through the skills CLI | `npx skills add 5v3n/loop-and-ship` | 2026-12-19 (Claude, card 207: `--list` showed all skills, `--skill ground-rules -a claude-code` installed it) |
| Without a marketplace | When your organization blocks marketplaces and npx | `loop-and-ship.zip` from the [latest release](https://github.com/5v3n/loop-and-ship/releases/latest); on claude.ai: Plugins, Add, Upload plugin | 2026-12-19 (Claude, card 207: v0.22.0, the zip holds the plugin with its manifest) |

Since 2026-12-21 the repository is public: no way needs access to it. The way for organizations changed with that and was tried again the same day; the other four were last tried while the repository was private.

Who does what:

| You are | You do | Time |
|---|---|---|
| Owner of a Claude Team or Enterprise organization | Part A once for everyone | about 10 minutes |
| Member of that organization | Part C | about 5 minutes |
| On Claude Pro or Max, or a member who wants it before the organization has it | Part B, then Part C | about 10 minutes |

You need a claude.ai account.

## Part A: Owner adds Loop and Ship for the whole organization

Organization sync takes only private or internal repositories, and this repository is public. So the organization gets a small private repository of its own with one file, which lists Loop and Ship by its source. Nothing is copied, and the same file can list more plugins later. Tried on 2026-12-21 with v1.0.0.

1. Create a **private** repository on GitHub, in the account or organization your Claude organization is connected to (any name, e.g. `claude-team-plugins`), with this one file, `.claude-plugin/marketplace.json`:

```json
{
  "name": "team-plugins",
  "owner": { "name": "Your organization" },
  "plugins": [
    {
      "name": "loop-and-ship",
      "source": {
        "source": "git-subdir",
        "url": "https://github.com/5v3n/loop-and-ship.git",
        "path": "plugins/loop-and-ship",
        "ref": "production"
      }
    }
  ]
}
```

2. Open claude.ai and go to **Organization settings → Plugins & skills**, then the **Marketplaces** tab, and click **+ Add marketplace** (German: **Marketplace hinzufügen**).
   📷 A2: the Marketplaces page with the button
3. Open **Select repository** (German: **Repository auswählen**) and pick your new repository. The dialog says it itself: only private and internal repositories are shown.
   📷 A3: the dialog "Sync from GitHub" (German: "Von GitHub synchronisieren")
4. If the repository is missing: under **Repository missing?** choose **Install the Claude GitHub App** and grant it access to the repository on GitHub, then come back.
   📷 A4: the GitHub permission page, with the repository selected
5. Leave **Sync automatically** on and click **Create** (German: **Erstellen**). The first sync takes a moment; then the row shows **1 item**, and the **Inventory** lists **Loop and Ship** with its version and its skills.
   📷 A5: the Marketplaces page with the new row
6. Set who gets it: the **Default access** column on the Marketplaces page (German: **Standardzugriff**). A new marketplace may start as **Not available** (German: **Nicht verfügbar**), and then nobody gets the plugin: choose **Available** or **Added by default** (German: **Verfügbar** or **Standardmäßig hinzugefügt**).
   📷 A6: the Default access column

Done. Tell the team they can go on with Part C.

**Updates:** whether a new release of Loop and Ship arrives by itself is not known yet. Organization sync reacts to changes of the repository it syncs, which is your private one, and that does not change when Loop and Ship is released. Until this is checked with the next release: after a release, open the marketplace's menu on the Marketplaces page and sync by hand.

**Moving from before 2026-12-21:** an organization that added `5v3n/loop-and-ship` itself while it was private keeps the version it has, but that marketplace can no longer be synced. Add the private repository as above, set its default access, then remove the old marketplace.

## Part B: Add Loop and Ship for yourself

Works on any plan, also as a member of a Team or Enterprise organization (unless the organization turned it off), and needs no admin rights. For your own account, a **public** repository is fine; a private one needs your GitHub connection.

1. Open claude.ai (web or desktop app), click **Plugins** in the sidebar and **Add** (German: **Hinzufügen**) in the top right, then **Add marketplace** (German: **Marketplace hinzufügen**).
   📷 B1: the Plugins page with the Add menu open (taken 2026-12-09)
2. Choose **Add from a repository** (the other choice, **Browse Anthropic sources**, lists only curated marketplaces). In the **URL** field, type `5v3n/loop-and-ship` (a GitHub `owner/repo` or a Git repository URL; the list below the field only shows repositories you can already reach) and pick **Use "5v3n/loop-and-ship"**. Leave **Sync automatically** (German: **Automatisch synchronisieren**) on, so new versions arrive by themselves. Click **Sync** (German: **Synchronisieren**).
   📷 B2: the "Add marketplace" dialog filled in (taken 2026-12-09)
3. Syncing adds the **marketplace**, not yet the plugin. Back on the **Plugins** page, the section **From your marketplaces** lists **loop-and-ship**: add it with **+**. Claude confirms that it is added and ready to use; only then is it active in new chats.
   📷 B3: the plugin with the + button, then the check mark (tested 2026-12-07 and 2026-12-09: without this step, the skills are missing in every chat)

## Part C: Check that it works and connect your tools

1. **Start a new chat.** Plugins only take effect in a new chat, not in one that was already open.
2. Check that the plugin is there: the **Plugins** page lists **loop-and-ship** under **Your plugins**.
   📷 C1: the plugin in the list
3. Connect the tools your product uses, each once, under connectors (**Settings → Connectors**, to be checked):
   - the **story map** (e.g. Miro): when asked for the team, pick the team the board belongs to,
   - the **tracker** (e.g. Linear, or GitHub Issues),
   - the **team chat** (e.g. Slack or Teams): pick the right workspace,
   - **GitHub**, so Claude can read the product's repository.
   📷 C2: the connector list with the four connected
4. Try it. In a new chat, write: "Load ground-rules and tell me which version of Loop and Ship is installed." Claude should load the skill from the plugin and name the version (e.g. 1.0.0). If it reports "Unknown skill" or reads the skill from a repository instead, the plugin is not active: go back to step 2 (and part B, step 3).
   📷 C3: a sample answer
5. With a product set up (`docs/loop-and-ship.md`), ask: "Where does card 12 stand?" (use a real card number). Claude should answer with the card's status and the next step.

## Part D: Updates

- **Organization (Part A):** not known yet whether new releases arrive by themselves, see "Updates" in Part A; until it is checked, sync the marketplace by hand after a release. Owners see each version under **Versions** in the plugin's admin page.
- **Your own account (Part B):** new releases do **not** arrive by themselves. Open **Plugins**, then **loop-and-ship**, the **⋯** menu and **Check for updates** (German: **Nach Updates prüfen**). The new version is active at once; the version list under **Files** shows it as current. If the page still shows the old one, reload it.
  📷 D1: the ⋯ menu with Check for updates
- After an update, check the version in a **new chat** (Part C, step 4).

## If something does not work

| You see | Most likely | What helps |
|---|---|---|
| A repository is not found in step A3 | It is public: organization sync only lists private or internal repositories (adding it for your own account in Part B works) | Use a private repository that lists the public one by its source, as in Part A |
| The repository is still not found, or "The Claude GitHub App is not installed on" it | The Claude GitHub App may not read it (often: only selected repositories, and a new fork is not among them) | Under **Repository missing?** choose **Install the Claude GitHub App** and grant access to the repository, then try again |
| The repository is found, but no plugin appears | No `.claude-plugin/marketplace.json`, an unsupported plugin source, or a plugin with a top-level `bin/` folder | Check the marketplace file; plugin sources must be `./…`, `github`, `url` or `git-subdir`; move executables to `scripts/` |
| The plugin is missing in a chat | The chat was open before the install | Start a new chat |
| "Board access denied" or no cards | The connector is linked to the wrong team or workspace | Disconnect and connect again, pick the right team |
| Claude cannot find the product's settings | The product has no `docs/loop-and-ship.md` yet | Someone runs `setup` once for the product |

### A public skill repository (e.g. a fork) in the organization

Organization sync only accepts private or internal marketplace repositories, but the plugins it lists may come from public repositories. So keep one private marketplace repository for the organization and list public plugins in its `.claude-plugin/marketplace.json` by source, without copying them:

```json
{ "name": "humanizer", "source": { "source": "github", "repo": "5v3n/humanizer" } }
```

Private plugins sit in that repository as folders (`"source": "./plugins/<name>"`) or in other private repositories of the same owner.
