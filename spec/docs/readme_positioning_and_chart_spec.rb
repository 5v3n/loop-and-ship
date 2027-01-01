# Card 247, point 11: the README's opening follows the landing page, as it has since
# 234 (README matches the landing page): the line that says what Loop and Ship is,
# the claim and its explanation. Below the claim it shows the chart of our measured
# cards as an image, with the same numbers as the page and an alternative text that
# states them. Anthropic's example stays on the page only.
#
# The drawing in spec/fixtures/files/247 is the approved one: design version
# 1797870004-d528, artboard P247-readme-chart (Sven, 2026-12-21 17:18), drawn for
# GitHub's light and dark page: https://claude.ai/artifact/3sDkU6A8m7ppRmuHvqBwW6
# The words of the README's opening and of the alternative text are proposed with
# this spec, for Sven to approve with it; the design shows the picture only.
#
# Not checked here: how GitHub shows the picture on its light and dark page (by eye
# at acceptance), and that the rest of the README stays as it is (seen in the pull
# request). The page's side is in spec/site/positioning_and_hero_spec.rb.
require "cgi"
require "digest"
require "nokogiri"

module Card247Readme
  README = File.join(ROOT, "README.md")
  LANDING = File.join(ROOT, "site/index.html")
  PICTURE = "docs/delivery-time.svg"
  APPROVED = File.join(ROOT, "spec/fixtures/files/247/readme-delivery-time.svg")

  LINE = "A multiplayer process harness for AI-powered product development"
  CLAIM = "Build at AI speed. Stay in control without the long waits."
  # Card 267 (hero MVP): the page's line above the headline says who it is for; the README keeps its own
  # first line until it follows the page, and opens with the page's new lead.
  PAGE_LINE = "For product teams and solo builders"
  LEAD = "Loop and Ship is a Claude plugin that runs your product workflow from idea to automated tests, build, " \
         "review and release. It adapts to the tracker, statuses and chat you already use. You decide what gets " \
         "built and what goes live. Claude does the routine steps in between. The median card goes live 52 minutes " \
         "after the go-ahead."
  HARNESS = "An agent harness gives AI the tools, rules and feedback loops it needs to work reliably. " \
            "Loop and Ship applies the same principle to your whole product development process."
  # The alternative text: the approved drawing's own description.
  ALT = "A timeline of 24 hours from the go-ahead. Half of the cards are live after 52 minutes, 85 percent after " \
        "3.1 hours, 97 percent within the day. One day is the mark of the top group in DORA's 2024 report. " \
        "Measured on 66 cards of two products."
  NUMBERS = ["52 minutes", "3.1 hours", /97 (%|percent)/, "66 cards of two products"].freeze
  # What the picture says in words, each also on the page's chart of our measured cards.
  ON_BOTH = [
    "With Loop and Ship, 85 % of the cards are live within 3.1 hours of the go-ahead, and 97 % within a day",
    "For scale: DORA, the yearly industry report on software delivery, puts its top group at under a day " \
    "from commit to production. Our clock starts earlier, at the go-ahead.",
    "50 % live: 52 minutes", "85 % live: 3.1 hours", "97 % live", "One day: the mark of DORA's top group",
    "Source: the tracker's status history of 66 cards, 33 each from Loop and Ship itself and a second product " \
    "built with it (medians 49 and 58 minutes). Our cards are small. DORA's 2024 report counts from commit to production."
  ].freeze
  # The second product's name is not written here: its spellings are compared by fingerprint.
  NAME_FINGERPRINTS = %w[b15e93c7b11bd2c5 0b216707ead1c984 238266ef049948bc].freeze

  module_function

  def squish(text) = text.to_s.gsub(/\s+/, " ").strip
  def readme = File.read(README, encoding: "UTF-8")

  # The README's opening: everything before its first section.
  def top = readme[/\A.*?(?=^## )/m].to_s

  # The pictures of a text as [alternative text, address], in its order.
  def pictures(text) = text.scan(/!\[([^\]]*)\]\(([^)\s]+)\)/)

  def landing = Nokogiri::HTML(File.read(LANDING, encoding: "UTF-8"))

  # The words of an element of the landing page, as a visitor reads them.
  def on_the_page(selector) = squish(landing.at(selector)&.text)

  def svg(path) = Nokogiri::XML(File.read(path, encoding: "UTF-8")).remove_namespaces!.root

  # What a drawing draws: every element with its attributes and its own words.
  def drawn(root)
    root.xpath(".//*").map do |node|
      own = node.children.select(&:text?).map { |t| squish(t.text) }.reject(&:empty?)
      [node.name, node.attributes.transform_values(&:value).sort, own]
    end
  end

  # The words of a drawing, line after line as one text.
  def words(root) = squish(root.xpath(".//text").map { |t| squish(t.text) }.join(" "))

  def names_the_second_product?(text)
    all = text.downcase.scan(/[a-z0-9]+/)
    (1..3).flat_map { |n| all.each_cons(n).map(&:join) }.uniq
          .any? { |word| NAME_FINGERPRINTS.include?(Digest::SHA256.hexdigest(word)[0, 16]) }
  end

  # The parts found in the text in this order; a part that is missing, or comes too early, is nil.
  def in_order(text, parts)
    from = 0
    parts.map do |part|
      at = text.index(part, from)
      from = at + part.size if at
      at && part
    end
  end
end

RSpec.describe "247 - Landing page and README: positioning and hero, in the README", story: "247" do
  let(:top) { Card247Readme.top }
  let(:chart) { Card247Readme.pictures(top).find { |_, address| address == Card247Readme::PICTURE } }
  let(:picture_file) { File.join(ROOT, Card247Readme::PICTURE) }
  let(:picture) { File.exist?(picture_file) ? Card247Readme.svg(picture_file) : nil }

  context "when someone opens the repository on GitHub" do
    it "reads the line that says what Loop and Ship is, the claim and its explanation, as the page's hero has them" do
      aggregate_failures do
        expect(Card247Readme.on_the_page("[data-testid=hero] [data-testid=eyebrow]")).to eq(Card247Readme::PAGE_LINE) # card 267
        expect(Card247Readme.on_the_page("[data-testid=hero] h1")).to eq(Card247Readme::CLAIM)
        expect(Card247Readme.on_the_page("[data-testid=hero]")).to include(Card247Readme::LEAD, Card247Readme::HARNESS)
        expect(top).to include("**#{Card247Readme::LINE}.**", "**#{Card247Readme::CLAIM}**", Card247Readme::LEAD, Card247Readme::HARNESS)
      end
    end

    it "reads them in this order: the line, the loop, the claim, its explanation, the chart, what a harness is" do
      parts = ["**#{Card247Readme::LINE}.**", "](docs/loop.svg)", "**#{Card247Readme::CLAIM}**", Card247Readme::LEAD,
               "](#{Card247Readme::PICTURE})", Card247Readme::HARNESS]
      expect(Card247Readme.in_order(top, parts)).to eq(parts)
    end

    it "still reads the two lines of today below them: the brainchild, and that it is a plugin for Claude" do
      parts = [Card247Readme::HARNESS, "had a brainchild? Meet Loop and Ship.", "A plugin for Claude."]
      expect(Card247Readme.in_order(top, parts)).to eq(parts)
    end
  end

  context "when someone looks at the chart below the claim" do
    it "sees the chart of our measured cards as an image, and no other new picture" do
      expect(Card247Readme.pictures(top).map(&:last)).to eq(["docs/loop.svg", Card247Readme::PICTURE])
    end

    it "gets its numbers from the alternative text: 52 minutes, 3.1 hours, 97 percent, 66 cards of two products" do
      alt = chart&.first.to_s
      aggregate_failures do
        expect(alt).to eq(Card247Readme::ALT)
        Card247Readme::NUMBERS.each { |number| expect(alt).to match(number) }
      end
    end

    it "sees the approved drawing" do
      expect(File).to exist(picture_file)
      expect(Card247Readme.drawn(picture)).to eq(Card247Readme.drawn(Card247Readme.svg(Card247Readme::APPROVED)))
    end

    it "reads the same numbers in the picture as on the page: 52 minutes, 3.1 hours, 97 %, 66 cards of two products" do
      expect(File).to exist(picture_file)
      in_the_picture = Card247Readme.words(picture)
      on_the_page = Card247Readme.on_the_page("[data-testid=measured-cards]")
      aggregate_failures do
        expect(in_the_picture).to start_with("MEASURED: 66 CARDS OF TWO PRODUCTS")
        expect(on_the_page).to start_with("Measured: 66 cards of two products")
        Card247Readme::ON_BOTH.each do |words|
          expect(in_the_picture).to include(words)
          expect(on_the_page).to include(words)
        end
      end
    end

    it "hears the same numbers from a screen reader that opens the picture itself" do
      expect(File).to exist(picture_file)
      spoken = "#{Card247Readme.squish(picture.at('title')&.text)} #{Card247Readme.squish(picture.at('desc')&.text)}"
      aggregate_failures do
        expect(picture["role"]).to eq("img")
        Card247Readme::NUMBERS.each { |number| expect(spoken).to match(number) }
      end
    end
  end

  context "when someone looks for Anthropic's example in the README" do
    it "does not find it: the example stays on the page" do
      aggregate_failures do
        expect(Card247Readme.readme).not_to match(/Anthropic's example|15 of (its )?20 days/)
        expect(Card247Readme.pictures(Card247Readme.readme).map(&:first).grep(/Anthropic/)).to eq([])
      end
    end
  end

  context "when someone looks for the second product's name" do
    it "finds it neither in the README nor in the picture" do
      texts = [Card247Readme.readme, File.exist?(picture_file) ? File.read(picture_file, encoding: "UTF-8") : ""]
      expect(texts.map { |text| Card247Readme.names_the_second_product?(text) }).to eq([false, false])
    end
  end
end
