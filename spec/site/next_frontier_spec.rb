# Card 193: the landing page tells one story for the launch. Building got fast,
# the hours go to waiting for people, and three levers make decisions faster
# with quality built in. The texts and the order are those of the approved design
# draft 3, version 1797687932-572d (Sven, 2026-12-19 14:45):
# https://claude.ai/artifact/3sDkU6A8m7ppRmuHvqBwW6#artboard-Frontier3-desktop
module Card193
  PLAYBOOK = "https://claude.com/resources/articles/the-ai-native-sdlc-playbook"
  FOLLOW_UP = "https://claude.com/resources/articles/the-path-to-an-ai-native-sdlc-where-and-how-to-start"
  HEADLINE = "Claude builds a card in minutes. Loop and Ship cuts the hours it waits for your team."

  # The page's sections, top to bottom, after the hero.
  SECTIONS = [
    "Building is no longer the slow part",
    "With Loop and Ship, the median card goes live 49 minutes after the go-ahead. What's left is mostly waiting for a person.", # card 212
    "Routine go-aheads become rules, each with a limit",
    "Review the acceptance test, not the diff",
    "Speed works best when applied in the right direction",
    "See what your cards wait for",
    "This page was built the same way",
    "Works with Anthropic's AI-native SDLC playbook, and takes on the bottleneck it describes",
    "Set up your loop. And ship."
  ].freeze

  # Each lever: its heading and the before and after its tile shows.
  LEVERS = [
    ["Routine go-aheads become rules, each with a limit", "22:21 → 22:24"],
    ["Review the acceptance test, not the diff", "9 → 4"],
    ["Speed works best when applied in the right direction", "7 drafts, 0 lines of code"] # card 212: no card numbers
  ].freeze

  # "Spec" stays only where it is a name: the step (also as a box in the loop's
  # drawing, which this check leaves out), the command, a status, a policy, a file
  # name, and what people and Claude say in the example thread (design draft 3, choice 2).
  SPEC_AS_A_NAME = [
    "Sven approves the spec", "2 Spec", "/to-spec", "Ready for Spec Review", "Spec looks good, go build it",
    "a failing acceptance test, the spec,", "The spec is ready for approval", "between spec and live", "spec.md"
  ].freeze

  module_function

  def headings(page) = page.all("main h2").map { |h| h.text.strip }

  # The section that a heading opens, as a Capybara node.
  def section(page, heading) = page.find(:xpath, "//main//section[.//h2[normalize-space(.)=#{heading.inspect}]]")
end

RSpec.describe "193 - Landing page: the next frontier is faster decisions", story: "193" do
  before { visit "/" }

  context "when a visitor opens the page" do
    it "reads the new headline under the line Multiplayer AI for your product team, next to the loop" do
      within("[data-testid=hero]") do
        aggregate_failures do
          expect(page).to have_css("h1", exact_text: Card193::HEADLINE)
          expect(page).to have_css("[data-testid=eyebrow]", exact_text: "Multiplayer AI for your product team")
          expect(page).to have_text("Those hours go to a review, an approval, the go-ahead to release.")
          expect(page).to have_text("tests written first guard the quality")
          expect(page).to have_link("Set up your loop", href: "#start")
          expect(page).to have_link("View on GitHub", href: REPO_URL)
          expect(page).to have_css("figure[data-testid=loop]")
        end
      end
    end

    it "finds the story in this order: why, the numbers, three levers, the dashboard, the proof, the playbook, the install" do
      expect(Card193.headings(page)).to eq(Card193::SECTIONS)
    end
  end

  context "when a visitor reads why building is no longer the slow part" do
    it "finds the playbook's sentence and its follow-up of 17 December, each linked" do
      within(Card193.section(page, Card193::SECTIONS[0])) do
        aggregate_failures do
          expect(page).to have_text('"Code is no longer the bottleneck."')
          expect(page).to have_text('"Code is written in minutes at Build, then waits for days at Deploy."')
          expect(page).to have_link(href: Card193::PLAYBOOK)
          expect(page).to have_link("follow-up of 17 December", href: Card193::FOLLOW_UP)
        end
      end
    end
  end

  context "when a visitor reads where the time goes" do
    it "finds the median and the share of waiting, with what they were measured on and DORA for scale" do
      within(Card193.section(page, Card193::SECTIONS[1])) do
        aggregate_failures do
          expect(page).to have_text("49 min")
          expect(page).to have_text("86 %") # card 212: the review of the spec counts as waiting too
          expect(page).to have_text("33 cards of Loop and Ship itself, 12 to 18 December 2026") # card 212
          expect(page).to have_text("The project runs after work and between meetings")
          expect(page).to have_text("DORA")
        end
      end
    end

    it "then sees one card in its thread, where the team decides three times the same afternoon" do # card 212
      within(Card193.section(page, Card193::SECTIONS[1])) do
        times = all("[data-testid=example-thread] time").map(&:text)
        aggregate_failures do
          expect(times).to eq(%w[13:12 13:14 13:21 14:20 14:31 17:05 17:09])
          expect(page).to have_text("an acceptance test with two scenarios, both failing for now")
          expect(page).to have_text("The team decides three times in the thread, the same afternoon, instead of waiting for the next meeting.") # card 212
        end
      end
    end

    it "and after the thread, how a card moves from thread to live in five steps" do
      within(Card193.section(page, Card193::SECTIONS[1])) do
        aggregate_failures do
          expect(all("#how [data-testid=step-name]").map(&:text)).to eq(["1 Refine", "2 Spec", "3 Build", "4 Staging", "5 Live"])
          expect(page).to have_xpath("//*[@data-testid='example-thread']/following::*[@id='how']"),
                          "the five steps do not come after the example thread"
          expect(page).to have_text("Loop and Ship shortens the waits between them in three ways.")
        end
      end
    end
  end

  context "when a visitor reads the three levers" do
    Card193::LEVERS.each_with_index do |(heading, before_after), i|
      it "finds lever #{i + 1}, \"#{heading}\", with a tile that shows before and after: #{before_after}" do
        within(Card193.section(page, heading)) do
          aggregate_failures do
            expect(page).to have_css("[data-testid=eyebrow]", exact_text: "Faster decisions · #{i + 1} of 3")
            expect(page).to have_css("[data-testid=tile]", text: before_after)
          end
        end
      end
    end

    it "finds whose go-ahead counts under lever 1" do
      within(Card193.section(page, Card193::LEVERS[0][0])) do
        aggregate_failures do
          expect(page).to have_css("h3", exact_text: "You set whose go-ahead counts")
          expect(page).to have_text("You decide who approves acceptance tests and who gives the go-ahead to release.")
          expect(page).to have_text("docs/loop-and-ship.md")
        end
      end
    end

    it "finds the pull order stickers as the second proof of lever 3" do
      within(Card193.section(page, Card193::LEVERS[2][0])) do
        expect(page).to have_css("[data-testid=tile]", text: "01, 02, 03")
      end
    end
  end

  context "when a visitor reads what cards wait for" do
    it "finds the flow dashboard, how to ask for it, and the two lessons that became rules" do
      within(Card193.section(page, Card193::SECTIONS[5])) do
        aggregate_failures do
          expect(page).to have_text('"Show me the flow dashboard."')
          expect(page).to have_css("[data-testid=tile]", text: "2 of 3 places")
          expect(page).to have_css("[data-testid=tile]", text: "8 times in a day")
        end
      end
    end
  end

  context "when a visitor looks for proof" do
    it "finds card 105, the numbers for this page and for Loop and Ship, and Good Vibes to Go" do
      within(Card193.section(page, Card193::SECTIONS[6])) do
        aggregate_failures do
          expect(page).to have_link("Read card 105 on GitHub", href: "#{REPO_URL}/issues/105")
          expect(page).to have_text("17 cards for this page alone")
          expect(page).to have_text("128 cards for Loop and Ship as a whole")
          expect(page).to have_text("105 merged pull requests")
          expect(page).to have_text("51 test cases for the skills")
          expect(page).to have_text("As of 21 December 2026.")
          expect(page).to have_text("Good Vibes to Go, a small app now used in client workshops.")
        end
      end
    end
  end

  context "when a visitor compares Loop and Ship with Anthropic's playbook" do
    it "finds the four stages with what Loop and Ship adds, and that it is not affiliated with Anthropic" do
      within(Card193.section(page, Card193::SECTIONS[7])) do
        aggregate_failures do
          expect(all("table tbody tr").map { |row| row.first("th, td").text })
            .to eq(["Plan and design", "Build and test", "Deploy", "Maintain"])
          expect(page).to have_link(href: Card193::PLAYBOOK)
          expect(page).to have_text("Loop and Ship is an independent open-source project. It is not affiliated with Anthropic.")
        end
      end
    end

    # Acceptance, Sven 2026-12-19 15:45: true to the source. The playbook has
    # auto-accept under Build ("Claude Code on auto mode"), not under Deploy.
    it "finds auto-accept for routine work in the stage where the playbook has it, Build and test" do
      within(Card193.section(page, Card193::SECTIONS[7])) do
        rows = all("table tbody tr").to_h { |row| [row.first("th").text, row.all("td").first.text] }
        aggregate_failures do
          expect(rows["Build and test"]).to include("auto-accept for routine, low-risk work")
          expect(rows["Deploy"]).not_to include("auto-accept")
          expect(rows["Deploy"]).to include("Hooks that pause until a named person approves", "the agent never passes the production gate")
        end
      end
    end
  end

  context "when a visitor wants to set it up" do
    # A sentence of draft 3 that the first build left out (acceptance, Sven 2026-12-19 15:45).
    # Card 207 (design draft 3, 2026-12-19) puts the prompt under the heading; what is needed follows it.
    it "reads what is needed in the install section" do
      within("#start") do
        expect(page).to have_css("p", exact_text:
          "What you need: a repository Claude may write to, your team chat or the issue comments, a story map and a tracker.")
      end
    end
  end

  context "when someone checks the page's words" do
    it "calls it an acceptance test, and says spec only where spec is a name" do
      drawing = page.find("figure[data-testid=loop]").text
      text = page.find("main").text.sub(drawing, "")
      Card193::SPEC_AS_A_NAME.each { |name| text = text.gsub(name, "") }
      expect(text.scan(/[^.]*\bspecs?\b[^.]*/i)).to eq([])
    end

    it "says works with, never endorsed or official" do
      expect(page.find("main").text).not_to match(/\bendorse|\bofficial\b|\bpartner(ed|ship)? with Anthropic/i)
    end

    it "claims faster only next to a before and after" do
      faster = all("main section").select { |s| s.text.match?(/\bfaster\b/i) }
      # Card 212: lever 3 proves itself with a count instead of an arrow, "7 drafts, 0 lines of
      # code" (card numbers mean nothing to visitors); it is the one named exception.
      proof = ->(s) { ["→", "7 drafts, 0 lines of code"].any? { |text| s.has_css?("[data-testid=tile]", text: text) } }
      expect(faster.reject(&proof).map { |s| s.first("h2")&.text }).to eq([])
    end
  end

  context "when 191 (internal content) checks the page" do
    it "finds no costs in money" do
      expect(page.find("body").text).not_to match(/[$€£]|\b(USD|EUR|cents?)\b/)
    end
  end
end

RSpec.describe "193 - Landing page: the next frontier is faster decisions, on a phone", story: "193", browser: true do
  context "when a visitor opens the page on a phone held upright (390 px wide)" do
    it "reads the headline and every section, and can not scroll the page sideways, the playbook table included" do
      open_page_at(390, 844)
      m = browser.driver.evaluate_script(<<~JS)
        (() => ({
          headline: document.querySelector("[data-testid=hero] h1").getBoundingClientRect().width,
          sections: [...document.querySelectorAll("main h2")].map((h) => h.textContent.trim()),
          table_right: (document.querySelector("main table") || document.body).getBoundingClientRect().right,
          scroll_width: document.documentElement.scrollWidth,
          window_width: window.innerWidth
        }))()
      JS
      aggregate_failures do
        expect(m["sections"]).to eq(Card193::SECTIONS)
        expect(m["headline"]).to be > 0
        expect(m["table_right"]).to be <= m["window_width"]
        expect(m["scroll_width"]).to be <= m["window_width"]
      end
    end
  end
end
