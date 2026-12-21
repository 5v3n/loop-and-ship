# Card 234: the README tells the same story as the landing page. It opens with
# the landing page's hero sentence, lead and loop picture, and its own prose no
# longer says "factory"; the section on switching from the old plugin keeps the
# old names it explains.
require "cgi"

README_234 = File.join(ROOT, "README.md")
LANDING_234 = File.join(ROOT, "site/index.html")
LOOP_SVG_234 = File.join(ROOT, "docs/loop.svg")

# Text of the first element matching the pattern on the landing page, without tags.
def landing_text_234(pattern)
  html = File.read(LANDING_234, encoding: "UTF-8")[pattern, 1].to_s
  CGI.unescapeHTML(html.gsub(/<[^>]+>/, "")).gsub(/\s+/, " ").strip
end

RSpec.describe "README matches the landing page", story: "234" do
  let(:readme) { File.read(README_234, encoding: "UTF-8") }
  let(:top) { readme[/\A.*?(?=^## )/m] }

  it "opens with the landing page's hero sentence and lead" do
    hero = landing_text_234(%r{<h1>(.*?)</h1>}m)
    lead = landing_text_234(%r{<p class="lead">(.*?)</p>}m)

    aggregate_failures do
      expect(hero).to start_with("Build at AI speed.") # card 247: the hero of design version 1797870004-d528
      expect(top).to include(hero)
      expect(top).to include(lead)
    end
  end

  it "shows the loop picture of the hero, with the same step names" do
    steps = File.read(LANDING_234, encoding: "UTF-8")[/<svg class="loop-wide".*?<\/svg>/m].scan(/<text[^>]*>([^<]+)<\/text>/).flatten

    aggregate_failures do
      expect(top).to match(/!\[[^\]]+\]\(docs\/loop\.svg\)/)
      expect(File).to exist(LOOP_SVG_234)
      picture = File.exist?(LOOP_SVG_234) ? File.read(LOOP_SVG_234, encoding: "UTF-8") : ""
      expect(picture.scan(/<text[^>]*>([^<]+)<\/text>/).flatten).to eq(steps)
    end
  end

  it "says factory only where it explains the old plugin" do
    inside = false
    lines = readme.lines.each_with_index.reject do |line, _|
      inside = line.start_with?("## Switch from the old plugin") if line.start_with?("## ")
      inside
    end

    expect(lines.select { |line, _| line.match?(/factory/i) }.map { |line, i| "#{i + 1}: #{line.strip[0, 80]}" }).to eq([])
  end

  it "has a heading for every entry of its table of contents" do
    anchors = readme.scan(/^#+ (.+)$/).flatten.map do |heading|
      heading.downcase.gsub(/[^a-z0-9 \-]/, "").tr(" ", "-")
    end
    entries = readme[/^## Contents\n(.*?)(?=^## )/m, 1].scan(/\]\(#([^)]+)\)/).flatten

    expect(entries - anchors).to eq([])
  end
end
