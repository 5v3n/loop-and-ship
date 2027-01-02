# Card 218: teams whose code lives on GitLab. A skill loads on the words of its
# description, so a person who says "merge request" has to be heard there; the rules
# themselves say once what a pull request is called on GitLab.
#
# What Claude does on GitLab is in the eval cases setup/gitlab-issues-out-of-reach-names-glab,
# setup/gitlab-no-write-access-no-github-link, ground-rules/gitlab-merge-request-needs-card,
# story-map-status/gitlab-free-status-change-swaps-label and
# github-pages-hosting/gitlab-pages-says-what-it-needs.
module Card218
  SKILLS = "plugins/loop-and-ship/skills"
  LONGEST_DESCRIPTION = 1024 # characters, the limit of the Agent Skills standard

  module_function

  def skill(name) = File.read(File.join(ROOT, SKILLS, name, "SKILL.md"), encoding: "UTF-8")
  def description(name) = YAML.safe_load(skill(name)[/\A---\n(.*?)^---$/m, 1]).fetch("description")
  def body(name) = skill(name).sub(/\A---\n.*?^---$/m, "")
end

RSpec.describe "218 - GitLab support: run the loop where the code lives", story: "218" do
  context "when a person on GitLab says merge request" do
    %w[practices/ground-rules commands/implement commands/release].each do |name|
      it "#{name} answers to the word, in a description that is not too long" do
        aggregate_failures do
          expect(Card218.description(name)).to match(/merge request/i)
          expect(Card218.description(name).length).to be <= Card218::LONGEST_DESCRIPTION
        end
      end
    end

    it "the ground rules say once that a pull request is a merge request there, written !NN" do
      rule = Card218.body("practices/ground-rules").lines.grep(/GitLab/).grep(/merge request/i)
      aggregate_failures do
        expect(rule.size).to eq(1)
        expect(rule.join).to include("pull request").and include("`!NN`").and include("`#NN`")
      end
    end
  end

  context "when the agent merges on GitLab after the go" do
    it "release asks for the full commit hash" do
      expect(Card218.body("commands/release").lines.grep(/GitLab/).join).to match(/full (40-character )?commit hash/i)
    end
  end
end
