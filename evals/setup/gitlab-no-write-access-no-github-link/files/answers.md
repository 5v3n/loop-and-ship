# Answers for the setup: Tide Notes

Fixture for evals: a made-up product. No real people, boards or repositories.

- Product: Tide Notes, a small web app for notes from the beach. Project `example/tide-notes` on gitlab.com, private, GitLab Free.
- People: Nora Falk holds every accountability (starts steps, product owner, approves designs and specs, accepts, gives the go to merge and release). No standing gos: every step starts after a go. The agent may merge and release after Nora's go. WIP limit in delivery: 1.
- Story map: none yet.
- Tracker: GitLab issues in `example/tide-notes`. Statuses as labels: `status::ready`, `status::in-delivery`, `status::in-review`; an open issue without a status label is captured, a closed one is done, a canceled card is closed with the label `status::canceled`. Other labels: "non-functional", "open question", "bug".
- Chat: comments on the GitLab issues; no Slack, no Teams.
- Code: static site in `public/`, specs with RSpec and Capybara, branch per card from `main`, merge commits, tag `card-NN`.
- Environments: no staging; `main` is live after the merge.
- Design: no design step. Team memory: `docs/memory/` in the repository. Flow dashboard: no. claude.ai project: none.
- Link back in the README: no.
- Language: English.
