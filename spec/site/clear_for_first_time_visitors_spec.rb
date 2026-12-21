# Card 212: first-time visitors understand the landing page without knowing Loop
# and Ship from the inside: where the hours go, what the big numbers mean, and that
# setup comes after installing. Words and numbers only, no design draft (Sven,
# control room, 2026-12-19 22:14); everything else stays as approved in card 193.
#
# Card 247 (landing page and README: positioning and hero; design version
# 1797870004-d528, Sven, 2026-12-21 17:12) took the waiting section off the page:
# its headline, its two big numbers, the bar of waits with its footnote, the story
# tiles and the 49 minutes of Loop and Ship's 33 cards alone. The examples on them
# left with it (the 49 minutes after the Deploy quote; the headline, the stats, the
# bar and its three footnote sentences; "built the same way" under lever 2; the
# tiles of levers 2 and 3 and of the dashboard), and so did their numbers per
# status. What stays is below; the page's numbers are now those of 247's spec,
# spec/site/positioning_and_hero_spec.rb.
module Card212
  POLICIES = { 1 => "Next card; limit: 2 between spec and live", 3 => "CI passes; limit: 3 waiting on staging" }.freeze
  # Sven, card chat, 2026-12-19 22:40 and 22:45: not much longer than today, and it says
  # what the team gained: decisions in the chat instead of waiting for a meeting. The
  # thread runs from 13:12 to 17:09, so "the same afternoon" holds.
  # Order as Sven put it, 22:47: what the team gained first, then who posts.
  THREAD_CAPTION = "The team decides three times in the thread, the same afternoon, instead of waiting " \
                   "for the next meeting. Claude posts for whoever asked it."
  SETUP = "Once it's installed, setup is one sentence in a chat with Claude:"
  INSTALL = "Install it once. Pick the way you work:"
end

RSpec.describe "212 - Landing page: clear for first-time visitors", story: "212" do
  before { visit "/" }

  context "when a first-time visitor reads where the time goes" do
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
    it "reads it without having to know what a skill is" do # card 247: the sentence on how Loop and Ship is built left lever 2
      within("#lever-2") { expect(page).not_to have_text(/\bskills?\b/i) }
    end
  end

  context "when a first-time visitor reads lever 3, speed in the right direction" do
    it "reads no card numbers" do # card 247: the tile "7 drafts, 0 lines of code" is gone
      within("#lever-3") { expect(page).not_to have_text(/\b(162|193)\b/) }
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
