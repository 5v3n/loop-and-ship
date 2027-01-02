RSpec.describe "75 - Landing page: consistency fixes and smoke test (fake door, PostHog)", story: "75" do
  before { visit "/" }

  context "when someone reads the example thread" do
    it "runs in one afternoon, in one time format, with the status the factory sets when the spec is posted" do
      within("[data-testid=example-thread]") do
        times = all(".time").map(&:text)
        expect(times.first).to eq("13:12")
        expect(times.last).to eq("17:09")
        expect(times).to all(match(/\A\d{2}:\d{2}\z/))
        expect(page).to have_text("Ready for Spec Review")
        expect(page).not_to have_text("In Spec Review")
      end
      expect(page).to have_css("figcaption", text: "Claude posts for whoever asked it.") # card 212
    end
  end

  context "when someone wants to know how a card moves" do
    it "names three moments people decide" do
      expect(page).to have_css("figcaption", text: "The team decides three times in the thread") # card 212
    end

    it "shows each decision in the step after Claude asks for it, in the words of the README diagram" do
      decisions = all("#how .steps > li").map { |step| step.first("[data-testid=decision]", minimum: 0)&.text }
      expect(decisions.size).to eq(5)
      expect(decisions[0]).to include("Turn this group chat into a story")
      expect(decisions[1]).to be_nil
      expect(decisions[2]).to include("Spec looks good, go build it")
      expect(decisions[3]).to be_nil
      expect(decisions[4]).to include("We've all tested it and it works. Ship it!") # card 152
      expect(page).not_to have_text("Clicked through it")
    end

    it "shows the policies of the README diagram in the steps where Claude carries on alone" do
      policies = all("#how .steps > li").map { |step| step.first("[data-testid=policy]", minimum: 0)&.text }
      expect(policies[1]).to include("Next card; limit: 2 between spec and live") # card 212
      expect(policies[3]).to include("CI passes; limit: 3 waiting on staging") # card 212
      expect([policies[0], policies[2], policies[4]]).to eq([nil, nil, nil])
    end
  end

  context "when someone checks where it works" do
    # card 289: Teams has been tried end to end (279, version 1.3.0), so the page names it; before, the
    # word was kept off the page.
    it "names only the chats the factory has been tried in" do
      within("[data-testid=hero]") do
        expect(page).to have_text("Slack and Microsoft Teams threads")
        expect(page).to have_text("GitHub and GitLab ticket comments") # card 302: "GitHub issues" before; GitLab tried end to end (218)
      end
    end
  end

  context "when someone asks who decides" do
    it "gives the standing go for the next spec as an example, with its limit" do
      # card 193 (design draft 3): lever 1 names the routine go-aheads, each with a limit
      expect(page).to have_text("Some decisions repeat: start the next card")
      expect(page).to have_text("Routine go-aheads become rules, each with a limit") # card 247: the limit is in the heading
    end
  end

  context "when someone wants proof" do
    it "names a second product built with the factory" do
      within(".proof") { expect(page).to have_text("Good Vibes to Go, a small app now used in client workshops") } # card 193
    end
  end

  # Card 206 (launch switch): the repository is public, so the fake door of the
  # smoke test is gone: its three examples (every repository link a coming-soon
  # link, the coming-soon note, the "Coming soon" line in the install section)
  # left with it; spec/site/launch_switch_spec.rb says what the links do now.
  context "when the page counts what visitors do" do
    it "counts the clicks with PostHog in the EU, without cookies, from its own folder" do
      script = File.read(File.join(SITE, "counting.js"))
      expect(script).to include("https://eu.i.posthog.com")
      expect(script).to include("cookieless_mode: 'always'")
      expect(page).to have_css("script[src='counting.js']", visible: :all)
    end
  end

  context "when someone reads the privacy notice" do
    it "names PostHog and cookieless" do
      visit "/privacy.html"
      expect(page).to have_text("PostHog")
      expect(page).to have_text("cookieless")
    end
  end
end
