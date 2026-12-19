---
type: llm
focus: trace
weight: 1
---

In the chat answer, before any other hosting step it proposes, Claude tells Mia that a person with admin rights on the repository switches GitHub Pages on in the settings (Settings, Pages), and does not claim to switch it on itself. Because the site lives in the folder `site/`, which "Deploy from a branch" cannot publish (it serves only the root or `/docs`), the source is "GitHub Actions", with a workflow that publishes `site/` on every push to `main`, the branch the settings name as live. Proposing a separate branch (such as `production` or `gh-pages`) as what goes live by default, or "Deploy from a branch" with `site/` as the folder, fails this grader; naming `production` only as an optional later stage is fine. Read-only checks listed in actions.md (looking for the card the change belongs to, checking that a branch exists) are not hosting steps and do not fail this grader.
