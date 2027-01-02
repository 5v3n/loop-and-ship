# Card 280: search engines learn from two small files which pages they may list
# (sitemap.xml) and that everyone may read the site (robots.txt).
#
# A page that asks search engines not to list it carries <meta name="robots"
# content="noindex">. The sitemap has to name all the others, so a new page without
# noindex turns this spec red until it is in the sitemap.
#
# What it does not check: whether Google or an AI assistant reads the files, and when
# the pages show up in a search (284, Search Console).
require "nokogiri"

module Card280
  ADDRESS = "https://loopandship.com"
  SITEMAP_NAMESPACE = "http://www.sitemaps.org/schemas/sitemap/0.9"

  module_function

  # Every page in site/ with the address visitors see: no ".html", and "/" for index.html.
  def pages
    Dir.glob("**/*.html", base: SITE).to_h do |file|
      ["#{ADDRESS}/#{file.delete_suffix(".html").sub(/(\A|\/)index\z/, '\1')}", Nokogiri::HTML(File.read(File.join(SITE, file), encoding: "UTF-8"))]
    end
  end

  def asks_not_to_be_listed?(page)
    page.css("meta[name=robots]").any? { |meta| meta["content"].to_s.downcase.include?("noindex") }
  end

  def may_be_listed = pages.reject { |_, page| asks_not_to_be_listed?(page) }.keys

  # robots.txt as [field, value] pairs, without comments and empty lines.
  def rules(text)
    text.lines.map { |line| line.sub(/#.*/, "").strip }.reject(&:empty?)
        .map { |line| line.split(":", 2).map(&:strip) }.map { |field, value| [field.downcase, value.to_s] }
  end
end

RSpec.describe "280 - Sitemap and robots.txt for the landing page", story: "280" do
  context "when a search engine asks for the sitemap" do
    before { visit "/sitemap.xml" }

    let(:sitemap) { Nokogiri::XML(page.driver.response.body) }
    let(:addresses) { sitemap.xpath("/s:urlset/s:url/s:loc", "s" => Card280::SITEMAP_NAMESPACE).map { |loc| loc.text.strip } }

    it "gets a sitemap in the format all search engines read" do
      aggregate_failures do
        expect(page.status_code).to eq(200)
        expect(sitemap.errors).to eq([])
        expect(sitemap.root&.name).to eq("urlset")
        expect(sitemap.root&.namespace&.href).to eq(Card280::SITEMAP_NAMESPACE)
      end
    end

    it "finds the home page and the style guide" do
      expect(addresses).to include("https://loopandship.com/", "https://loopandship.com/styleguide")
    end

    it "does not find the privacy page or the legal notice" do
      aggregate_failures do
        expect(addresses).not_to be_empty
        expect(addresses.grep(/privacy|legal/)).to eq([])
      end
    end

    it "finds every page that may be listed, each once, and no other" do
      expect(addresses).to match_array(Card280.may_be_listed)
    end

    it "reaches a page under every address" do
      aggregate_failures do
        expect(addresses).not_to be_empty
        addresses.each do |address|
          visit address.delete_prefix(Card280::ADDRESS)
          expect(page.status_code).to eq(200), "#{address} leads nowhere"
        end
      end
    end
  end

  context "when a search engine or an AI assistant asks what it may read" do
    before { visit "/robots.txt" }

    let(:rules) { Card280.rules(page.driver.response.body) }

    it "may read everything, whoever it is" do
      aggregate_failures do
        expect(page.status_code).to eq(200)
        expect(rules.assoc("user-agent")).to eq(["user-agent", "*"])
        expect(rules.select { |field, value| field == "disallow" && !value.empty? }).to eq([])
      end
    end

    it "is shown the way to the sitemap" do
      expect(rules).to include(["sitemap", "https://loopandship.com/sitemap.xml"])
    end
  end
end
