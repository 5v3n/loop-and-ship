# Card 138: the plugin and its marketplace are called loop-and-ship, three skills
# lose "factory" in their names, and a product's settings live in
# docs/loop-and-ship.md. What `setup` does in a product that still runs on the
# old plugin is checked by the eval cases setup/migrates-product-from-digital-product-factory
# and setup/migration-old-plugin-and-organization-marketplace (and, from card 147,
# setup/move-runs-specs-keeps-history and setup/move-stops-on-red-spec); these specs guard
# what the repo itself ships: names, folders, install texts and the guide.
require "json"

module Card138
  OLD_PLUGIN = "digital-product-factory"
  NEW_PLUGIN = "loop-and-ship"
  RENAMED_SKILLS = { "setup-factory" => "setup", "factory-basics" => "ground-rules", "ask-factory" => "ask" }.freeze
  OLD_NAMES = /#{OLD_PLUGIN}|#{RENAMED_SKILLS.keys.join('|')}/
  OLD_SETTINGS_FILE = "docs/factory.md"
  NEW_SETTINGS_FILE = "docs/loop-and-ship.md"
  PLUGIN_DIR = File.join(ROOT, "plugins", NEW_PLUGIN)
  MIGRATION_CASES = %w[migrates-product-from-digital-product-factory migration-old-plugin-and-organization-marketplace
                       move-runs-specs-keeps-history move-stops-on-red-spec].freeze
  FORMER_NAME = /Digital Product Factory/i
  PAGES = { "landing page" => "/", "legal notice" => "/legal.html", "privacy page" => "/privacy.html" }.freeze
  # The switch, step by step. Removing a marketplace also uninstalls the plugins
  # installed from it (plugin commands reference, "plugin marketplace remove"),
  # so the old plugin is gone before the new one arrives.
  SWITCH_STEPS = [
    "/plugin marketplace remove #{OLD_PLUGIN}",
    "/plugin marketplace add 5v3n/#{NEW_PLUGIN}",
    "/plugin install #{NEW_PLUGIN}@#{NEW_PLUGIN}",
    "/#{NEW_PLUGIN}:setup"
  ].freeze

  module_function

  def json(path) = File.exist?(path) ? JSON.parse(File.read(path, encoding: "UTF-8")) : {}

  def text(path) = File.exist?(path) ? File.read(path, encoding: "UTF-8", invalid: :replace) : ""

  # A skill's text without its history: "## Versions" may say what a skill was called.
  def without_versions(text) = text.sub(/^## Versions\b.*\z/m, "")

  def files_under(dir) = Dir.glob(File.join(dir, "**", "*"), File::FNM_DOTMATCH).select { |f| File.file?(f) }

  def relative(files) = files.map { |f| f.delete_prefix("#{ROOT}/") }

  # The "## " section of the README that holds the first step of the switch.
  def switch_guide
    text(File.join(ROOT, "README.md")).split(/^(?=## )/).find { |section| section.include?(SWITCH_STEPS.first) }.to_s
  end
end

RSpec.describe "138 - Plugin renamed to Loop and Ship, setup migrates products", story: "138" do
  let(:marketplace) { Card138.json(File.join(ROOT, ".claude-plugin/marketplace.json")) }
  let(:manifest) { Card138.json(File.join(Card138::PLUGIN_DIR, ".claude-plugin/plugin.json")) }
  let(:skill_paths) { manifest.fetch("skills", []) }
  let(:readme) { Card138.text(File.join(ROOT, "README.md")) }

  context "when someone adds the marketplace 5v3n/loop-and-ship" do
    it "finds one plugin, and marketplace and plugin are both called loop-and-ship" do
      aggregate_failures do
        expect(marketplace["name"]).to eq(Card138::NEW_PLUGIN)
        expect(marketplace.fetch("plugins", []).map { |p| [p["name"], p["source"]] })
          .to eq([[Card138::NEW_PLUGIN, "./plugins/#{Card138::NEW_PLUGIN}"]])
        expect(manifest["name"]).to eq(Card138::NEW_PLUGIN)
        expect(manifest["repository"]).to eq(REPO_URL)
        expect(Dir.exist?(File.join(ROOT, "plugins", Card138::OLD_PLUGIN))).to be(false)
      end
    end

    it "an install of digital-product-factory is carried over by a renames map" do
      expect(marketplace["renames"]).to eq(Card138::OLD_PLUGIN => Card138::NEW_PLUGIN)
    end
  end

  context "when someone calls a command or a practice" do
    it "setup, ground-rules and ask have replaced setup-factory, factory-basics and ask-factory" do
      names = skill_paths.map { |path| File.basename(path) }
      aggregate_failures do
        expect(names).to include(*Card138::RENAMED_SKILLS.values)
        expect(names & Card138::RENAMED_SKILLS.keys).to eq([])
      end
    end

    it "every skill the plugin lists is there, under the name of its folder" do
      expect(skill_paths).not_to be_empty
      aggregate_failures do
        skill_paths.each do |path|
          skill = Card138.text(File.join(Card138::PLUGIN_DIR, path, "SKILL.md"))
          expect(skill[/\A---\n.*?^name: *"?([\w-]+)"?/m, 1]).to eq(File.basename(path)), "#{path}/SKILL.md"
        end
      end
    end

    it "no skill calls the plugin or the three skills by their old names, except setup, which migrates from them" do
      files = Card138.files_under(File.join(Card138::PLUGIN_DIR, "skills"))
                     .reject { |f| f.include?("/skills/commands/setup/") }
      expect(files).not_to be_empty
      offenders = files.select { |f| Card138.without_versions(Card138.text(f)).match?(Card138::OLD_NAMES) }
      expect(Card138.relative(offenders)).to eq([])
    end

    it "the skills read a product's settings from docs/loop-and-ship.md; only setup still knows docs/factory.md" do
      skills = Card138.files_under(File.join(Card138::PLUGIN_DIR, "skills"))
      ground_rules = Card138.text(File.join(Card138::PLUGIN_DIR, "skills/practices/ground-rules/SKILL.md"))
      offenders = skills.reject { |f| f.include?("/skills/commands/setup/") }
                        .select { |f| Card138.without_versions(Card138.text(f)).include?(Card138::OLD_SETTINGS_FILE) }
      aggregate_failures do
        expect(ground_rules).to include(Card138::NEW_SETTINGS_FILE)
        expect(Card138.relative(offenders)).to eq([])
      end
    end
  end

  context "when the factory's own evals run" do
    let(:evals) { File.join(ROOT, "evals") } # since 250 (installed plugin without the eval cases)

    it "the cases sit in evals/, in folders named after the renamed skills" do
      folders = Dir.children(Dir.exist?(evals) ? evals : ROOT)
      aggregate_failures do
        expect(folders).to include("setup", "ground-rules")
        expect(folders & Card138::RENAMED_SKILLS.keys).to eq([])
        Card138::MIGRATION_CASES.each do |name|
          expect(File.exist?(File.join(evals, "setup", name, "case.yaml"))).to be(true), "setup/#{name}"
        end
      end
    end

    it "no other case names the old plugin, the old skill names or docs/factory.md; only the migration cases start from them" do
      files = Card138.files_under(evals).reject do |f|
        f.include?("/results/") || Card138::MIGRATION_CASES.any? { |name| f.include?("/evals/setup/#{name}/") }
      end
      expect(files).not_to be_empty
      offenders = files.select do |f|
        content = Card138.text(f)
        content.match?(Card138::OLD_NAMES) || content.include?(Card138::OLD_SETTINGS_FILE)
      end
      expect(Card138.relative(offenders)).to eq([])
    end

    it "the factory's own settings point to the plugin folder under its new name" do
      settings = %w[docs/loop-and-ship.md docs/factory.md].map { |f| File.join(ROOT, f) }.find { |f| File.exist?(f) }
      expect(Card138.text(settings)).not_to include("plugins/#{Card138::OLD_PLUGIN}")
    end
  end

  context "when someone reads how to install" do
    it "the landing page installs loop-and-ship from 5v3n/loop-and-ship and no longer names the old plugin" do
      visit "/"
      within("#start") do
        aggregate_failures do
          expect(page).to have_text("/plugin marketplace add 5v3n/loop-and-ship")
          expect(page).to have_text("/plugin install loop-and-ship@loop-and-ship")
          expect(page).not_to have_text(Card138::OLD_PLUGIN)
        end
      end
    end

    it "the README installs and updates loop-and-ship" do
      aggregate_failures do
        expect(readme).to include("/plugin install loop-and-ship@loop-and-ship")
        expect(readme).to include("/plugin update loop-and-ship@loop-and-ship")
        expect(readme).not_to include("#{Card138::OLD_PLUGIN}@#{Card138::OLD_PLUGIN}`.") # the old install line
      end
    end

    it "the README names the old plugin only in the guide for the switch" do
      outside = readme.sub(Card138.switch_guide, "")
      aggregate_failures do
        expect(Card138.switch_guide).not_to be_empty
        expect(outside).not_to match(Card138::OLD_NAMES)
      end
    end

    it "the install walkthrough names loop-and-ship and nothing under the old names" do
      walkthrough = Card138.text(File.join(ROOT, "docs/install-walkthrough.md"))
      aggregate_failures do
        expect(walkthrough).to include("5v3n/loop-and-ship")
        expect(walkthrough).not_to match(Card138::OLD_NAMES)
      end
    end
  end

  context "when the install command names loop-and-ship too" do
    Card138::PAGES.each do |name, path|
      it "the #{name} no longer says \"formerly Digital Product Factory\"" do
        visit path
        hrefs = all("a[href]").map { |a| CGI.unescape(a[:href].to_s) }.join(" ")
        expect("#{page.title} #{page.text} #{hrefs}").not_to match(Card138::FORMER_NAME)
      end
    end

    it "the README no longer says \"formerly Digital Product Factory\"" do
      expect(readme).not_to match(Card138::FORMER_NAME)
    end
  end

  context "when a team moves from the old plugin to Loop and Ship" do
    let(:guide) { Card138.switch_guide }

    it "the README's guide gives the steps in order: old marketplace out, 5v3n/loop-and-ship in, install, run setup" do
      positions = Card138::SWITCH_STEPS.map { |step| guide.index(step) }
      aggregate_failures do
        expect(positions).to all(be_a(Integer)), "missing: #{Card138::SWITCH_STEPS.zip(positions).select { |_, at| at.nil? }.map(&:first)}"
        expect(positions.compact).to eq(positions.compact.sort)
      end
    end

    it "the guide tells an organization that its admin switches the marketplace entry" do
      aggregate_failures do
        expect(guide).to match(/organi[sz]ation/i)
        expect(guide).to match(/admin/i)
      end
    end
  end
end
