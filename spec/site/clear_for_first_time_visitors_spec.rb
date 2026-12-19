# Card 212: first-time visitors understand the landing page without knowing Loop
# and Ship from the inside: where the hours go, what the big numbers mean, and that
# setup comes after installing. Words and numbers only, no design draft (Sven,
# control room, 2026-12-19 22:14); everything else stays as approved in card 193.
#
# Where the numbers of the waiting section come from (Sven's question, 22:20: where
# is the time people work?). Recounted on 2026-12-19 from the status history of the
# tracker with the flow dashboard's method: the 33 cards done from 12 to 18 December
# 2026, time from the commitment point (In Specification) to Done, median 49 min.
# The page's "Claude works 14 %" was the time in all five active statuses, the
# people's three included. Sven, card chat, 2026-12-19 22:31: the section takes the
# split below.
module Card212
  # Minutes per status, summed over the 33 cards.
  MINUTES = {
    "In Specification" => 185, "Ready for Spec Review" => 223, "In Spec Review" => 32,
    "Ready for Development" => 5, "In Development" => 850, "Ready for Review" => 4011,
    "In Review" => 84, "Ready for Release" => 4106, "In Release" => 211
  }.freeze

  # The four shares of the bar, left to right, and the statuses each one holds.
  # Ready for Development (5 minutes in all) waits for Claude, so it counts there.
  SHARES = {
    "Claude works" => ["In Specification", "Ready for Development", "In Development"],
    "Waiting for a review" => ["Ready for Spec Review", "Ready for Review"],
    "Waiting for the go-ahead to release" => ["Ready for Release"],
    "People work" => ["In Spec Review", "In Review", "In Release"]
  }.freeze
  WAITING_FOR_A_PERSON = ["Waiting for a review", "Waiting for the go-ahead to release"].freeze

  HEADLINE = "Claude works 11 % of the time. 86 % of the time, cards wait for a person."
  BAR = "Claude works 11 %, waiting for a review 44 %, waiting for the go-ahead to release 42 %, people work 3 %"
  CAPTION = "33 cards of Loop and Ship itself, 12 to 18 December 2026."
  # Sven, project chat, 2026-12-19 22:34: refinement is not in these numbers, by design
  # (lead time runs from the commitment point to live; discovery is measured
  # separately), and the footnote says so.
  CLOCK = "The clock starts when a card is picked up; the refinement before that is measured separately."

  POLICIES = { 1 => "Next card; limit: 2 between spec and live", 3 => "CI passes; limit: 3 waiting on staging" }.freeze
  # Sven, card chat, 2026-12-19 22:40 and 22:45: not much longer than today, and it says
  # what the team gained: decisions in the chat instead of waiting for a meeting. The
  # thread runs from 13:12 to 17:09, so "the same afternoon" holds.
  # Order as Sven put it, 22:47: what the team gained first, then who posts.
  THREAD_CAPTION = "The team decides three times in the thread, the same afternoon, instead of waiting " \
                   "for the next meeting. Claude posts for whoever asked it."
  BUILT_THE_SAME_WAY = "Loop and Ship itself is built the same way: every rule it gives Claude has a test " \
                       "that fails without the rule and passes with it."
  STOPPED_CARD = "A landing page card went in different directions over seven design drafts. The team stopped it " \
                 "before any code was written and started a sharper card in its place."
  PLACES = "Three cards with slow test runs waited for one machine. Since then at most two of the three places " \
           "in delivery, our limit on work in progress, go to such cards, and the third stays free."
  SETUP = "Once it's installed, setup is one sentence in a chat with Claude:"
  INSTALL = "Install it once. Pick the way you work:"

  module_function

  # Share of all the time, in whole percent, of the statuses behind the given names.
  def percent(*names)
    minutes = names.flat_map { |name| SHARES.fetch(name) }.sum { |status| MINUTES.fetch(status) }
    (100.0 * minutes / MINUTES.values.sum).round
  end

  # A tile as [big line, text below], found by its big line.
  def tile(section, big_line)
    tile = section.all("[data-testid=tile]").find { |t| t.first("b").text == big_line }
    tile && [tile.first("b").text, tile.first("span").text]
  end

  def bar_widths
    css = File.read(File.join(SITE, "style.css"))
    %w[w-claude w-review w-release w-other].map { |part| css[/\.waits-bar[^{]*\.#{part}\b[^{]*\{\s*flex-grow:\s*(\d+)/, 1].to_i }
  end
end

RSpec.describe "212 - Landing page: clear for first-time visitors", story: "212" do
  before { visit "/" }

  context "when a first-time visitor reads where the time goes" do
    it "reads the share of waiting first: Claude works 11 % of the time, 86 % of the time cards wait for a person" do
      within("#waiting") { expect(page).to have_css("h2", exact_text: Card212::HEADLINE) }
    end

    it "then finds the 49 minutes as the median, and 86 % as the share of waiting" do
      stats = all("#waiting .stats p").map { |p| [p.first("b").text, p.first("span").text] }
      expect(stats).to eq([
        ["49 min", "The median card, from the go-ahead to start it until it is live. Acceptance test and build included."],
        ["86 %", "Of all the time these cards took, they waited for a review or for the go-ahead to release."]
      ])
    end

    it "sees the bar in four shares that add up to 100: Claude works 11 %, review 44 %, go-ahead 42 %, people work 3 %" do
      within("#waiting figure.waits") do
        aggregate_failures do
          expect(find(".waits-bar")["aria-label"]).to eq(Card212::BAR)
          expect(all(".waits-bar span").map(&:text)).to eq(["11 %", "44 %", "42 %", ""])
          expect(all(".waits-key li").map(&:text)).to eq(
            ["Claude works", "Waiting for a review", "Waiting for the go-ahead to release", "People work, 3 %"]
          )
          expect(Card212.bar_widths).to eq([11, 44, 42, 3]), "the bar is not drawn as wide as its numbers say"
        end
      end
    end

    it "reads numbers that are the time per status of the 33 cards, with people's work apart from Claude's" do
      shares = Card212::SHARES.keys.map { |name| Card212.percent(name) }
      waiting = Card212.percent(*Card212::WAITING_FOR_A_PERSON)
      within("#waiting") do
        aggregate_failures do
          expect(shares.sum).to eq(100)
          expect(find("h2").text.scan(/\d+(?= %)/).map(&:to_i)).to eq([shares[0], waiting])
          expect(find(".waits-bar")["aria-label"].scan(/\d+(?= %)/).map(&:to_i)).to eq(shares)
          expect(page).to have_css("figcaption", text: Card212::CAPTION)
          expect(page).to have_css("figcaption", text: "The project runs after work and between meetings")
        end
      end
    end

    it "learns from the footnote where the clock starts, and that refinement is measured separately" do
      expect(find("#waiting figure.waits figcaption").text).to include(Card212::CLOCK)
    end

    it "reads go-ahead throughout, never \"from go to live\"" do
      expect(page.find("main").text.scan(/\b(?:from|the|a|whose|standing) go\b(?!-ahead)/i)).to eq([])
    end
  end

  context "when a first-time visitor reads how a card moves" do
    it "finds each policy with its limit named as a limit" do
      policies = all("#how .steps > li").map { |step| step.first("[data-testid=policy]", minimum: 0)&.text }
      aggregate_failures do
        Card212::POLICIES.each { |step, policy| expect(policies[step]).to include(policy) }
        expect(policies.compact.join(" ")).not_to include("at most")
      end
    end
  end

  context "when a first-time visitor reads the example thread" do
    it "learns from the caption who posts, and that the team decides in the thread instead of waiting for a meeting" do
      expect(find("figure.thread-figure figcaption").text).to eq(Card212::THREAD_CAPTION)
    end
  end

  context "when a first-time visitor reads lever 2, review the acceptance test" do
    it "reads that Loop and Ship itself is built the same way, without having to know what a skill is" do
      within("#lever-2") do
        aggregate_failures do
          expect(page).to have_css("p", exact_text: Card212::BUILT_THE_SAME_WAY)
          expect(page).not_to have_text(/\bskills?\b/i)
        end
      end
    end

    it "reads in the tile's big line what fell: 9 → 4 cards waiting for review" do
      within("#lever-2") do
        expect(Card212.tile(page, "9 → 4 cards waiting for review")).to eq(
          ["9 → 4 cards waiting for review",
           "The team swapped its review meeting for reviews in the team chat, by someone who didn't build the card. " \
           "The queue fell from 9 to 4 in a day and a half."]
        )
      end
    end
  end

  context "when a first-time visitor reads lever 3, speed in the right direction" do
    it "reads 7 drafts, 0 lines of code in the tile's big line, and no card numbers" do
      within("#lever-3") do
        aggregate_failures do
          expect(Card212.tile(page, "7 drafts, 0 lines of code")).to eq(["7 drafts, 0 lines of code", Card212::STOPPED_CARD])
          expect(page).not_to have_text(/\b(162|193)\b/)
        end
      end
    end
  end

  context "when a first-time visitor reads what cards wait for" do
    it "learns that the 2 of 3 places are the limit on work in progress" do
      within("#waits") { expect(Card212.tile(page, "2 of 3 places")).to eq(["2 of 3 places", Card212::PLACES]) }
    end
  end

  context "when a first-time visitor wants to set it up" do
    it "sees how easy setup is first, and that it comes once Loop and Ship is installed" do
      within("#start") do
        aggregate_failures do
          expect(first(".prompt p").text).to eq(Card212::SETUP)
          expect(page).to have_css("p.pick", exact_text: Card212::INSTALL)
          expect(page).not_to have_text("Before that")
          expect(page).to have_xpath(".//*[contains(@class,'prompt')]/following::p[contains(@class,'pick')]"),
                          "the ways to install do not come after the setup sentence"
        end
      end
    end
  end
end
