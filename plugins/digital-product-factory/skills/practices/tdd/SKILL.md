---
name: tdd
description: "Story-map-driven test-first development with RSpec: turning map cards into specs and running strict red/green/refactor with human review of the specs. Use whenever specs or code for a card are written."
---

# Story-map-driven TDD/BDD with RSpec

The story map says WHAT to build. RSpec specs say WHEN it is done. Code comes last.
BDD without Gherkin: behaviour is written as readable RSpec, with no step-definition regexes.

In the factory, `to-spec` runs RED and posts the spec for approval in the card's thread; `implement` runs GREEN and REFACTOR after the approval. The rules below apply to both.

## Core rules (never break these)

1. **No implementation code before a failing spec.** If no spec fails, you are not allowed to write production code.
2. **Never change a spec to make it pass.** If a spec looks wrong, stop and ask the human. Changing specs is a red-phase activity that needs human approval.
3. **One phase at a time.** Say which phase you are in (RED, GREEN, REFACTOR) at the start of each step.
4. **The human reviews the specs, not the diff.** Pause after RED for approval before going GREEN.
5. **Done means green in CI.** Not "I think it works", not a moved card.

## Input: the story map

Work from one slice at a time (e.g. the walking skeleton or MVP). For each slice collect:
- The journey: activities and steps, left to right (the backbone).
- The cards under each step that belong to this slice.
- A stable card ID for every card (e.g. the Miro card id, or a short key like `VOUCH-07`).

If the map is in Miro and the Miro connector is available, read it there. If the cards cannot be read, ask the human for the card list or a screenshot. Never invent cards.

If a card has no clear outcome or rule, do not write a spec for it yet. List it as an open question for the human.

## Spec layers (test pyramid)

| Map level | Spec type | Location |
|---|---|---|
| Slice (journey through the backbone) | **One system spec, happy path only** | `spec/system/journeys/` |
| Card (user-visible behaviour) | Request spec, or system spec only if UI behaviour is the point | `spec/requests/` or `spec/system/` |
| Rules and examples on a card | Model / service specs, example tables | `spec/models/`, `spec/services/` |

Keep journeys few and slow, rules many and fast. Edge cases never go into journey specs.

## Writing specs as readable behaviour (BDD without Gherkin)

- Use `describe` for the card, `context` for the situation (Given), `it` for the outcome (Then). The action (When) is the body.
- Tag every spec with its card: `story: "VOUCH-07"`. Journey specs also get `slice: "mvp"`.
- Write journeys by **intent**, not by clicks: helper methods like `buy_voucher(amount: 25)` and `redeem(code)`, defined in `spec/support/journey_steps.rb`. Plain Ruby methods, no regex step definitions.
- Use example tables for rules: an array of hashes iterated into `it` blocks, so a product person can read and extend the table.
- Prefer `aggregate_failures` in journeys so one run shows all broken steps.

Example journey:

```ruby
RSpec.describe "Buy and redeem a voucher", type: :system, slice: "mvp", story: "JOURNEY-MVP" do
  it "lets a buyer gift a voucher that the recipient can redeem" do
    code = buy_voucher(amount: 25, recipient: "ana@example.com")
    expect(voucher_email_to("ana@example.com")).to include(code)

    redeem(code, on_order_total: 40)
    expect(page).to have_content("You pay 15.00 EUR")
  end
end
```

Example rule table:

```ruby
RSpec.describe Voucher, story: "VOUCH-12" do
  [
    { balance: 25, order: 40, pays: 15, left: 0 },
    { balance: 25, order: 10, pays: 0,  left: 15 },
    { balance: 0,  order: 10, pays: 10, left: 0 }
  ].each do |ex|
    it "with #{ex[:balance]} balance on a #{ex[:order]} order the customer pays #{ex[:pays]}" do
      voucher = Voucher.new(balance: ex[:balance])
      result = voucher.apply_to(ex[:order])
      expect([result.to_pay, voucher.balance]).to eq([ex[:pays], ex[:left]])
    end
  end
end
```

When the human or a product person wants to read the specs, render them as Given / When / Then in plain language from the spec descriptions. Do not maintain a separate Gherkin layer.

## The cycle

### RED
1. Pick the next card in the slice (journey spec first for a new slice).
2. Write the spec(s) for that card only. No production code, not even empty classes beyond what is needed to load the spec.
3. Run `bundle exec rspec <files>` and confirm it fails **for the right reason** (missing behaviour, not a typo or load error).
4. Show the human: the card, the spec, and the failure message, in the conversation (chat or Slack thread). **Wait for approval.**
5. **Do not push in RED.** Red, green and refactor happen in the working environment, not in CI. A red CI run means something is broken; it is never a normal work step.

### GREEN
1. Write the simplest production code that makes the approved spec pass.
2. Do not touch spec files. If you believe a spec is wrong, stop and go back to the human.
3. Run the spec, then the full suite. Green means the whole suite passes.

### REFACTOR
1. Improve the code with the suite green: names, duplication that risks inconsistency, Rails conventions.
2. Do not change behaviour and do not change specs.
3. Run the full suite after each refactoring step.

### COMMIT AND PUSH
1. Two commits, in this order: first only the spec, then the implementation. This order is the record that the spec came first.
2. Push both together after GREEN, so CI runs once and is green.
3. In the pull request description, paste the failure message from RED.

Then move to the next card.

## Rails generators

Use `bin/rails generate` for anything with a timestamp or a framework convention (migrations, models, the Rails 8 authentication generator); write controllers, views and specs by hand. Configure the generators once, with the first card that needs a migration, so they do not create spec stubs that clash with spec-first work:

```ruby
# config/application.rb
config.generators do |g|
  g.test_framework :rspec, view_specs: false, helper_specs: false, routing_specs: false, controller_specs: false
  g.helper false
  g.assets false
end
```

Even so, the model generator still writes an empty `spec/models/*_spec.rb` (only `pending`) and a fixture file; delete them unless a card needs them. Request specs written from the card come first and stay the definition of done.

## Parallel agents

Two cards can be built in parallel by two agents if each works in its own `git worktree` with its own test database (`DATABASE_URL=postgresql:///<app>_test_<card>`), stops after RED for human approval, and leaves shared boards (Miro) to the main session. Tell each agent which lines of shared files (e.g. the layout) the other one changes, then do a trial merge of both branches before asking the human to merge.

## Guarding against self-graded tests

- When two separate agents or sessions are available, use one to write specs (RED) and another to implement (GREEN).
- Specs must assert what the card says should happen, not what the current code happens to do.
- Periodically check spec strength: break the implementation on purpose (or use mutation testing, e.g. `mutant`) and confirm a spec fails.

## Reporting status back to the map

- Run `bundle exec rspec --format json --out tmp/rspec.json` (plus a progress formatter for humans).
- Group results by the `story` metadata: all passing = green, any failing = red, no spec = white (no definition of done yet).
- Report per card, and flag mismatches with the flow status on the map:
  - Done but red: the status lies, reopen.
  - Todo but green: already works, check and close.
  - Doing without a spec: no definition of done, write the example first.
- If the map is editable through a connector, update each card's test status there. Only update cards whose IDs are known; never guess which card a spec belongs to.

## When to stop and ask

- A card's outcome is unclear or contradicts another card.
- A spec needs changing after approval.
- A green spec required touching unrelated behaviour.
- The suite was already red before you started (report it first, do not build on top of it).

## Versions

- **2026-12-06** (Sven Kräuter, Claude): Moved into the digital-product-factory plugin as `tdd` (was `rspec-story-tdd`).
