# Card 294: the hero names Microsoft Teams without a link; what Teams needs is
# linked in the last line of "Get started".
# Design version 1798902807-b1df (draft 2), approved by Sven on 2027-01-02 at 16:12.
# Since 289 (landing page and README name Teams) the hero's last line ended with the
# link "What Teams needs". Seen live, that distracted: the line names Slack and
# Microsoft Teams, and then came a link for Teams only. The style guide has no quiet
# link on purpose ("Everything a visitor can click is green"), so the place makes it
# quiet: the line for what leads further, under the ways to install.
#
# This card moves the link that card 289 put into the hero; the specs of 289, 206
# (launch switch) and 207 (install every way) carry the change, marked "card 294".
module Card294
  # card 302 (landing page and README name GitLab): ticket comments on GitHub and GitLab, and where the code can live
  WHERE = "It works in Slack and Microsoft Teams threads and in GitHub and GitLab ticket comments, on claude.ai and in Claude Code. " \
          "Your code can live on GitHub or, with Claude Code, on GitLab."
  NEEDS = "What you need: a repository Claude may write to, your team chat or the issue comments, a story map and a tracker."
  # card 302 (landing page and README name GitLab): the two names are the links
  LAST = "The longer version, with troubleshooting: install walkthrough. What it needs for Microsoft Teams and for GitLab."
  LINK = "Microsoft Teams"
  TARGET = "https://github.com/5v3n/loop-and-ship#microsoft-teams"
  COUNTED_AS = "start-teams-needs"

  module_function

  def squish(text) = text.to_s.gsub(/\s+/, " ").strip
end

RSpec.describe "294 - Hero without the Teams link: what Teams needs moves to Get started", story: "294" do
  before { visit "/" }

  describe "1. The hero" do
    context "when a visitor reads the last line of the first screen" do
      it "reads where Loop and Ship works, and nothing after it" do
        within("[data-testid=hero]") do
          expect(Card294.squish(all("p.note").last.text)).to eq(Card294::WHERE)
        end
      end

      it "finds nothing to click in that line" do
        within("[data-testid=hero]") do
          expect(all("p.note a").map { |a| Card294.squish(a.text) }).to eq([])
        end
      end
    end
  end

  describe "2. Get started" do
    context "when someone who connects Microsoft Teams reads to the end of the install section" do
      it "reads the walkthrough and what Teams needs in its last line" do
        expect(Card294.squish(find("#start p.longer").text)).to eq(Card294::LAST)
      end

      it "is led to the README's section on Microsoft Teams, and the click is counted under a name of its own" do
        within("#start p.longer") do
          aggregate_failures do
            expect(page).to have_link(Card294::LINK, href: Card294::TARGET)
            expect(find_link(Card294::LINK)["data-repository-link"]).to eq(Card294::COUNTED_AS)
          end
        end
      end

      it "reads what is needed as before, without a word on Teams" do
        expect(Card294.squish(find("#start p.needs").text)).to eq(Card294::NEEDS)
      end
    end
  end

  describe "3. The whole page" do
    context "when someone counts the links to what Teams needs" do
      it "finds one, and it is not in the hero" do
        links = all("a[href='#{Card294::TARGET}']", visible: :all)
        aggregate_failures do
          expect(links.size).to eq(1)
          expect(all("[data-testid=hero] a[href='#{Card294::TARGET}']", visible: :all).size).to eq(0)
        end
      end
    end
  end
end
