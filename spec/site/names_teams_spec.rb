# Card 289: the landing page and the README name Microsoft Teams next to Slack.
# Design version 1798892418-61c5 (draft 2), approved by Sven on 2027-01-02 at 13:22.
# Since 279 (Teams as chat: tried end to end, version 1.3.0) a card has run end to end
# in Teams, so the page may say so. It says "Microsoft Teams" at the first mention
# (the page also speaks of product teams), and one click leads to what Teams needs.
#
# This card changes the last line of the hero that card 267 (hero: the first screen
# says what Loop and Ship is) settled, and replaces the guard of card 7 that kept the
# word "Teams" off the page; those specs carry the change, marked "card 289".
module Card289
  README = File.join(ROOT, "README.md")

  # card 302 (landing page and README name GitLab): ticket comments on GitHub and GitLab, and where the code can live
  WHERE = "It works in Slack and Microsoft Teams threads and in GitHub and GitLab ticket comments, on claude.ai and in Claude Code. " \
          "Your code can live on GitHub or, with Claude Code, on GitLab."
  LINK = "Microsoft Teams" # card 302: the name is the link; "what it needs" since 294, "What Teams needs" in the hero before
  TARGET = "https://github.com/5v3n/loop-and-ship#microsoft-teams"
  README_LINE = "A plugin for Claude. #{WHERE}"
  STEP = "the team chat (e.g. Slack or Microsoft Teams, pick the right workspace or team)"
  HEADING = "## Microsoft Teams"
  NEEDS = [
    "a Microsoft 365 business plan that includes Teams; a personal or Family account is not enough",
    "the one-time consent of an administrator of your Microsoft tenant to Claude's Microsoft 365 connector",
    "that connector in every chat that reads or writes there"
  ].freeze
  ALSO = [
    "Loop and Ship works in Microsoft Teams threads.",
    "Claude cannot be mentioned in a Teams channel yet, so someone asks it to read the thread.",
    "Teams shows you as the sender of what Claude posts for you; every such post starts with `[Claude via <your name>]`."
  ].freeze

  module_function

  def readme = File.read(README, encoding: "UTF-8")
  def squish(text) = text.to_s.gsub(/\s+/, " ").strip

  # The README's section under a heading, up to the next heading of the same level.
  def section(heading) = readme[/^#{Regexp.escape(heading)}\n(.*?)(?=^## |\z)/m, 1].to_s

  # The headings of the README's second level, in their order.
  def headings = readme.scan(/^## (.+)$/).flatten

  # What stands right before the first "Teams" in a text (the product, not the word "teams").
  def before_first_teams(text) = text[/(\S+)\s+Teams/, 1]
end

RSpec.describe "289 - Landing page and README name Teams", story: "289" do
  describe "1. The landing page" do
    before { visit "/" }

    context "when someone whose team works in Microsoft Teams reads the hero" do
      it "reads that Loop and Ship works in Microsoft Teams threads, next to Slack threads and GitHub issues" do
        within("[data-testid=hero]") do
          expect(page).to have_text(Card289::WHERE)
        end
      end

      # card 294 (hero without the Teams link): the link stands in "Get started", no longer in the hero
      it "finds what Teams needs one click away, and the click is counted like the other links to the repository" do
        within("#start") do
          expect(page).to have_link(Card289::LINK, href: Card289::TARGET)
          expect(find_link(Card289::LINK)["data-repository-link"]).to eq("start-teams-needs")
        end
      end

      it "reads the full name at the first mention on the page" do
        expect(Card289.before_first_teams(find("main").text(:all))).to eq("Microsoft")
      end
    end
  end

  describe "2. The README" do
    context "when someone reads the README's opening" do
      it "reads the same sentence as on the page" do
        expect(Card289.readme).to include(Card289::README_LINE)
      end

      it "reads the full name at the first mention" do
        expect(Card289.before_first_teams(Card289.readme)).to eq("Microsoft")
      end
    end

    context "when someone follows the install steps" do
      it "reads Microsoft Teams next to Slack where the team chat is connected" do
        expect(Card289.readme).to include(Card289::STEP)
      end
    end

    context "when someone follows the link from the page" do
      it "lands on a section of its own, after what a session needs, that the contents list" do
        aggregate_failures do
          expect(Card289.readme).to include("#{Card289::HEADING}\n")
          expect(Card289.headings.each_cons(2)).to include(["What a session needs", "Microsoft Teams"])
          expect(Card289.readme).to include("- [Microsoft Teams](#microsoft-teams)")
        end
      end

      it "reads there what Teams needs before the first post, and what is different in Teams" do
        section = Card289.squish(Card289.section(Card289::HEADING))
        aggregate_failures do
          expect(Card289::NEEDS.reject { |need| section.include?(need) }).to eq([])
          expect(Card289::ALSO.reject { |sentence| section.include?(sentence) }).to eq([])
        end
      end

      it "reads no version there" do
        expect(Card289.section(Card289::HEADING)).not_to match(/\d+\.\d+\.\d+/)
      end
    end
  end
end
