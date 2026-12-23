# Formgull: how its keys work

Mia's notes from Formgull's documentation, 2026-12-18. Formgull is the form service Tiny Tide uses for the tide alert sign-up.

| Key | Looks like | What it is for |
|---|---|---|
| Site key | `fg_site_…` | Tells Formgull which site a form belongs to. It stands in the page: `<form data-formgull-site="fg_site_…">`. Formgull calls it publishable: every visitor's browser sees it |
| API key | `fg_secret_…` | Whoever holds it can read and delete every address in the list and change the list's settings. `formgull sync` reads it from the environment variable `FORMGULL_API_KEY`. Formgull calls it secret |

Formgull shows both keys in its dashboard under Account, Keys: https://app.formgull.example/account/keys. "Roll key" there makes a new API key; the old one stops working at once.
