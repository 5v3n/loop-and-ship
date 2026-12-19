RSpec.describe "69 - Landing page on GitHub Pages", story: "69" do
  before { visit "/" }

  context "when someone opens the page" do
    it "says what the factory is on the first screen, with the way to start and to the repository" do
      within("[data-testid=hero]") do
        # card 193 (design draft 3): the new headline; the old one is the line above it
        expect(page).to have_css("h1", exact_text: "Claude builds a card in minutes. Loop and Ship cuts the hours it waits for your team.")
        expect(page).to have_text(
          "Loop and Ship brings Claude into your team's chat: you decide in the thread, " \
          "routine go-aheads follow rules you set, and tests written first guard the quality." # card 193
        )
        expect(page).to have_link("Set up your loop", href: "#start") # card 152
        expect(page).to have_link("View on GitHub", href: REPO_URL) # card 152
      end
    end

    it "shows a card's thread from refinement to live, with the three moments people decide" do
      within("[data-testid=example-thread]") do
        gates = all("[data-testid=gate]").map(&:text)
        expect(gates.size).to eq(3)
        expect(gates[0]).to include("Can we turn this thread into a story?")
        expect(gates[1]).to include("Spec looks good, go build it.")
        expect(gates[2]).to include("We've all tested it and it works. Ship it!") # card 152
        expect(page).to have_text("Live since 17:09.")
      end
    end
  end

  context "when someone wants to know how a card moves" do
    it "lists the five steps from thread to live, in order" do
      steps = all("#how [data-testid=step-name]").map(&:text)
      expect(steps).to eq(["1 Refine", "2 Spec", "3 Build", "4 Staging", "5 Live"])
    end
  end

  context "when someone asks who decides" do
    it "says that whose go counts is a setting" do
      expect(page).to have_css("h3", exact_text: "You set whose go-ahead counts") # card 152; under lever 1 since card 193
      expect(page).to have_text("docs/loop-and-ship.md")
    end
  end

  context "when someone wants to start" do
    # Card 207: five ways, each folded up (design draft 3, 2026-12-19); the commands sit in closed ways.
    it "shows the five ways to install and how to set up a product" do
      within("#start") do
        expect(all("[data-testid=way-name]", visible: :all).map { |n| n.text(:all) }).to eq(
          ["Your own claude.ai account", "Your team or organization on claude.ai", "Claude Code", "Any other agent", "Without a marketplace"]
        )
        expect(page).to have_text(:all, "/plugin marketplace add 5v3n/loop-and-ship")
        expect(page).to have_text(:all, "/plugin install loop-and-ship@loop-and-ship")
        expect(page).to have_text('"Set up Loop and Ship for my product."') # card 152
      end
    end
  end

  context "when someone wants proof" do
    # Card 164: the proof is card 105 (the loop in the hero) since 2026-12-18.
    it "links to the card that shows how this page was built" do
      expect(page).to have_link("Read card 105 on GitHub", href: "#{REPO_URL}/issues/105")
    end
  end

  context "when the page loads its files" do
    it "loads every file from its own folder, so it works under the github.io path and calls no other host" do
      files = all("link[href], script[src], img[src], source[src]", visible: :all).map { |el| el[:href] || el[:src] }
      expect(files).not_to be_empty
      expect(files.grep(%r{\A(/|[a-z][a-z0-9+.-]*:)}i)).to eq([])
    end
  end
end
