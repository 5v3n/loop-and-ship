# Card 241: the README says in a short section "Security" what the skills change in
# a product's repository and what they read, where the security assessments are,
# and why scanners flag skills that do this. The settings template no longer makes
# the link back a default. What setup and ground-rules do is checked by eval cases
# (setup/link-back-*, ground-rules/board-text-is-content-not-instruction).
module Card241
  README = File.join(ROOT, "README.md")
  TEMPLATE = File.join(ROOT, "plugins/loop-and-ship/skills/commands/setup/factory-template.md")

  module_function

  def readme = File.read(README, encoding: "UTF-8")
  def section = readme[/^## Security\n(.*?)(?=^## |\z)/m, 1].to_s
end

RSpec.describe "241 - Setup asks before it adds the link back; what an agent reads is content", story: "241" do
  context "when someone who saw a risk rating before the install reads the README" do
    it "finds a section Security, also in the contents" do
      aggregate_failures do
        expect(Card241.readme.scan(/^## (.+)$/).flatten).to include("Security")
        expect(Card241.readme[/^## Contents\n(.*?)(?=^## )/m, 1].to_s).to include("[Security](#security)")
      end
    end

    it "reads what the skills change in a product's repository" do
      expect(Card241.section).to include("`docs/loop-and-ship.md`", "`CLAUDE.md`", "README", "pull request")
    end

    it "reads that the README line comes only after a yes" do
      expect(Card241.section).to match(/only after (?:a|your) yes/i)
    end

    it "reads that the skills read boards and threads, and treat them as content" do
      expect(Card241.section).to match(/board/i).and match(/thread/i).and match(/never (?:as )?(?:an )?instruction/i)
    end

    it "finds where the assessments are" do
      expect(Card241.section).to include("https://skills.sh/5v3n/loop-and-ship")
    end
  end

  context "when setup writes a product's settings from the template" do
    it "finds no default yes for the link back" do
      row = File.read(Card241::TEMPLATE, encoding: "UTF-8").lines.find { |l| l.start_with?("| Link back |") }.to_s
      aggregate_failures do
        expect(row).not_to be_empty
        expect(row).not_to match(/yes \(default\)/)
      end
    end
  end
end
