# Card 28: the repo stays MIT, with a copyright line that links to a page that
# outlives domain and repo names, and without an e-mail address. The README says
# what the license covers and that the name and the logo are not licensed.
# Skills copied in from elsewhere keep their attribution (decision on external
# skills, 2026-12-12).
require "json"

module Card28
  LICENSE_FILE = File.join(ROOT, "LICENSE")
  PLUGIN_JSON = File.join(ROOT, "plugins/loop-and-ship/.claude-plugin/plugin.json")
  README = File.join(ROOT, "README.md")
  SKILLS = File.join(ROOT, "plugins/loop-and-ship/skills")
  COPYRIGHT_LINE = "Copyright (c) 2026 Sven Kräuter (https://github.com/5v3n) and contributors"
  EMAIL = /[\w.+-]+@[\w-]+\.[\w.-]+/

  module_function

  def text(path) = File.exist?(path) ? File.read(path, encoding: "UTF-8") : ""

  # The README's section "## License", without its heading.
  def readme_license_section = text(README)[/^## License\n(.*?)(?=^## |\z)/m, 1].to_s

  # A skill's frontmatter as a Hash ({} without one).
  def frontmatter(path)
    yaml = text(path)[/\A---\n(.*?)\n---\n/m, 1]
    yaml ? (YAML.safe_load(yaml) || {}) : {}
  end

  # Skills copied in from elsewhere: they carry a license of their own in the
  # frontmatter (the Agent Skills standard's `license` field) or a LICENSE file
  # of their own in their folder. Our own skills fall under the repo's LICENSE.
  def copied_skills
    Dir[File.join(SKILLS, "**", "SKILL.md")].select do |path|
      frontmatter(path).key?("license") || File.exist?(File.join(File.dirname(path), "LICENSE"))
    end
  end
end

RSpec.describe "28 - Clarify the license", story: "28" do
  context "when someone opens LICENSE" do
    it "finds the MIT License with the copyright line that links to Sven's GitHub profile, and no e-mail address" do
      license = Card28.text(Card28::LICENSE_FILE)

      aggregate_failures do
        expect(license.lines.first.to_s.strip).to eq("MIT License")
        expect(license.lines.map(&:strip)).to include(Card28::COPYRIGHT_LINE)
        expect(license).not_to match(Card28::EMAIL)
      end
    end
  end

  context "when Claude Code or claude.ai reads the plugin's manifest" do
    it "finds the license MIT" do
      expect(JSON.parse(Card28.text(Card28::PLUGIN_JSON))["license"]).to eq("MIT")
    end
  end

  context "when someone reads the README" do
    it "finds a section License, linked from the contents, that names MIT and links to LICENSE" do
      section = Card28.readme_license_section

      aggregate_failures do
        expect(section).not_to be_empty, "README.md has no section \"## License\""
        expect(Card28.text(Card28::README)).to include("[License](#license)")
        expect(section).to include("MIT")
        expect(section).to include("](LICENSE)")
      end
    end

    it "learns that the license covers code and skills, but not the name Loop and Ship or the logo" do
      sentences = Card28.readme_license_section.split(/(?<=[.!?])\s+/)

      aggregate_failures do
        expect(sentences).to include(a_string_matching(/code/i).and(matching(/skills/i)))
        expect(sentences).to include(
          a_string_matching(/Loop and Ship/).and(matching(/\blogo\b/i)).and(matching(/\bnot\b/i))
        )
      end
    end
  end

  context "when a skill is copied in from elsewhere" do
    it "keeps its attribution: a section Attribution with the source's link and its license" do
      missing = Card28.copied_skills.reject do |path|
        attribution = Card28.text(path)[/^## Attribution\n(.*?)(?=^## |\z)/m, 1].to_s
        attribution.match?(%r{https?://}) && attribution.match?(/licen[cs]e/i)
      end

      expect(missing.map { |path| path.delete_prefix("#{ROOT}/") }).to be_empty
    end
  end
end
