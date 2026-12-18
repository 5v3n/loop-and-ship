# Card 164: the proof link on the landing page leads to card 105 (the loop in the
# hero), the card Sven wants to show, instead of card 69. Its click id carries no
# number, so it survives the next change; the launch dashboard (158) counts every
# coming_soon_click without reading the id, so it needs no change.
RSpec.describe "164 - Landing page: proof link to card 105", story: "164" do
  before { visit "/" }

  context "when a visitor reads \"This page was built the same way\"" do
    it "finds a link to card 105 on GitHub" do
      within(".proof") do
        expect(page).to have_link("Read card 105 on GitHub", href: "#{REPO_URL}/issues/105")
      end
    end

    it "is no longer pointed to card 69 anywhere on the page" do
      aggregate_failures do
        expect(page).to have_no_css("a[href='#{REPO_URL}/issues/69']")
        expect(page.text).not_to match(/\bcard 69\b/i)
      end
    end
  end

  context "when someone clicks the proof link" do
    it "counts the click as proof-card, without a card number" do
      expect(find(".proof a[href*='/issues/']")["data-coming-soon"]).to eq("proof-card")
    end
  end
end
