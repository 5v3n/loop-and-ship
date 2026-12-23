# Card 250, point 6: README and install walkthrough say how a new version arrives, as
# tried between 2026-12-21 and 2026-12-23 (evidence on 211, launch day checklist, and
# 249, organizations). What was not seen stays named as not known yet.
#
# What it does not check: that claude.ai and Claude Code behave so.
module Card250Updates
  TRIED = "A release reaches you differently depending on how you installed Loop and Ship " \
          "(tried from 2026-12-21 to 2026-12-23, with 1.1.0 to 1.2.1):"
  ROWS = {
    "claude.ai organization (Team, Enterprise)" =>
      "not by itself: organization sync reacts to commits in your private repository, not to a release here. After a release, " \
      "an owner chooses **Check for updates** on the marketplace's page (Organization settings → Plugins & skills → Marketplaces). " \
      "A commit to the private repository does the same, and a workflow there can make it. The plugin's page then shows the " \
      "new version after a reload",
    "claude.ai, your own account (web or desktop app)" =>
      "**Plugins → loop-and-ship → ⋯ → Check for updates**; then it is active at once. Do not wait for it to arrive by itself: " \
      "a marketplace added with 1.1.1 still had it more than 14 hours after 1.2.0. Not known yet: whether **Sync automatically** changes that",
    "Claude Code" =>
      "by itself once auto-update is on for the marketplace (`/plugin`, then **Marketplaces**; it is off until you turn it on), " \
      "for the next session. Without it: `/plugin marketplace update`, then `/plugin update loop-and-ship@loop-and-ship`"
  }.freeze

  module_function

  def text(name) = File.read(File.join(ROOT, name), encoding: "UTF-8")
  def updates = text("README.md")[/^### Updates\n.*?(?=^##+ )/m].to_s
  def walkthrough = text("docs/install-walkthrough.md")
  def part(letter) = walkthrough[/^## Part #{letter}:.*?(?=^## )/m].to_s
  def last_tried(way) = walkthrough.lines.find { |l| l.start_with?("| #{way} |") }.to_s.split("|").map(&:strip).reject(&:empty?).last.to_s
end

RSpec.describe "250 - The install instructions say how updates arrive, as tried", story: "250" do
  context "when someone looks up in the README how a new release arrives" do
    it "reads when it was tried" do
      expect(Card250Updates.updates).to include(Card250Updates::TRIED)
    end

    Card250Updates::ROWS.each do |installed, arrives|
      it "reads for #{installed} what was seen" do
        expect(Card250Updates.updates).to include("| #{installed} | #{arrives} |")
      end
    end
  end

  context "when an owner reads Part A of the walkthrough" do
    it "reads that a release does not arrive by itself, and the two ways to fetch it" do
      expect(Card250Updates.part("A")).to include(
        "**Updates:** a new release of Loop and Ship does not arrive by itself: organization sync reacts to commits in the repository " \
        "it syncs, which is your private one. After a release, open the marketplace's page and choose **Check for updates**; a moment " \
        "later the new version is there (tried on 2026-12-21 with 1.1.0). Any commit to your private repository does the same, and a " \
        "workflow in it can make that commit: 1.2.0 came that way without anyone starting it, and the plugin's page showed the " \
        "next one, 1.2.1, after a reload."
      )
    end

    it "reads that members do not add the marketplace a second time" do
      expect(Card250Updates.part("A")).to include(
        "Tell the team they can go on with Part C, and that nobody needs Part B: whoever adds the marketplace again for " \
        "their own account has the plugin twice, in two versions."
      )
    end
  end

  context "when someone reads Part D of the walkthrough" do
    it "reads the same for an organization, an own account and Claude Code, and what is not known yet" do
      part = Card250Updates.part("D")
      aggregate_failures do
        expect(part).to include("- **Organization (Part A):** an owner or a workflow fetches it, see \"Updates\" in Part A; members do nothing. " \
                                "Owners see each version under **Versions** in the plugin's admin page.")
        expect(part).to include("- **Your own account (Part B):** do not wait for a new release to arrive by itself: a marketplace added with 1.1.1 " \
                                "still had it more than 14 hours after 1.2.0 (not known yet: whether **Sync automatically** changes that). " \
                                "Open **Plugins**, then **loop-and-ship**, the **⋯** menu and **Check for updates**")
        expect(part).to include("- **Claude Code:** by itself once auto-update is on for the marketplace (`/plugin`, then **Marketplaces**; it is off " \
                                "until you turn it on). A running session keeps the version it started with. 1.1.0 came that way within 42 minutes.")
      end
    end
  end

  context "when someone looks up when each way was last tried" do
    it "finds for all five a day since the repository is public" do
      aggregate_failures do
        expect(Card250Updates.last_tried("Your own claude.ai account")).to start_with("2026-12-23 (Sven, with v1.2.0")
        expect(Card250Updates.last_tried("Your team or organization on claude.ai")).to start_with("2026-12-21")
        expect(Card250Updates.last_tried("Claude Code")).to start_with("2026-12-21")
        expect(Card250Updates.last_tried("Any other agent")).to start_with("2026-12-21")
        expect(Card250Updates.last_tried("Without a marketplace")).to start_with("2026-12-23 (Sven, with v1.2.1")
        expect(Card250Updates.walkthrough).to include("Since 2026-12-21 the repository is public: no way needs access to it, and all five were tried since then.")
      end
    end
  end
end
