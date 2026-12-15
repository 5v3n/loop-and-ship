RSpec.describe "69 - DPF landing page on GitHub Pages", story: "69" do
  before { visit "/" }

  context "when someone opens the page" do
    it "says what the factory is on the first screen, with the way to start and to the repository" do
      within("[data-testid=hero]") do
        expect(page).to have_css("h1", exact_text: "Multiplayer AI for your product team")
        expect(page).to have_text(
          "Loop and Ship (formerly Digital Product Factory) puts Claude into your team's chat: you talk in the thread, " \
          "Claude does every step, and your approvals decide what gets built and what goes live."
        )
        expect(page).to have_link("Set up the factory", href: "#start")
        expect(page).to have_link("Open the repository", href: REPO_URL)
      end
    end

    it "shows a card's thread from refinement to live, with the three moments people decide" do
      within("[data-testid=example-thread]") do
        gates = all("[data-testid=gate]").map(&:text)
        expect(gates.size).to eq(3)
        expect(gates[0]).to include("Can we turn this thread into a story?")
        expect(gates[1]).to include("Spec looks good, go build it.")
        expect(gates[2]).to include("We all approve what we tested, ship it!")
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
      expect(page).to have_css("h2", exact_text: "Whose go counts is a setting")
      expect(page).to have_text("docs/factory.md")
    end
  end

  context "when someone wants to start" do
    it "shows the install for an organization, an own account and Claude Code, then how to set up a product" do
      within("#start") do
        expect(all("h3").map(&:text)).to eq(
          ["Your organization on claude.ai", "Your own claude.ai account", "Claude Code"]
        )
        expect(page).to have_text("/plugin marketplace add 5v3n/loop-and-ship")
        expect(page).to have_text("/plugin install digital-product-factory@digital-product-factory")
        expect(page).to have_text('"Set up the factory for my product."')
      end
    end
  end

  context "when someone wants proof" do
    it "links to this page's own card" do
      expect(page).to have_link("Read card 69 on GitHub", href: "#{REPO_URL}/issues/69")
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
