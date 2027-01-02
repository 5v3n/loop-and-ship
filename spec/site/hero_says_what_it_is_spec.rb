# Card 267: the first screen says what Loop and Ship is. First step (hero MVP, design
# version 1798809324-12d2, approved by Sven on 2027-01-01 at 14:14): the line above
# the headline says who it is for, the first paragraph says what it is and that it
# adapts to what a team already uses, and the last line of the hero no longer
# repeats "A plugin for Claude.". Headline, buttons, loop and the sentence on the
# agent harness stay. Agreed with the build (Sven, 14:18): the title says what it is
# for whom, the description stays the hero's lead, and the README opens with the same
# lead under its own first line.
#
# This card changes what card 247 (landing page and README: positioning and hero)
# settled for the hero; its specs carry the new texts, each change marked "card 267".
require "nokogiri"

module Card267
  README = File.join(ROOT, "README.md")

  LINE = "For product teams and solo builders"
  HEADLINE = "Build at AI speed. Stay in control without the long waits."
  LEAD = "Loop and Ship is a Claude plugin that runs your product workflow from idea to automated tests, build, " \
         "review and release. It adapts to the tracker, statuses and chat you already use. You decide what gets " \
         "built and what goes live. Claude does the routine steps in between. The median card goes live 52 minutes " \
         "after the go-ahead."
  HARNESS = "An agent harness gives AI the tools, rules and feedback loops it needs to work reliably. " \
            "Loop and Ship applies the same principle to your whole product development process."
  # card 289 (landing page and README name Teams): Microsoft Teams next to Slack
  # card 302 (landing page and README name GitLab): ticket comments on GitHub and GitLab, and where the code can live
  WHERE = "It works in Slack and Microsoft Teams threads and in GitHub and GitLab ticket comments, on claude.ai and in Claude Code. " \
          "Your code can live on GitHub or, with Claude Code, on GitLab."
  TITLE = "Loop and Ship: a Claude plugin for product teams and solo builders"
  HERO_VARIANT = "C"

  # What the hero said before this card.
  GONE = ["A multiplayer process harness for AI-powered product development", "A plugin for Claude.",
          "one way of working, from the idea in your chat to the release",
          "routine go-aheads follow rules you set"].freeze
  # The README's own first line stays until the README follows the page.
  README_LINE = "**A multiplayer process harness for AI-powered product development.**"

  WIDTHS = { "a small phone" => [320, 640], "a phone" => [375, 812], "a large phone" => [430, 932],
             "a tablet" => [768, 1024], "a desktop" => [1280, 800] }.freeze

  # On how many lines the word "go-ahead" at the end of the lead stands.
  LINES_OF_GO_AHEAD = <<~JS.freeze
    (() => {
      const lead = document.querySelector("[data-testid=hero] .lead");
      const word = lead && [...lead.querySelectorAll("*")].find((el) => el.textContent.trim() === "go-ahead");
      return word ? word.getClientRects().length : null;
    })()
  JS

  module_function

  def squish(text) = text.to_s.gsub(/\s+/, " ").strip
  def readme_top = File.read(README, encoding: "UTF-8")[/\A.*?(?=^## )/m].to_s

  # The parts of a text in the order they appear in it.
  def in_order(text, parts) = parts.select { |part| text.include?(part) }.sort_by { |part| text.index(part) }
end

RSpec.describe "267 - Hero: the first screen says what Loop and Ship is", story: "267" do
  def squish(text) = Card267.squish(text)
  def meta(key) = first("meta[property='#{key}'], meta[name='#{key}']", visible: :all, minimum: 0)&.[](:content)

  describe "1. The hero says who it is for and what it is" do
    before { visit "/" }

    context "when someone who does not know Loop and Ship lands on the page" do
      it "reads who it is for above the headline, and what it is in the first paragraph" do
        within("[data-testid=hero]") do
          aggregate_failures do
            expect(page).to have_css("[data-testid=eyebrow]", exact_text: Card267::LINE)
            expect(page).to have_css("h1", exact_text: Card267::HEADLINE)
            expect(page).to have_css("p.lead", exact_text: Card267::LEAD)
            expect(page).to have_link("Set up your loop", href: "#start")
            expect(page).to have_link("View on GitHub", href: REPO_URL)
            expect(page).to have_css("figure[data-testid=loop]")
          end
        end
      end

      it "reads them in this order: who it is for, the headline, what it is, what a harness is, where it works" do
        hero = squish(find("[data-testid=hero]").text)
        parts = [Card267::LINE, Card267::HEADLINE, Card267::LEAD, Card267::HARNESS, Card267::WHERE]
        expect(Card267.in_order(hero, parts)).to eq(parts)
      end

      it "reads that it is a plugin for Claude once, in the first paragraph, and none of the earlier wording" do
        hero = squish(find("[data-testid=hero]").text)
        aggregate_failures do
          expect(hero.scan(/plugin/i).size).to eq(1)
          expect(Card267::GONE.select { |text| hero.include?(text) }).to eq([])
        end
      end
    end

    Card267::WIDTHS.each do |device, (width, height)|
      context "when someone reads the first paragraph on #{device} (#{width} px wide)", browser: true do
        it "reads \"go-ahead\" on one line, not broken after its hyphen" do
          open_page_at(width, height)
          expect(browser.driver.evaluate_script(Card267::LINES_OF_GO_AHEAD)).to eq(1)
        end
      end
    end
  end

  describe "2. Search results and link previews say the same" do
    before { visit "/" }

    context "when the page shows up in a search result or a link preview" do
      it "carries the name, what it is and for whom as its title" do
        aggregate_failures do
          expect(page.title).to eq(Card267::TITLE)
          expect(meta("og:title")).to eq(Card267::TITLE)
        end
      end

      it "carries the hero's first paragraph as its description" do
        aggregate_failures do
          expect(meta("description")).to eq(Card267::LEAD)
          expect(meta("og:description")).to eq(Card267::LEAD)
          expect(squish(find("[data-testid=hero] p.lead").text)).to eq(meta("description").to_s)
        end
      end
    end
  end

  describe "3. The visits say which hero was shown" do
    before { visit "/" }

    context "when we compare visits before and after this card" do
      it "finds the new hero named C on the page, where the one before was B" do
        expect(find("[data-testid=hero]")["data-hero-variant"]).to eq(Card267::HERO_VARIANT)
      end
    end
  end

  describe "4. The README opens with the same paragraph" do
    context "when someone opens the repository on GitHub" do
      it "reads the page's first paragraph under the claim, and the README's own first line as before" do
        top = Card267.readme_top
        aggregate_failures do
          expect(top).to include(Card267::LEAD)
          expect(top).to include(Card267::README_LINE)
          expect(top).to include("**#{Card267::HEADLINE}**")
          expect(top).not_to include("one way of working, from the idea in your chat to the release")
        end
      end
    end
  end
end
