# Card 165: the README says which coding agents Loop and Ship was tested with, in a
# small table with the versions and the result each run documents, and the landing
# page's way "Any other agent" links the test runs. No claim without a run: only
# agents with a documented run in the public test repository appear.
#
# What it does not check: the run documents themselves, which live in the test
# repository (5v3n/loop-and-ship-cli-test-runs), and that their links resolve.
module Card165
  TEST_REPO = "https://github.com/5v3n/loop-and-ship-cli-test-runs"
  # Agent, its version, the Loop and Ship version, the result, and the run's document.
  RUNS = [
    ["Claude Code", "2.1.331", "0.23.0", "works", "#{TEST_REPO}/blob/claude-code/docs/cli/claude-code.md"],
    # since 246 (Tested with: how each agent is checked)
    ["Codex CLI", "0.179.0", "0.23.0", "installs and runs; known gap: a post asked for in passing has no sender line",
     "#{TEST_REPO}/blob/codex/docs/cli/codex.md"]
  ].freeze
  # since 246 (Tested with: how each agent is checked)
  SENTENCE = "Tried by hand with Codex CLI; see the test runs. The skills follow the open Agent Skills standard."

  module_function

  def readme = File.read(File.join(ROOT, "README.md"), encoding: "UTF-8")
  def section = readme[/^## Tested with\n(.*?)(?=^## |\z)/m, 1].to_s
  def squish(text) = text.gsub(/\s+/, " ").strip

  # The table's rows below its header, as cells; a link cell as [text, target].
  def rows
    section.lines.grep(/\A\|/).drop(2).map do |line|
      line.split("|").map(&:strip).reject(&:empty?).map { |cell| cell[/\A\[([^\]]+)\]\(([^)]+)\)\z/] ? [$1, $2] : cell }
    end
  end
end

RSpec.describe "165 - README: tested with which agents", story: "165" do
  context "when someone who uses another coding agent reads the README" do
    it "finds a section Tested with after the ways to install, and in the contents" do
      headings = Card165.readme.scan(/^## (.+)$/).flatten
      aggregate_failures do
        expect(headings).to include("Tested with")
        expect(headings.index("Tested with").to_i).to be > headings.index("Install").to_i
        expect(Card165.readme[/^## Contents\n(.*?)(?=^## )/m, 1].to_s).to include("[Tested with](#tested-with)")
      end
    end

    it "finds each agent with its version, the Loop and Ship version, the result and the run" do
      expect(Card165.rows.map { |r| [r[0], r[1], r[2], r[3], Array(r[4]).last] }).to eq(Card165::RUNS)
    end

    it "is told when the runs were, where they are, and that only documented runs appear" do
      aggregate_failures do
        expect(Card165.section).to include("December 2026")
        expect(Card165.section).to include("(#{Card165::TEST_REPO})")
        expect(Card165.section).to include("Only agents with a documented run appear here.")
      end
    end
  end

  context "when a visitor opens the way Any other agent on the landing page" do
    before { visit "/" }
    let(:way) { find("#start details[data-install-way='skills-cli']", visible: :all) }

    it "reads that it was tried by hand with Codex CLI" do
      expect(Card165.squish(way.all("p", visible: :all).map { |p| p.text(:all) }.join(" "))).to end_with(Card165::SENTENCE)
    end

    it "gets from there to the test runs" do
      link = way.all("a", visible: :all).find { |a| a.text(:all) == "test runs" }
      expect(link && link[:href]).to eq(Card165::TEST_REPO)
    end
  end
end
