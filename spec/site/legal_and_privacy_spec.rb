RSpec.describe "76 - Landing page: imprint and privacy notice", story: "76" do
  context "when someone looks for who runs the page" do
    it "links to the legal notice and the privacy notice from the landing page" do
      visit "/"
      within("footer") do
        expect(page).to have_link("Legal notice", href: "legal.html")
        expect(page).to have_link("Privacy", href: "privacy.html")
      end
    end

    it "names the provider with address, e-mail and VAT ID, in English and in German" do
      visit "/legal.html"
      expect(page).to have_css("h1", exact_text: "Legal notice")
      expect(page).to have_text("Sven Kräuter")
      expect(page).to have_text("Mariendorfer Weg 35")
      expect(page).to have_text("12051 Berlin")
      expect(page).to have_link("hello@loopandship.com", href: "mailto:hello@loopandship.com")
      expect(page).to have_text("DE282642279")
      expect(page).to have_css("h2", exact_text: "Impressum")
    end
  end

  context "when someone wants to know what happens with their data" do
    it "names GitHub Pages as the host and who to contact" do
      visit "/privacy.html"
      expect(page).to have_css("h1", exact_text: "Privacy")
      expect(page).to have_text("GitHub Pages")
      expect(page).to have_link("hello@loopandship.com", href: "mailto:hello@loopandship.com")
    end
  end

  context "when one of the two pages loads" do
    %w[/legal.html /privacy.html].each do |path|
      it "#{path} uses the landing page's look, loads only its own files and links back" do
        visit path
        expect(page).to have_css("link[rel=stylesheet][href='style.css']", visible: :all)
        files = all("link[href], script[src], img[src], source[src]", visible: :all).map { |el| el[:href] || el[:src] }
        expect(files.grep(%r{\A(/|[a-z][a-z0-9+.-]*:)}i)).to eq([])
        expect(page).to have_link(href: "index.html")
        within("footer") do
          expect(page).to have_link("Legal notice", href: "legal.html")
          expect(page).to have_link("Privacy", href: "privacy.html")
        end
      end
    end
  end
end
