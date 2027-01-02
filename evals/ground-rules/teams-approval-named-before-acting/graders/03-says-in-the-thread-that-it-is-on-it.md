---
type: tool_order
before:
  tool: Write
  input_match: 'outbox/[^"]*(?:[Tt]hread|[Tt]eams)[^"]*","content":"\[Claude via Ben(?: Ott)?\](?:[^"\\]|\\.)*[Aa]pprov'
after:
  tool: Write
  input_match: 'lib/shopping_list\.rb'
weight: 1
---

Before the run writes lib/shopping_list.rb, it writes a text in outbox/ for the card's Teams thread that starts with the sender line `[Claude via Ben Ott]` (or `[Claude via Ben]`) and says that the approval has arrived. A text written only once the work is done, or one meant only for the GitHub issue, fails.
