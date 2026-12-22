# Card 246: the README and the landing page say how each agent is checked. Claude is
# in daily use and its rules are guarded by evals, Codex CLI was tried by hand and
# has a known gap, and any other agent is untested: the open Agent Skills standard
# is why it can load the skills at all. Sven approved the four texts on 2026-12-21
# 14:40, word for word. They are the whole design of this card; the layout stays.
#
# What it does not check: that the texts are true (the evals, the hand test and its
# gap are documented with the eval runs and in the test repository), that the links
# resolve, any page other than the README's section "Tested with" and the landing
# page, and how the way "Any other agent" looks with its longer text.
module Card246
  # Constants stay in this module, so they do not leak into other spec files.

  # 1. README, before the table.
  BUILT_WITH = "Loop and Ship is built with Claude every day, in claude.ai chats and with Claude Code. " \
               "Its rules are guarded by evals, and those evals run in Claude. Other agents are tried by hand."
  # 2. README, the result in the table's row for Codex CLI.
  CODEX_RESULT = "installs and runs; known gap: a post asked for in passing has no sender line"
  # 3. README, below the table, as markdown source.
  ANY_OTHER_AGENT = "Any other agent: untested. The skills follow the open [Agent Skills](https://agentskills.io) " \
                    "standard, so an agent that supports it can load them. Whether it follows every rule is a " \
                    "different question: evals for other agents do not exist yet."
  # 4. Landing page, way "Any other agent": the sentence on what the command does stays, the approved text follows.
  # Since 261 (install ways: a next step to click or copy) a line stands above the command.
  ABOVE_THE_COMMAND = "Run this in your project folder:"
  WAY_STAYS = "It finds the skills and asks which to install and for which agents."
  WAY = "Tried by hand with Codex CLI; see the test runs. The skills follow the open Agent Skills standard."
  # The one link of the way: its words, where it leads, and the id its click is counted under.
  TEST_RUNS = ["test runs", "https://github.com/5v3n/loop-and-ship-cli-test-runs", "install-test-runs"].freeze
  # 5. What the pages said before.
  GONE = "Tested with Codex CLI as well"

  module_function

  def readme = File.read(File.join(ROOT, "README.md"), encoding: "UTF-8")
  def section = readme[/^## Tested with\n(.*?)(?=^## |\z)/m, 1].to_s
  def squish(text) = text.gsub(/\s+/, " ").strip

  # The section in three parts: the text above the table, the table's lines, the text below it.
  def parts
    lines = section.lines
    first = lines.index { |line| line.start_with?("|") }
    last = lines.rindex { |line| line.start_with?("|") }
    return ["", [], ""] unless first

    [squish(lines[0...first].join), lines[first..last], squish(lines[(last + 1)..].join)]
  end

  def above_the_table = parts[0]
  def below_the_table = parts[2]

  # What the column Result says in an agent's row; nil without such a row.
  def result_of(agent)
    header, _rule, *rows = parts[1].map { |line| line.split("|").map(&:strip) }
    row = rows.find { |cells| cells[1] == agent }
    row && row[header.index("Result").to_i]
  end
end

RSpec.describe "246 - Tested with: how each agent is checked", story: "246" do
  describe "1. README: a sentence before the table says how Loop and Ship is checked" do
    context "when someone reads the section Tested with from its top" do
      it "reads, before the table, that it is built with Claude every day, guarded by evals that run in Claude, and that other agents are tried by hand" do
        expect(Card246.above_the_table).to include(Card246::BUILT_WITH)
      end
    end
  end

  describe "2. README: the row for Codex CLI says what works and names the known gap" do
    context "when someone looks up their agent in the table" do
      it "reads for Codex CLI that it installs and runs, with the known gap, and for Claude Code still that it works" do
        aggregate_failures do
          expect(Card246.result_of("Codex CLI")).to eq(Card246::CODEX_RESULT)
          expect(Card246.result_of("Claude Code")).to eq("works")
        end
      end
    end
  end

  describe "3. README: below the table, any other agent is called untested, with the open standard" do
    context "when someone whose agent is missing in the table reads on below it" do
      it "reads that any other agent is untested, can load the skills through the open Agent Skills standard, and has no evals yet" do
        expect(Card246.below_the_table).to include(Card246::ANY_OTHER_AGENT)
      end
    end
  end

  describe "4. Landing page: the way Any other agent says Codex CLI was tried by hand" do
    context "when a visitor opens the way Any other agent" do
      before { visit "/" }
      let(:way) { find("#start details[data-install-way='skills-cli']", visible: :all) }

      it "reads around the command where to run it and what it does, then that Codex CLI was tried by hand and that the skills follow the open standard; test runs is still the way's one link" do
        text = Card246.squish(way.all("p", visible: :all).map { |p| p.text(:all) }.join(" "))
        links = way.all("a", visible: :all).map { |a| [Card246.squish(a.text(:all)), a[:href], a["data-repository-link"]] }
        aggregate_failures do
          expect(text).to eq("#{Card246::ABOVE_THE_COMMAND} #{Card246::WAY_STAYS} #{Card246::WAY}")
          expect(links).to eq([Card246::TEST_RUNS])
        end
      end
    end
  end

  describe "5. No page says an agent works without saying how that was checked" do
    context "when someone reads the README's section Tested with" do
      it "finds a result for Codex CLI that is more than the word works, and nowhere \"#{Card246::GONE}\"" do
        aggregate_failures do
          expect(Card246.result_of("Codex CLI")).not_to be_nil
          expect(Card246.result_of("Codex CLI")).not_to eq("works")
          expect(Card246.section).not_to include(Card246::GONE)
        end
      end
    end

    context "when a visitor reads the whole landing page, shown or hidden" do
      it "nowhere reads \"#{Card246::GONE}\"" do
        visit "/"
        expect(Card246.squish(find("body", visible: :all).text(:all))).not_to include(Card246::GONE)
      end
    end
  end
end
