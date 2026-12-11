# The page is published from site/ by a GitHub Actions workflow on production,
# and its specs run in CI (card 69, acceptance criterion 2).
RSpec.describe "69 - DPF landing page on GitHub Pages: publishing", story: "69" do
  def workflow(name)
    path = File.join(ROOT, ".github/workflows", name)
    expect(File).to exist(path), "#{path} is missing"
    YAML.load_file(path)
  end

  def triggers(flow) = flow["on"] || flow[true] # YAML 1.1 reads a bare `on:` as true

  def steps(flow) = flow.fetch("jobs").values.flat_map { |job| job.fetch("steps", []) }

  context "when production moves (a release)" do
    let(:flow) { workflow("pages.yml") }

    it "publishes the page" do
      expect(triggers(flow).dig("push", "branches")).to eq(["production"])
      expect(steps(flow).map { |s| s["uses"].to_s }).to include(a_string_starting_with("actions/deploy-pages@"))
    end

    it "publishes only the site folder, so docs/ and the plugin stay private" do
      upload = steps(flow).find { |s| s["uses"].to_s.start_with?("actions/upload-pages-artifact@") }
      expect(upload&.dig("with", "path")).to eq("site")
    end
  end

  context "when a pull request changes the page" do
    let(:flow) { workflow("site-specs.yml") }

    it "runs these specs in CI" do
      expect(triggers(flow)).to include("pull_request")
      expect(steps(flow).map { |s| s["run"].to_s }).to include(a_string_including("bundle exec rspec"))
    end
  end
end
