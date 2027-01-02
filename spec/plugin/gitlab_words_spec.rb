# Card 218: teams whose code lives on GitLab. The ground rules say once what a pull
# request is called there, so every rule for pull requests holds for merge requests.
#
# What Claude does on GitLab is in the eval cases setup/gitlab-issues-out-of-reach-names-glab,
# setup/gitlab-no-write-access-no-github-link, ground-rules/gitlab-merge-request-needs-card,
# story-map-status/gitlab-free-status-change-swaps-label and
# github-pages-hosting/gitlab-pages-says-what-it-needs. The last three were green before the
# change (2027-01-02) and stay as guards.
RSpec.describe "218 - GitLab support: run the loop where the code lives", story: "218" do
  it "says once that a pull request is a merge request on GitLab, written !NN" do
    rules = File.read(File.join(ROOT, "plugins/loop-and-ship/skills/practices/ground-rules/SKILL.md"), encoding: "UTF-8")
    rule = rules.lines.grep(/GitLab/).grep(/merge request/i)
    aggregate_failures do
      expect(rule.size).to eq(1)
      expect(rule.join).to include("pull request").and include("`!NN`").and include("`#NN`")
    end
  end
end
