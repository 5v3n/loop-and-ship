REPO_LINKS = 'a[href^="https://github.com/5v3n/loop-and-ship"]' # card 137
KEEP_POSTED = %r{\Amailto:hello@loopandship\.com\?subject=Keep%20me%20posted%3A%20Loop%20and%20Ship&body=Hi%20Sven%2C%20} # card 137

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
      expect(page).to have_css("figcaption", text: "Claude's steps take minutes") # card 193
    end
  end

  context "when someone wants to know how a card moves" do
    it "names three moments people decide" do
      expect(page).to have_css("figcaption", text: "the hours in between are people deciding, three times") # card 193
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
      expect(policies[1]).to include("Next card, at most 2 between spec and live") # card 152
      expect(policies[3]).to include("CI passes, at most 3 waiting on staging") # card 152
      expect([policies[0], policies[2], policies[4]]).to eq([nil, nil, nil])
    end
  end

  context "when someone checks where it works" do
    it "names only the chats the factory has been tried in" do
      within("[data-testid=hero]") do
        expect(page).not_to have_text("Teams")
        expect(page).to have_text("GitHub issues")
      end
    end
  end

  context "when someone asks who decides" do
    it "gives the standing go for the next spec as an example, with its limit" do
      # card 193 (design draft 3): lever 1 names the routine go-aheads, each with a limit
      expect(page).to have_text("Some decisions repeat: start the next card")
      expect(page).to have_text("Each one has a limit")
    end
  end

  context "when someone wants proof" do
    it "names a second product built with the factory" do
      within(".proof") { expect(page).to have_text("Good Vibes to Go, a small app now used in client workshops") } # card 193
    end
  end

  context "while the repository is private (smoke test)" do
    it "turns every link into the repository into a coming-soon link" do
      links = all(REPO_LINKS)
      expect(links).not_to be_empty
      expect(links.reject { |a| a["data-coming-soon"] }.map(&:text)).to eq([])
    end

    it "has a coming-soon note with a way to be told when it opens, as a ready-to-send mail" do
      note = find("[data-testid=coming-soon]", visible: :all)
      expect(note.text(:all)).to include("Coming soon")
      link = note.find_link("Keep me posted", visible: :all)
      expect(link[:href]).to match(KEEP_POSTED)
    end

    it "tells people in the install section that the marketplace opens with the repository" do
      within("#start") do
        expect(page).to have_text("Coming soon")
        expect(find_link("Keep me posted")[:href]).to match(KEEP_POSTED)
      end
    end

    it "counts the clicks with PostHog in the EU, without cookies, from its own folder" do
      script = File.read(File.join(SITE, "coming-soon.js"))
      expect(script).to include("https://eu.i.posthog.com")
      expect(script).to include("cookieless_mode: 'always'")
      expect(script).to include("coming_soon_click")
      expect(script).to include("keep_me_posted_click")
      expect(page).to have_css("script[src='coming-soon.js']", visible: :all)
    end
  end

  context "when someone reads the privacy notice" do
    it "names PostHog, cookieless, and the mail link" do
      visit "/privacy.html"
      expect(page).to have_text("PostHog")
      expect(page).to have_text("cookieless")
      expect(page).to have_text("Keep me posted")
    end
  end
end
