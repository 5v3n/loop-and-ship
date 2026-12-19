# Card 67, the part left for the control room after the release of 0.23.0:
# Loop and Ship's own settings name the hosting skill for its landing page,
# and say that this product uses the skill's next stage (a `production` branch).
module Card67Settings
  SETTINGS = File.join(ROOT, "docs/loop-and-ship.md")

  module_function

  def stack_skills
    section = File.read(SETTINGS, encoding: "UTF-8")[/^## Code and environments\n(.*?)(?=^## |\z)/m, 1].to_s
    section.lines.grep(/\A\| Stack skills \|/).first.to_s
  end
end

RSpec.describe "67 - GitHub Pages hosting: named in Loop and Ship's own settings", story: "67" do
  context "when a chat releases the landing page" do
    it "finds the hosting skill among the stack skills, with the stage this product uses" do
      aggregate_failures do
        expect(Card67Settings.stack_skills).to include("`loop-and-ship:github-pages-hosting`", "landing page")
        expect(Card67Settings.stack_skills).to include("next stage", "`production`")
        expect(Card67Settings.stack_skills).to include("`skill-creator` for evals")
      end
    end
  end
end
