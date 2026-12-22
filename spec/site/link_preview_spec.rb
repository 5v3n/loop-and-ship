# Card 159: a link to loopandship.com shows a picture with the logo and one
# statement when it is shared in Teams, LinkedIn, Slack or a mail. Design draft G
# approved by Sven on 2026-12-18 16:49, version 1797608480-5a42 on the 150 canvas:
# wordmark, "Claude builds in your team's chat. Your approvals decide what
# ships.", the address and the mark; the preview text stays the page's own
# description.
#
# Checked from the page's tags and the picture file in site/, the way a link
# preview reads them. Whether a real app shows the picture is checked after the
# release (criterion 3), and how the picture looks against draft G in the
# acceptance.
#
# Card 257 (link preview picture follows the positioning, design draft N approved
# by Sven on 2026-12-22 11:14): the picture says the page's claim since 247, and
# its alternative text says it too.
RSpec.describe "159 - Landing page: link preview with a picture", story: "159" do
  site_url = "https://loopandship.com"
  statement = "Build at AI speed. Stay in control without the long waits." # 257

  def meta(key)
    tag = first("meta[property='#{key}'], meta[name='#{key}']", visible: :all, minimum: 0)
    tag && tag[:content]
  end

  # Width and height of a PNG from its header, without an image library.
  def png_size(path)
    bytes = File.binread(path, 24)
    return nil unless bytes.start_with?("\x89PNG\r\n\x1A\n".b)

    bytes[16, 8].unpack("NN")
  end

  {
    "landing page" => ["/", "/"],
    "style guide" => ["/styleguide", "/styleguide"]
  }.each do |name, (path, url_path)|
    context "when someone shares a link to the #{name}" do
      before { visit path }

      it "names a picture on loopandship.com that the site serves as a PNG of 1200 x 630" do
        image = meta("og:image")
        aggregate_failures do
          expect(image).to start_with("#{site_url}/"), "no og:image on loopandship.com: #{image.inspect}"
          if image&.start_with?("#{site_url}/")
            file = File.join(SITE, image.delete_prefix("#{site_url}/"))
            expect(File.file?(file)).to be(true), "site/ has no file for #{image}"
            expect(png_size(file)).to eq([1200, 630]) if File.file?(file)
            expect(File.size(file)).to be <= 300 * 1024, "the picture is over 300 KB" if File.file?(file)
          end
        end
      end

      it "tells the apps the picture's size, so it shows on the first share" do
        aggregate_failures do
          expect(meta("og:image:width")).to eq("1200")
          expect(meta("og:image:height")).to eq("630")
        end
      end

      it "describes the picture in words with the claim of draft N", story: "257" do
        expect(meta("og:image:alt")).to include("Loop and Ship").and include(statement)
      end

      it "gives its own address and asks for the large picture card" do
        aggregate_failures do
          expect(meta("og:url")).to eq("#{site_url}#{url_path}")
          expect(meta("twitter:card")).to eq("summary_large_image")
        end
      end

      # Teams builds its card from Open Graph alone and showed none without
      # og:title (Sven, 2026-12-18 21:50); iMessage fell back to <title>.
      it "sends the page's own title and description as Open Graph, which Teams needs for its card" do
        own_description = meta("description")
        aggregate_failures do
          expect(own_description).not_to be_nil
          expect(meta("og:title")).to eq(page.title)
          expect(meta("og:description")).to eq(own_description)
          [meta("twitter:description")].compact.each do |text|
            expect(text).to eq(own_description), "the preview text differs from the page's description"
          end
          [meta("twitter:title")].compact.each do |text|
            expect(text).to eq(page.title), "the preview title differs from the page's title"
          end
        end
      end

      it "says it is a website named Loop and Ship" do
        aggregate_failures do
          expect(meta("og:type")).to eq("website")
          expect(meta("og:site_name")).to eq("Loop and Ship")
        end
      end
    end
  end
end
