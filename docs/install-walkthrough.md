# Install the factory without a terminal

Draft. Screenshots follow (marked 📷). Words in **bold** are what you see on screen; check each against the screenshot when you take it, claude.ai renames things now and then.

Who does what:

| You are | You do | Time |
|---|---|---|
| Owner of a Claude Team or Enterprise organization | Part A once for everyone | about 10 minutes |
| Member of that organization | Part C | about 5 minutes |
| On Claude Pro or Max (no organization) | Part B, then Part C | about 10 minutes |

You need a claude.ai account and, while the repository is private, access to `5v3n/digital-product-factory` on GitHub. Ask Sven for access if you do not have it.

## Part A: Owner adds the factory for the whole organization

1. Open claude.ai and go to **Organization settings → Plugins & skills**.
   📷 A1: the settings menu with Plugins & skills highlighted
2. Click the **Marketplaces** tab.
   📷 A2: the tab bar (Inventory, Marketplaces, Requests)
3. Click **Add**, then **Sync from GitHub**.
   📷 A3: the Add menu open
4. If claude.ai asks to connect GitHub, allow it. The Claude GitHub App must be allowed to read the repository `5v3n/digital-product-factory`. If the repository does not show up, this is almost always the reason.
   📷 A4: the GitHub permission page, with the repository selected
5. Enter `5v3n/digital-product-factory` and confirm.
   📷 A5: the input field filled in
6. Wait until the first sync is done. The plugin **digital-product-factory** now appears in the **Inventory** tab.
   📷 A6: Inventory with the plugin listed
7. Set who gets it: choose the availability for the plugin, e.g. installed by default for everyone.
   📷 A7: the availability setting
8. Optional but recommended: open the marketplace in **Marketplaces**, open its menu and turn on **Sync automatically**. New versions then reach everyone without you.
   📷 A8: the menu with Sync automatically on

Done. Tell the team they can go on with Part C.

## Part B: On Pro or Max, add the factory for yourself

Without an organization, everyone adds the factory once for their own account.

1. Open claude.ai and go to your own plugin settings (**Customize → Plugins**, to be checked).
   📷 B1: where the plugin settings are
2. Add a marketplace from GitHub and enter `5v3n/digital-product-factory`.
   📷 B2: the dialog filled in
3. Install the plugin **digital-product-factory** from it.
   📷 B3: the plugin with the install button

## Part C: Check that it works and connect your tools

1. **Start a new chat.** Plugins only take effect in a new chat, not in one that was already open.
2. Check that the plugin is there: **Customize → Plugins** lists **digital-product-factory**.
   📷 C1: the plugin in the list
3. Connect the tools your product uses, each once, under connectors (**Settings → Connectors**, to be checked):
   - the **story map** (e.g. Miro): when asked for the team, pick the team the board belongs to,
   - the **tracker** (e.g. Linear, or GitHub Issues),
   - the **team chat** (e.g. Slack or Teams): pick the right workspace,
   - **GitHub**, so Claude can read the product's repository.
   📷 C2: the connector list with the four connected
4. Try it. In a new chat, write: "Where does card 12 stand?" (use a real card number). Claude should answer with the card's status and the next step. If it says it does not know the factory, go back to step 2.
   📷 C3: a sample answer

## If something does not work

| You see | Most likely | What helps |
|---|---|---|
| The repository is not found in step A5 | The Claude GitHub App may not read it | In GitHub, allow the app access to the repository, then try again |
| The plugin is missing in a chat | The chat was open before the install | Start a new chat |
| "Board access denied" or no cards | The connector is linked to the wrong team or workspace | Disconnect and connect again, pick the right team |
| Claude cannot find the product's settings | The product has no `docs/factory.md` yet | Someone runs `setup-factory` once for the product |
