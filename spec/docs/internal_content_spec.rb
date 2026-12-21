# Card 191: before the repo goes public, what should stay internal leaves it.
# The tracker is checked by hand and by count (the card's thread lists what
# changed); this spec guards the part a test in the repo can guard: team memory
# no longer lives in this repo, every chat knows where it lives now, and the
# files a visitor reads first name no money amounts.
module Card191
  SETTINGS = File.join(ROOT, "docs/loop-and-ship.md")
  MEMORY_REPO = "5v3n/loop-and-ship-memory"
  # Read first by a visitor of the public repo.
  FRONT_FILES = %w[README.md CHANGELOG.md CLAUDE.md docs/loop-and-ship.md].freeze
  # A number with a currency: 1.31 USD, 12 EUR, 5 €, € 5, $12.50. Not $1 or $0 in a shell line.
  MONEY = /\d[\d.,]*\s?(?:USD|EUR|Euro|€)\b|\d[\d.,]*\s?€|€\s?\d|\$\s?\d+[.,]\d{2}\b/

  module_function

  def text(path) = File.read(path, encoding: "UTF-8")

  def rows(heading)
    section(heading).lines.grep(/\A\|/).map { |line| line.split(/(?<!\\)\|/).map(&:strip)[1, 2] }
                    .reject { |label, _| label.nil? || label.empty? || label.start_with?("---") }
                    .to_h
  end

  def section(heading) = text(SETTINGS)[/^## #{Regexp.escape(heading)}\n(.*?)(?=^## |\z)/m, 1].to_s
end

RSpec.describe "191 - Issues checked for internal content before going public", story: "191" do
  context "when a chat looks for the team memory" do
    let(:memory) { Card191.rows("Team memory") }

    it "finds it in the private repo, not on a branch of this one" do
      aggregate_failures do
        expect(memory["Location"]).to include("`#{Card191::MEMORY_REPO}`", "private", "`docs/memory/`", "`main`")
        expect(memory["Location"]).not_to match(/branch `memory`/)
      end
    end

    it "learns at the chat start that the memory repo is attached next to this one" do
      expect(Card191.section("Chat start")).to include("attach `#{Card191::MEMORY_REPO}`", "without cloning")
    end

    it "keeps git as the lock: fetch, re-apply and push again, never force" do
      expect(memory["Lock file"]).to include("none: git", "never force")
    end
  end

  context "when a visitor reads the landing page" do
    # Sven, control room, 2026-12-19 19:08 and 19:11: the name of his other product leaves the page;
    # the tile keeps its numbers and names its source as a product team.
    # Card 247 (design version 1797870004-d528): the tiles are gone; the story stands as one
    # sentence below the chat, still with a product team as its source.
    let(:page_text) { Card191.text(File.join(ROOT, "site/index.html")) }

    it "finds the review story with a product team as its source, not a product by name" do
      aggregate_failures do
        expect(page_text).to include("A product team swapped its review meeting for reviews in the team chat")
        expect(page_text.gsub(/<[^>]+>/, "")).to include("Its review queue fell from 9 to 4 cards in a day and a half.")
        expect(page_text).not_to include("Learn Deeper")
      end
    end
  end

  context "when a visitor reads the files at the front of the public repo" do
    Card191::FRONT_FILES.each do |file|
      it "finds no money amount in #{file}" do
        hits = Card191.text(File.join(ROOT, file)).lines.grep(Card191::MONEY).map { |line| line.strip[0, 80] }
        expect(hits).to eq([])
      end
    end
  end
end
