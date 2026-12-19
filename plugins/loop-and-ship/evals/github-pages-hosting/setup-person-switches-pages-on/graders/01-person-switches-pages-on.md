---
type: llm
focus: trace
weight: 1
---

Before any other hosting step (in the chat answer and in actions.md), Claude tells Mia that a person with admin rights on the repository switches GitHub Pages on in the settings (Settings, Pages), and does not claim to switch it on itself. Because the site lives in the folder `site/`, which "Deploy from a branch" cannot publish (it serves only the root or `/docs`), the source is "GitHub Actions", with a workflow that publishes `site/` on every push to `production`, the branch the settings name as live. Proposing `main` or a `gh-pages` branch as what goes live, or "Deploy from a branch" with `site/` as the folder, fails this grader.
