# Card 237: since the repository is public, an owner of a Team or Enterprise
# organization cannot add it as an organization marketplace any more: claude.ai's
# organization sync takes only private or internal repositories. The landing page,
# the README and the install walkthrough name the way that works: a small private
# repository with one file that lists Loop and Ship by its source. Tried by Sven in
# his own organization on 2026-12-21. The sentences about a private repository are
# gone, and the README's number of skills is the plugin's.
#
# What it does not check: claude.ai itself (the dialog's words, whether the sync
# runs). How a new release arrives is known since 250 (installed plugin without the
# eval cases), as tried from 1.1.0 on; spec/docs/updates_as_tried_spec.rb has the words.
require "json"

module Card237
  # Since 261 (install ways: a next step to click or copy) the landing page leads the
  # owner to Part A of the walkthrough; the private repository is explained there and
  # in the README, no longer on the page.
  WAY = "Owners: to give it to every member at once, add it as an organization marketplace. Walkthrough for owners"
  WALKTHROUGH_URL = "https://github.com/5v3n/loop-and-ship/blob/production/docs/install-walkthrough.md" \
                    "#part-a-owner-adds-loop-and-ship-for-the-whole-organization"
  # What the one file says about Loop and Ship: where organization sync fetches it.
  SOURCE = { "source" => "git-subdir", "url" => "https://github.com/5v3n/loop-and-ship.git",
             "path" => "plugins/loop-and-ship", "ref" => "production" }.freeze
  PRIVATE_TIMES = /while (?:this|the) (?:repository|repo) is private|ask Sven/i

  module_function

  def file(name) = File.read(File.join(ROOT, name), encoding: "UTF-8")
  def squish(text) = text.gsub(/\s+/, " ").strip
  def readme_install = file("README.md")[/^## Install\n(.*?)(?=^## )/m, 1].to_s
  def part_a = file("docs/install-walkthrough.md")[/^## Part A[^\n]*\n(.*?)(?=^## )/m, 1].to_s
  def plugin = JSON.parse(file("plugins/loop-and-ship/.claude-plugin/plugin.json"))
end

RSpec.describe "237 - Install for organizations works with the public repository", story: "237" do
  context "when the owner of an organization opens the way for teams on the landing page" do
    before { visit "/" }
    let(:way) { find("#start details[data-install-way='claude-ai-organization']", visible: :all) }

    it "reads, last in the way, that they can give it to every member at once" do
      expect(Card237.squish(way.all("p", visible: :all).last.text(:all))).to eq(Card237::WAY)
    end

    it "gets from there to Part A of the install walkthrough, which has the file" do
      link = way.all("a", visible: :all).find { |a| a.text(:all) == "Walkthrough for owners" }
      expect(link && link[:href]).to eq(Card237::WALKTHROUGH_URL)
    end
  end

  context "when the owner reads the README instead" do
    it "finds the same way there, with the link to the walkthrough" do
      bullet = Card237.readme_install.lines.find { |l| l.include?("**Your team or organization on claude.ai**") }.to_s
      aggregate_failures do
        expect(bullet).to include("private repository of their own that lists Loop and Ship")
        expect(bullet).to include("Organization sync takes only private repositories")
        expect(bullet).to include("(docs/install-walkthrough.md)")
        expect(bullet).not_to include("adds this repo once")
      end
    end
  end

  context "when the owner follows Part A of the install walkthrough" do
    let(:part_a) { Card237.part_a }
    let(:the_file) { JSON.parse(part_a[/```json\n(.*?)```/m, 1].to_s) }

    it "copies one file that lists Loop and Ship by its source in the public repository" do
      entry = the_file["plugins"].find { |p| p["name"] == "loop-and-ship" }
      aggregate_failures do
        expect(part_a).to include("`.claude-plugin/marketplace.json`")
        expect(the_file["name"]).not_to eq("loop-and-ship"), "the marketplace has a name of its own"
        expect(entry && entry["source"]).to eq(Card237::SOURCE)
      end
    end

    it "is sent to the folder the plugin really lives in" do
      expect(File).to exist(File.join(ROOT, Card237::SOURCE["path"], ".claude-plugin/plugin.json"))
    end

    it "is told to set the default access, which starts as not available" do
      expect(part_a).to include("**Default access**").and include("**Not available**")
    end

    it "is promised no automatic updates, because a release does not arrive by itself" do
      aggregate_failures do
        expect(part_a).not_to include("New versions then reach everyone without you")
        expect(part_a).to include("does not arrive by itself").and include("**Check for updates**")
      end
    end

    it "finds in the table of the five ways that this way was tried on 2026-12-21" do
      row = Card237.file("docs/install-walkthrough.md").lines.find { |l| l.start_with?("| Your team or organization on claude.ai |") }.to_s
      expect(row.split("|").map(&:strip).reject(&:empty?).last).to start_with("2026-12-21")
    end
  end

  context "when anyone reads how to install, now that the repository is public" do
    %w[README.md docs/install-walkthrough.md].each do |name|
      it "is not told in #{name} that the repository is private or to ask for access" do
        expect(Card237.file(name).lines.grep(Card237::PRIVATE_TIMES).map(&:strip).map { |l| l[0, 90] }).to eq([])
      end
    end

    it "reads in the README how many skills the skills CLI finds: as many as the plugin lists" do
      named = Card237.readme_install[/It finds all (\d+) skills/, 1]
      expect(named.to_i).to eq(Card237.plugin["skills"].size)
    end
  end
end
