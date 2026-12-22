# Card 265: the hosting skill for GitHub Pages hands out the workflow that this
# repository deploys its own page with since 263 (Pages deploy goes through on the
# first run), so a version raised here is raised there, too. Only the branch differs:
# the skill's default is `main`, this repository publishes from `production`.
#
# What Claude does with the skill (writes the workflow, starts a fresh run after a
# failed one, names an old workflow and leaves it alone) is in the eval cases
# setup-workflow-deploys-on-first-run, failed-pages-run-starts-a-fresh-one and
# release-names-the-old-workflow.
module Card265
  SKILL = "plugins/loop-and-ship/skills/practices/github-pages-hosting/SKILL.md"

  module_function

  def file(name) = File.read(File.join(ROOT, name), encoding: "UTF-8")
  def handed_out = file(SKILL).scan(/^```yaml\n(.*?)^```/m).flatten.map { |yaml| YAML.safe_load(yaml) }.select { |flow| flow["jobs"] }
  def ours = YAML.load_file(File.join(ROOT, ".github/workflows/pages.yml"))
  def triggers(flow) = flow["on"] || flow[true] # YAML 1.1 reads a bare `on:` as true
end

RSpec.describe "265 - GitHub Pages hosting skill: deploy goes through on the first run", story: "265" do
  context "when a product takes the workflow from the skill" do
    it "gets one workflow, with the same jobs, steps and versions as our own" do
      aggregate_failures do
        expect(Card265.handed_out.size).to eq(1)
        expect(Card265.handed_out.first["jobs"]).to eq(Card265.ours["jobs"])
      end
    end

    it "publishes on every push to main, by hand on request, and with no more rights than our own" do
      flow = Card265.handed_out.first
      aggregate_failures do
        expect(Card265.triggers(flow)).to eq("push" => { "branches" => ["main"] }, "workflow_dispatch" => nil)
        expect(flow.slice("permissions", "concurrency")).to eq(Card265.ours.slice("permissions", "concurrency"))
      end
    end
  end
end
