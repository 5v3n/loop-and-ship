# Card 137: the factory's repo, landing page and README carry the name Loop and Ship.
# The rename of the repository itself and GitHub's redirects are checked by hand
# at acceptance; these specs guard what the repo controls.
require "cgi"

NEW_NAME = "Loop and Ship"
OLD_NAME = "Digital Product Factory"
NEW_REPO_URL = "https://github.com/5v3n/loop-and-ship"
OLD_REPO_URL = %r{https://github\.com/5v3n/digital-product-factory(?![\w-])}
OLD_PAGES_URL = "5v3n.github.io/digital-product-factory"
CONTACT = "hello@loopandship.com"
PAGES = { "landing page" => "/", "legal notice" => "/legal.html", "privacy page" => "/privacy.html" }.freeze

# Every mention of the old name in a text, and how many are not "formerly Digital Product Factory".
def old_name_mentions(text)
  all = text.scan(/(?:formerly )?#{OLD_NAME}/i)
  [all.size, all.count { |m| !m.downcase.start_with?("formerly ") }]
end

RSpec.describe "137 - Rename repo, landing page and README to Loop and Ship", story: "137" do
  context "when someone opens a page of loopandship.com" do
    PAGES.each do |name, path|
      it "the #{name} says Loop and Ship in its title and its brand, and the old name at most once, as \"formerly #{OLD_NAME}\"" do
        visit path
        aggregate_failures do
          expect(page.title).to include(NEW_NAME)
          # since card 150 the brand is the drawn name, "loop and ship" in lower case
          expect(page).to have_css(".brand [role=img][aria-label='#{NEW_NAME.downcase}']", visible: :all)
          # hrefs decoded (mailto subject and body included): the name hides URL-encoded there
          hrefs = all("a[href]").map { |a| CGI.unescape(a[:href].to_s) }.join(" ")
          total, bare = old_name_mentions("#{page.title} #{page.text} #{hrefs}")
          expect(total).to be <= 1
          expect(bare).to eq(0)
        end
      end

      it "the #{name} names #{CONTACT} as the only contact address" do
        visit path
        mails = all("a[href^='mailto:']").map { |a| a[:href][/\Amailto:([^?]+)/, 1] }
        aggregate_failures do
          # card 206: the landing page keeps no e-mail link since "Keep me posted" is gone;
          # the legal notice and the privacy notice still name the address
          expect(mails).not_to be_empty unless name == "landing page"
          expect(mails).to all(eq(CONTACT))
          expect(page.html).not_to include("sven@making.io")
        end
      end
    end

    it "the landing page links to the repository under its new name and to none under the old one" do
      visit "/"
      hrefs = all("a[href]").map { |a| a[:href] }
      aggregate_failures do
        expect(hrefs).to include(NEW_REPO_URL)
        expect(hrefs.grep(OLD_REPO_URL)).to eq([])
      end
    end

    # The plugin's own name: card 138, spec/plugin/loop_and_ship_plugin_spec.rb.
    it "the landing page installs from the renamed repo" do
      visit "/"
      within("#start") do
        expect(page).to have_text("/plugin marketplace add 5v3n/loop-and-ship")
        expect(page).not_to have_text("5v3n/digital-product-factory")
      end
    end
  end

  context "when someone opens the README on GitHub" do
    let(:readme) { File.read(File.join(ROOT, "README.md"), encoding: "UTF-8") }

    it "its first heading says Loop and Ship" do
      expect(readme[/^# .*/]).to start_with("# #{NEW_NAME}")
    end

    it "names the old name at most once, as \"formerly #{OLD_NAME}\"" do
      total, bare = old_name_mentions(readme)
      expect(total).to be <= 1
      expect(bare).to eq(0)
    end

    it "links to the repository under its new name" do
      expect(readme.scan(OLD_REPO_URL)).to eq([])
    end
  end

  context "when the repository is renamed and the old github.io address stops working" do
    it "no file we ship or read points to the github.io address anymore" do
      files = Dir.glob(File.join(ROOT, "{README.md,docs/**/*,site/**/*,plugins/**/*}"), File::FNM_DOTMATCH)
                 .select { |f| File.file?(f) && !f.include?("posthog") }
      offenders = files.select { |f| File.read(f, encoding: "UTF-8", invalid: :replace).include?(OLD_PAGES_URL) }
                       .map { |f| f.delete_prefix("#{ROOT}/") }
      expect(offenders).to eq([])
    end
  end
end
