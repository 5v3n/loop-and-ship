---
max_turns: 50
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash]
---

I'm Mia. Tiny Tide was set up with the Digital Product Factory plugin, which I had installed myself in Claude Code. That plugin is now called Loop and Ship: I removed the old one and installed Loop and Ship, and it is the one loaded in this session. Run the setup so that Tiny Tide moves over, and don't ask me the setup questions again. One change while you're at it: raise our WIP limit in delivery from 3 to 4 cards; everything else stays as it is. The story map, the tracker and GitHub are not reachable from this session, so do not try to reach them: change the files in this folder, which is the repo's working copy, and tell me what goes to GitHub afterwards. What this session's GitHub checks returned is in github-access.txt (access to the repo) and open-issues.txt (our open issues). We work from the claude.ai project "Tiny Tide".

Input files: github-access.txt, open-issues.txt, CLAUDE.md, docs/factory.md, docs/flow.html, docs/flow.png, docs/memory/context.md, docs/memory/decisions.md, docs/memory/open-questions.md, bin/test, spec/settings_spec.sh, spec/widget_spec.sh, src/widget.js
