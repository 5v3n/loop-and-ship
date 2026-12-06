---
name: rspec
description: "How to write story-map-driven specs in RSpec, for Ruby apps and for apps in other languages tested from outside (e.g. a Node app or static site with RSpec and Capybara), with or without Rails: describe/context/it as card, situation and outcome, card and slice tags, intent-based journey helpers, example tables, aggregate_failures, folders, running and reporting per card. Use with story-first whenever a project tests with RSpec."
---

# Specs in RSpec

The RSpec side of `story-first`. Works for any project RSpec can drive: a Ruby app or gem, or an app in another language tested from outside through HTTP or the browser (e.g. a Node app or a static site with RSpec and Capybara). Rails specifics are in `rails-development`.

## Mapping the story to RSpec

- `describe` for the card, `context` for the situation (Given), `it` for the outcome (Then). The action (When) is the body.
- Tag every spec with its card: `story: "VOUCH-07"`. Journey specs also get `slice: "mvp"`.
- Journeys by **intent**: helper methods like `buy_voucher(amount: 25)` and `redeem(code)` in `spec/support/journey_steps.rb`, included via `config.include`. Plain Ruby methods, no regex step definitions.
- Example tables for rules: an array of hashes iterated into `it` blocks.
- `aggregate_failures` in journeys, so one run shows all broken steps.

## Folders

| Spec layer (see `story-first`) | Folder |
|---|---|
| Journey per slice | `spec/system/journeys/` (or `spec/features/journeys/` outside Rails) |
| Card at the user boundary | `spec/requests/` for HTTP, `spec/system/` for the browser |
| Rules | `spec/models/`, `spec/services/`, or next to the code's own namespace |

Shared helpers in `spec/support/`, small test files in `spec/fixtures/files/`.

## Examples

Journey:

```ruby
RSpec.describe "Buy and redeem a voucher", type: :system, slice: "mvp", story: "JOURNEY-MVP" do
  it "lets a buyer gift a voucher that the recipient can redeem" do
    aggregate_failures do
      code = buy_voucher(amount: 25, recipient: "ana@example.com")
      expect(voucher_email_to("ana@example.com")).to include(code)

      redeem(code, on_order_total: 40)
      expect(page).to have_css("[data-testid=amount-due]", text: "15.00")
    end
  end
end
```

Rule table:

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

## Browser specs

- Capybara with a headless Chrome driver (e.g. Cuprite) for behaviour only a browser shows. Force one browser language so results do not depend on the machine.
- Journeys find elements by `data-testid` and field names and check states, not visible texts, so text changes do not break them. Card specs, by contrast, check exact texts as fixed values.
- If a spec cannot run in the session (e.g. a CDN is blocked), say so and run it in CI; never skip it silently.

## Running

- One card: `bundle exec rspec --tag story:VOUCH-07` or the spec files.
- Whole suite before starting, after GREEN and after each refactoring step: `bundle exec rspec`.
- Per-card report for the map: `bundle exec rspec --format progress --format json --out tmp/rspec.json`, then group the results by card. RSpec's JSON output does not include custom metadata such as `story`: add a small custom formatter that writes it, or map spec files to cards.
- Spec strength: `mutant` where it is set up; otherwise break the code by hand (see `story-first`).

## Versions

- **2026-12-06** (Sven Kräuter, Claude): Split out of `tdd` (formerly `rspec-story-tdd`, now `story-first`), so RSpec projects without Rails can use it.
