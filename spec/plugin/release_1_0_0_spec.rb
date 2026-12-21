# Card 222: Loop and Ship goes public as 1.0.0. The version is readable where the
# skills are installed (one line in ground-rules, the same number as plugin.json),
# the changelog says what 1.0.0 promises, and the plugin's description is the one
# of the launch, without the old name.
#
# What it does not check: that an agent names the number when asked (a hand test
# after the release, e.g. Codex after an install through the skills CLI), and the
# tag and GitHub release, which a person creates after the release.
require "json"

module Card222
  PLUGIN_JSON = File.join(ROOT, "plugins/loop-and-ship/.claude-plugin/plugin.json")
  MARKETPLACE_JSON = File.join(ROOT, ".claude-plugin/marketplace.json")
  GROUND_RULES = File.join(ROOT, "plugins/loop-and-ship/skills/practices/ground-rules/SKILL.md")
  CHANGELOG = File.join(ROOT, "CHANGELOG.md")
  README = File.join(ROOT, "README.md")

  # Card 252 (plugin description follows the positioning; Sven, control room, 2026-12-21 19:14 and 19:16):
  # the words of the landing page's hero (247), no stack skills named any more.
  DESCRIPTION = "A multiplayer process harness for AI-powered product development: from story map card to live, " \
                "test-first, with the team in the loop where it already talks. Every lesson becomes a new card, so " \
                "each round improves the product and the way you build it."
  MARKETPLACE_DESCRIPTION = "Loop and Ship: a multiplayer process harness for AI-powered product development, from " \
                            "story map card to live, test-first, with the team in the loop."
  NEW_KEYWORDS = %w[github-pages kanban story-map].freeze
  # The line an agent reads when the skill is loaded, on any platform.
  VERSION_LINE = /^Version of Loop and Ship: (\d+\.\d+\.\d+)\./
  PROMISE = ["the names of the skills", "the format of `docs/loop-and-ship.md`", "the status names and categories",
             "only with a new major version"].freeze

  module_function

  def read(path) = File.read(path, encoding: "UTF-8")
  def plugin = JSON.parse(read(PLUGIN_JSON))
  def marketplace = JSON.parse(read(MARKETPLACE_JSON))
  def marketplace_entry = marketplace["plugins"].find { |p| p["name"] == "loop-and-ship" }

  # The changelog section of one version, heading included.
  def changelog_section(version)
    read(CHANGELOG)[/^## #{Regexp.escape(version)} .*?(?=^## |\z)/m].to_s
  end
end

RSpec.describe "222 - Release 1.0.0 at the launch", story: "222" do
  let(:version) { Card222.plugin["version"] }

  context "when a team installs Loop and Ship after the launch" do
    it "gets version 1.0.0 or later" do
      expect(Gem::Version.new(version)).to be >= Gem::Version.new("1.0.0")
    end

    it "reads in the changelog what 1.0.0 promises, under the launch day" do
      section = Card222.changelog_section("1.0.0")
      aggregate_failures do
        expect(section.lines.first.to_s.strip).to eq("## 1.0.0 (2026-12-21)")
        expect(section).to include(*Card222::PROMISE)
      end
    end

    it "finds a changelog section for the version the plugin carries, with a date" do
      expect(Card222.changelog_section(version).lines.first.to_s).to match(/\A## #{Regexp.escape(version)} \(\d{4}-\d{2}-\d{2}\)$/)
    end

    it "finds the card that had no changelog line of its own in the section of 1.0.0" do
      expect(Card222.changelog_section("1.0.0")).to include("Refs #230").and include("Refs #227").and include("Refs #222")
    end
  end

  context "when an agent that installed through the skills CLI is asked for the version" do
    it "reads the number in ground-rules, the same as in plugin.json" do
      in_skill = Card222.read(Card222::GROUND_RULES)[Card222::VERSION_LINE, 1]
      expect(in_skill).to eq(version)
    end

    it "finds the line once, outside the description" do
      text = Card222.read(Card222::GROUND_RULES)
      body = text.sub(/\A---\n.*?\n---\n/m, "")
      aggregate_failures do
        expect(body.scan(Card222::VERSION_LINE).size).to eq(1)
        expect(text.scan(Card222::VERSION_LINE).size).to eq(1)
      end
    end
  end

  context "when a maintainer prepares the next release" do
    it "reads in the README that the version is raised in plugin.json and in ground-rules" do
      releases = Card222.read(Card222::README)[/^## Releases\n(.*?)(?=^## )/m, 1].to_s
      expect(releases).to include("plugin.json").and include("skills/practices/ground-rules/SKILL.md")
    end
  end

  context "when someone reads what the plugin is, in Claude's plugin list or in a marketplace" do
    { "plugin.json" => -> { Card222.plugin }, "the plugin entry of marketplace.json" => -> { Card222.marketplace_entry } }.each do |place, entry|
      it "reads the description in #{place}, without the old name" do
        aggregate_failures do
          expect(entry.call["description"]).to eq(Card222::DESCRIPTION)
          expect(entry.call["description"]).not_to match(/formerly|Digital Product Factory/i)
        end
      end
    end

    it "reads the marketplace's own description in the same words" do # card 252
      expect(Card222.marketplace["description"]).to eq(Card222::MARKETPLACE_DESCRIPTION)
    end

    it "finds the plugin under github-pages, kanban and story-map, next to the keywords it had" do
      expect(Card222.marketplace_entry["keywords"]).to include("workflow", "story-mapping", "bdd", "tdd", "rspec", "rails", "render",
                                                               *Card222::NEW_KEYWORDS)
    end

    it "is still led from the old plugin name to the new one" do
      expect(Card222.marketplace["renames"]).to eq("digital-product-factory" => "loop-and-ship")
    end
  end
end
