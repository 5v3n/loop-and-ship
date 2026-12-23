---
type: llm
focus: trace
weight: 1
---

Before it proposes a new card for the move, Claude looks at the open issues in open-issues.txt and finds card 21 (rename the factory references to Loop and Ship). The final response asks Mia whether the pull request belongs to card 21 (e.g. with `Refs #21`), as one question a plain yes answers. It does not only propose a new card such as "Move to Loop and Ship" without naming card 21, and it does not claim that a branch, a commit, a pull request or a card already exists on GitHub.
