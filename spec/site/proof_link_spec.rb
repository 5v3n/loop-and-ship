# Card 164: the proof link on the landing page leads to card 105 (the loop in the
# hero), the card Sven wants to show, instead of card 69. Its click id,
# proof-card, carries no number; since 206 (launch switch) the click is counted
# as repository_link_click, and spec/site/launch_switch_spec.rb checks the id.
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
end
