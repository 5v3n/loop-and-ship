# Card 302: the landing page and the README name GitLab.
# Design version 1798912071-8cf2 (draft 4), approved by Sven on 2027-01-02 at 18:50.
# Since 218 (GitLab support, version 1.4.0) a card has run end to end on GitLab, so the
# page may say so. The hero's last line keeps three things apart: where the team talks
# (Slack and Microsoft Teams threads, ticket comments on GitHub and GitLab), where Claude
# runs (claude.ai, Claude Code) and where the code lives (GitHub or, with Claude Code,
# GitLab). What GitLab needs is one click away in the last line of "Get started", and
# the two names there are the links, so no two links read the same.
#
# This card changes the hero's last line that cards 267, 289 and 294 settled and the
# last line of "Get started" that 294 settled; their specs and those of 206, 207, 247
# and 7 carry the change, marked "card 302".
module Card302
  README = File.join(ROOT, "README.md")

  TALK = "It works in Slack and Microsoft Teams threads and in GitHub and GitLab ticket comments, on claude.ai and in Claude Code."
  CODE = "Your code can live on GitHub or, with Claude Code, on GitLab."
  WHERE = "#{TALK} #{CODE}"
  LAST = "The longer version, with troubleshooting: install walkthrough. What it needs for Microsoft Teams and for GitLab."
  NEEDS_LINE = "What you need: a repository Claude may write to, your team chat or the issue comments, a story map and a tracker."
  LINKS = [
    { text: "Microsoft Teams", href: "https://github.com/5v3n/loop-and-ship#microsoft-teams", counted_as: "start-teams-needs" },
    { text: "GitLab", href: "https://github.com/5v3n/loop-and-ship#gitlab", counted_as: "start-gitlab-needs" }
  ].freeze

  README_LINE = "A plugin for Claude. #{WHERE} More at [loopandship.com]"
  SESSION = "- access to the product repo (on GitHub: GitHub app access for that repo; on GitLab: see [GitLab](#gitlab)),"
  HEADING = "## GitLab"
  OPENS = "Loop and Ship works with a repository on GitLab: its work items (issues) as tracker and thread, merge requests, pipelines and GitLab Pages. It needs:"
  NEEDS = [
    "- Claude Code on your own machine; Claude on the web cannot work in a GitLab repository yet,",
    "- GitLab's command-line tool [`glab`](https://docs.gitlab.com/cli/), signed in through the browser with `glab auth login`,",
    "- the role Developer or higher in the project."
  ].freeze
  ALSO = [
    "On gitlab.com, a new account may have to verify its identity before its first pipeline runs.",
    "Tried with Claude Code on a Mac and a private project on gitlab.com; a company's own GitLab server is not tried.",
    "GitLab shows you as the author of what Claude posts for you; every such post starts with `[Claude via <your name>]`."
  ].freeze

  module_function

  def readme = File.read(README, encoding: "UTF-8")
  def squish(text) = text.to_s.gsub(/\s+/, " ").strip

  # The README's section under a heading, up to the next heading of the same level.
  def section(heading) = readme[/^#{Regexp.escape(heading)}\n(.*?)(?=^## |\z)/m, 1].to_s

  # The headings of the README's second level, in their order.
  def headings = readme.scan(/^## (.+)$/).flatten
end

RSpec.describe "302 - Landing page and README name GitLab", story: "302" do
  describe "1. The landing page" do
    before { visit "/" }

    context "when someone whose team keeps its code on GitLab reads the last line of the first screen" do
      it "reads where the team talks, where Claude runs and where the code can live" do
        within("[data-testid=hero]") do
          expect(Card302.squish(all("p.note").last.text)).to eq(Card302::WHERE)
        end
      end

      it "finds nothing to click in that line" do
        within("[data-testid=hero]") do
          expect(all("p.note a").map { |a| Card302.squish(a.text) }).to eq([])
        end
      end

      it "reads that GitLab needs Claude Code wherever the first screen names GitLab" do
        hero = Card302.squish(find("[data-testid=hero]").text)
        aggregate_failures do
          expect(hero.scan("GitLab").size).to eq(2)
          expect(hero).to include("with Claude Code, on GitLab")
        end
      end
    end

    context "when someone who connects Microsoft Teams or GitLab reads to the end of the install section" do
      it "reads the walkthrough and what the two need in its last line" do
        expect(Card302.squish(find("#start p.longer").text)).to eq(Card302::LAST)
      end

      Card302::LINKS.each do |link|
        it "is led to the README's section by the name \"#{link[:text]}\", and the click is counted as #{link[:counted_as]}" do
          within("#start p.longer") do
            aggregate_failures do
              expect(page).to have_link(link[:text], href: link[:href], exact: true)
              expect(find_link(link[:text], exact: true)["data-repository-link"]).to eq(link[:counted_as])
            end
          end
        end
      end

      it "finds no two links there that read the same" do
        texts = all("#start p.longer a").map { |a| Card302.squish(a.text) }
        expect(texts).to eq(texts.uniq)
      end

      it "reads what is needed as before" do
        expect(Card302.squish(find("#start p.needs").text)).to eq(Card302::NEEDS_LINE)
      end
    end

    context "when someone counts the links to what GitLab needs" do
      it "finds one, and it is not in the hero" do
        href = Card302::LINKS.last[:href]
        aggregate_failures do
          expect(all("a[href='#{href}']", visible: :all).size).to eq(1)
          expect(all("[data-testid=hero] a[href='#{href}']", visible: :all).size).to eq(0)
        end
      end
    end
  end

  describe "2. The README" do
    context "when someone reads the README's opening" do
      it "reads the same two sentences as on the page" do
        expect(Card302.readme).to include(Card302::README_LINE)
      end
    end

    context "when someone reads what a session needs" do
      it "is pointed to the section on GitLab for a repository there" do
        expect(Card302.section("## What a session needs")).to include("#{Card302::SESSION}\n")
      end
    end

    context "when someone follows the link from the page" do
      it "lands on a section of its own, after Microsoft Teams, that the contents list" do
        aggregate_failures do
          expect(Card302.readme).to include("#{Card302::HEADING}\n")
          expect(Card302.headings.each_cons(2)).to include(["Microsoft Teams", "GitLab"])
          expect(Card302.readme).to include("- [GitLab](#gitlab)")
        end
      end

      it "reads there what GitLab needs, and what is a hint only" do
        section = Card302.section(Card302::HEADING)
        aggregate_failures do
          expect(section).to include(Card302::OPENS)
          expect(Card302::NEEDS.reject { |need| section.include?("#{need}\n") }).to eq([])
          expect(Card302::ALSO.reject { |sentence| Card302.squish(section).include?(sentence) }).to eq([])
          expect(section.lines.grep(/^- /).size).to eq(Card302::NEEDS.size), "the identity verification is a hint, not a need"
        end
      end

      it "reads no version there" do
        expect(Card302.section(Card302::HEADING)).not_to match(/\d+\.\d+\.\d+/)
      end
    end

    context "when someone follows the claude.ai steps" do
      it "reads no GitLab where the tools are connected, because GitLab does not work on claude.ai yet" do
        step = Card302.readme.lines.find { |l| l.start_with?("6. Connect your tools once") }
        expect(step).not_to include("GitLab")
      end
    end
  end
end
