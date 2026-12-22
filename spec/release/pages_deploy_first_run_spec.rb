# Card 263: a release puts the landing page live on its first Pages run.
#
# What went wrong: deploy-pages asks once for the uploaded artifact, about half a
# second after the upload in the same job, and GitHub sometimes does not list it yet
# ("Found 0 artifact(s)"). That is a known fault of the action, also in v5
# (actions/deploy-pages, issue 451; the fix, pull request 455, is not released). So
# upload and deploy are two jobs, as in GitHub's own examples, and the deploy gets a
# second try. A re-run of the one old job uploaded a second artifact and failed on that.
#
# The versions of the actions are held here too: an old major version runs on a
# Node.js that GitHub no longer supports, and every run carries a warning about it.
#
# What it does not check: that GitHub deploys. The next three releases show it (point
# 4 of the card). Spec review waived by Sven, 2026-12-22 17:59.
module Card263
  # Constants stay in this module, so they do not leak into other spec files.

  # The current major version of each action, looked up on 2026-12-22 in the tags of
  # its repository; each runs on Node.js 24 (`using:` in its action.yml; the upload is a
  # composite action around actions/upload-artifact v7). A newer one: change it here first.
  VERSIONS = {
    "actions/checkout" => "v7",
    "actions/configure-pages" => "v6",
    "actions/upload-pages-artifact" => "v5",
    "actions/deploy-pages" => "v5",
    "ruby/setup-ruby" => "v1"
  }.freeze

  module_function

  def flows = Dir[File.join(ROOT, ".github/workflows/*.{yml,yaml}")].sort.to_h { |f| [File.basename(f), YAML.load_file(f)] }
  def steps(job) = job.fetch("steps", [])
  def uses(step, action) = step["uses"].to_s.start_with?("#{action}@")
  def pages_jobs = flows.fetch("pages.yml").fetch("jobs")

  # Name and content of the jobs that use an action, e.g. the one that uploads.
  def jobs_with(action) = pages_jobs.select { |_, job| steps(job).any? { |s| uses(s, action) } }

  def release_row
    File.read(File.join(ROOT, "docs/loop-and-ship.md"), encoding: "UTF-8").lines.find { |l| l.start_with?("| Release |") }.to_s
  end
end

RSpec.describe "263 - Pages deploy goes through on the first run", story: "263" do
  describe "The workflows name the current major version of each action" do
    Card263.flows.each do |name, flow|
      it "in #{name}" do
        used = flow.fetch("jobs").values.flat_map { |job| Card263.steps(job) }.filter_map { |s| s["uses"] }
        aggregate_failures do
          expect(used).not_to be_empty
          expect(used).to all(satisfy("be an action at its version in Card263::VERSIONS") { |u| Card263::VERSIONS[u[/\A[^@]+/]] == u[/@(.+)\z/, 1] })
        end
      end
    end
  end

  describe "The deploy finds what was uploaded" do
    let(:upload) { Card263.jobs_with("actions/upload-pages-artifact") }
    let(:deploy) { Card263.jobs_with("actions/deploy-pages") }

    context "when production moves" do
      it "uploads the page once, in a job of its own, and deploys in a second job that waits for it" do
        aggregate_failures do
          expect(upload.size).to eq(1)
          expect(deploy.size).to eq(1)
          expect(upload.keys).not_to eq(deploy.keys)
          expect(Array(deploy.values.first["needs"])).to eq(upload.keys)
          expect(upload.values.flat_map { |j| Card263.steps(j) }.count { |s| Card263.uses(s, "actions/upload-pages-artifact") }).to eq(1)
        end
      end

      it "publishes as the github-pages environment from the job that deploys, and names the address of the try that worked" do
        environment = deploy.values.first["environment"]
        aggregate_failures do
          expect(environment["name"]).to eq("github-pages")
          expect(environment["url"]).to eq("${{ steps.deployment.outputs.page_url || steps.second_try.outputs.page_url }}")
          expect(upload.values.first).not_to have_key("environment")
        end
      end
    end

    context "when the first try does not find it" do
      let(:tries) { Card263.steps(deploy.values.first) }

      it "waits a minute and deploys a second time, and only then" do
        first, wait, second = tries
        only_after_a_failure = "steps.deployment.outcome == 'failure'"
        aggregate_failures do
          expect(tries.size).to eq(3)
          expect(first).to include("id" => "deployment", "continue-on-error" => true)
          expect(first["uses"]).to start_with("actions/deploy-pages@")
          expect(wait).to include("if" => only_after_a_failure, "run" => "sleep 60")
          expect(second).to include("id" => "second_try", "if" => only_after_a_failure, "uses" => first["uses"])
        end
      end

      it "fails for everyone to see when the second try fails too" do
        expect(tries.last).not_to have_key("continue-on-error")
      end
    end
  end

  describe "The settings say what to do when a first run fails all the same" do
    context "when the control room releases" do
      it "reads to start a fresh run, never to re-run the failed one" do
        expect(Card263.release_row).to include(
          "If the Pages run fails all the same, start a fresh one (`gh workflow run pages.yml --ref production`), never a re-run of the failed one"
        )
      end
    end
  end
end
