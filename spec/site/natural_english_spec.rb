# Card 152: the landing page reads like natural English and calls the product by its
# name. The new texts are the artboard "Texts of the landing page, revised" of the
# approved design draft, version 1797432854-b4c5:
# https://claude.ai/artifact/3sDkU6A8m7ppRmuHvqBwW6
# Texts the artboard does not list stay as they are.

NEW_INTRO = "An AI chat belongs to one person, even on a team plan. Product work is a team sport. " \
            "Loop and Ship brings Claude into your team's chat: you talk in the thread, Claude does the work, " \
            "and your approvals decide what gets built and what ships."

# [where, today, proposed]
REVISED_TEXTS = [
  ["intro", "AI chats belong to one person, even on team plans.", NEW_INTRO],
  ["main button", "Set up the factory", "Set up your loop"],
  ["second action", "Open the repository", "View on GitHub"],
  ["thread title", "12 - Late joiners see the results", "12 - Latecomers see the results"],
  ["Jule, 13:12", "takes it on", "picks it up"],
  ["Jule, 13:12", "Late joiners keep asking what they missed.", "Latecomers keep asking what they missed."],
  ["Claude, 13:14", "Card 12 (late joiners see the results) is on the story map and in the tracker.",
   "Card 12 (latecomers see the results) is on the story map and in the tracker."],
  ["Claude, 14:02", "Spec for approval: two scenarios, both red for now. Do they say what you want?",
   "The spec is ready for approval: two scenarios, both failing for now. Do they describe what you want?"],
  ["Claude, 15:47", "On staging: late joiners now land on the results. Does it look right?",
   "It's on staging: latecomers now land on the results. Does it look right?"],
  ["Jule, 17:05", "gives the go", "gives the go-ahead"],
  ["Jule, 17:05, and 5 Live", "We all approve what we tested, ship it!", "We've all tested it and it works. Ship it!"],
  ["How it works, heading", "How a card goes from thread to live", "How a card moves from thread to live"],
  ["How it works, intro",
   "People decide at three moments: what the team takes on, what gets built and what goes live. In between, " \
   "Claude does the work, alone where a policy allows it, and keeps the story map, the tracker and the thread up to date.",
   "People decide at three points: what the team picks up, what gets built and what goes live. In between, " \
   "Claude does the work, on its own where a policy allows it, and keeps the story map, the tracker and the thread up to date."],
  ["2 Spec, policy", "Next card, max 2 from spec to live", "Next card, at most 2 between spec and live"],
  ["4 Staging, policy", "Green CI, max 3 waiting on staging", "CI passes, at most 3 waiting on staging"],
  ["4 Staging, Claude", "Puts it on staging and asks in the thread.", "Puts it on staging and asks for a review in the thread."],
  ["5 Live, Claude", "Releases, reports in the thread and closes the card.", "Releases it, reports back in the thread and closes the card."],
  ["Who gives the go-ahead, heading", "Whose go counts is a setting", "You set whose go-ahead counts"],
  ["Who gives the go-ahead, first paragraph",
   "You decide who approves specs and who gives the go to release. It's written down in one file in your repository, " \
   "docs/loop-and-ship.md, and Claude checks it before it acts. A thumbs-up from anyone else is not a go.",
   "You decide who approves specs and who gives the go-ahead to release. It's written down in one file in your repository, " \
   "docs/loop-and-ship.md, and Claude checks it before acting. A thumbs-up from anyone else doesn't count."],
  ["Who gives the go-ahead, second paragraph",
   "A standing go lets Claude carry on alone at a step, each with a limit: for example \"start the spec of the next card\", " \
   "with at most two cards between spec and live, or \"merge to staging on green CI\", with at most three cards waiting for review.",
   "A standing go-ahead lets Claude carry on by itself at one step, always with a limit. For example: \"start the spec for the next card\", " \
   "with at most two cards between spec and live, or \"merge to staging when CI passes\", with at most three cards waiting for review."],
  ["Several people", "Any one of them can give the go.", "Any one of them can give the go-ahead."],
  ["The whole team", "The go counts once the team agrees in the thread.", "The go-ahead counts once the team agrees in the thread."],
  # "Get started" stays as the menu entry; the heading is checked on its own below.
  ["Get started, heading", nil, "Set up your loop. And ship."],
  ["What to type", "\"Set up the factory for my product.\"", "\"Set up Loop and Ship for my product.\""],
  ["Proof, heading", "This page went through the factory too", "This page was built the same way"],
  ["Proof, last line", "Not only pages: Jule built a whole app, Good Vibes to Go, with the factory in one afternoon.",
   "Jule built a whole app, Good Vibes to Go, with Loop and Ship in one afternoon."]
].freeze

RSpec.describe "152 - Landing page: natural English, without factory", story: "152" do
  before { visit "/" }

  # The page text with a line break read as a space, so "gives the go" at the end of a
  # line does not run into the next word.
  def text_of = Capybara.string(page.html.gsub(%r{<br\s*/?>}i, " ")).text(:all).gsub(/\s+/, " ")

  context "when someone reads the landing page" do
    it "never meets the word factory: not in the text, the title, the description or the source" do
      aggregate_failures do
        expect(text_of).not_to match(/factor(y|ies)/i)
        expect(page.title).not_to match(/factory/i)
        expect(page.html).not_to match(/factor(y|ies)/i)
      end
    end

    it "reads go-ahead where a person gives the go-ahead, never \"the go\" alone" do
      expect(text_of.scan(/\b(?:the|a|whose|standing) go\b(?!-ahead)/i)).to eq([])
    end

    REVISED_TEXTS.each do |where, today, proposed|
      it "#{where}: reads \"#{proposed}\"" do
        aggregate_failures do
          expect(text_of).to include(proposed)
          expect(text_of).not_to include(today) unless today.nil? || proposed.include?(today)
        end
      end
    end
  end

  context "when someone starts from the first screen" do
    it "finds the main button \"Set up your loop\" and the way to the code as \"View on GitHub\"" do
      within("[data-testid=hero]") do
        expect(page).to have_link("Set up your loop", exact: true, href: "#start")
        expect(page).to have_link("View on GitHub", exact: true, href: REPO_URL)
      end
    end

    it "sees the new intro in search results and link previews too" do
      expect(page.find("meta[name=description]", visible: :all)[:content]).to eq(NEW_INTRO)
    end
  end

  context "when someone reaches the last section" do
    it "reads \"Set up your loop. And ship.\" as its heading" do
      within("#start") { expect(page).to have_css("h2", exact_text: "Set up your loop. And ship.") }
    end
  end
end
