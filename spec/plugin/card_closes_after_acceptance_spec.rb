# Card 298: a card closes after its acceptance, not when its pull request is merged.
# A word like "Closes" before the issue number makes GitHub and GitLab close the issue
# at the merge. The ground rules offered it as an option, and setup copied it into the
# settings of a product (trial on GitLab, 2027-01-02). Claude follows it only now and
# then, so an eval cannot hold this reliably; the text can.
#
# What Claude writes is in the eval cases implement/card-stays-open-pull-request
# (a guard, green before the change) and setup/card-stays-open-settings.
RSpec.describe "298 - A card closes after its acceptance, not at the merge", story: "298" do
  closing_word = /\b(?:close[sd]?|fix(?:e[sd])?|resolve[sd]?):?\s+#(?:NN|\d+)/i
  skills = Dir[File.join(ROOT, "plugins/loop-and-ship/skills/**/*.md")].to_h { |f| [f.delete_prefix("#{ROOT}/"), File.read(f, encoding: "UTF-8")] }

  it "no skill offers a word that closes the issue at the merge" do
    offers = skills.flat_map { |file, text| text.scan(closing_word).any? ? ["#{file}: #{text[closing_word]}"] : [] }
    expect(offers).to be_empty
  end

  it "the ground rules name the card in a pull request with Refs" do
    rule = skills.fetch("plugins/loop-and-ship/skills/practices/ground-rules/SKILL.md").lines.find { |l| l.start_with?("- **No pull request without its card.**") }
    expect(rule).to include("`Refs #NN`")
  end
end
