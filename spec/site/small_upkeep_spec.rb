# Card 256: small upkeep of the landing page. Headings do not leave one word alone on
# their last line, the first chart's title keeps its number with its words, and the
# style guide shows the two controls the install ways have had since 261. That the
# sentence on confirming is gone is part of install_next_step_spec (261) and below.
#
# What it does not check: how a heading reads where it breaks, and browsers that do not
# know text-wrap: pretty; they break as before.
module Card256
  WIDTHS = { "a desktop" => [1280, 900], "a phone" => [375, 812] }.freeze
  CONFIRM = /asks you to confirm/i

  # The lines of every element that matches, as the browser breaks them.
  LINES = <<~JS
    (function (selector) {
      return Array.from(document.querySelectorAll(selector)).map(function (el) {
        var walker = document.createTreeWalker(el, NodeFilter.SHOW_TEXT), lines = [], last = null, node, word;
        while ((node = walker.nextNode())) {
          var words = /\\S+/g;
          while ((word = words.exec(node.data))) {
            var range = document.createRange();
            range.setStart(node, word.index);
            range.setEnd(node, word.index + word[0].length);
            var bottom = range.getBoundingClientRect().bottom;
            if (last === null || Math.abs(bottom - last) > 6) { lines.push([]); last = bottom; }
            lines[lines.length - 1].push(word[0]);
          }
        }
        return lines.map(function (line) { return line.join(' '); });
      });
    })
  JS

  module_function

  def text(name) = File.read(File.join(ROOT, name), encoding: "UTF-8")
end

RSpec.describe "256 - Landing page: small upkeep, collected", story: "256" do
  def lines_of(selector) = browser.evaluate_script("#{Card256::LINES.strip}(#{selector.to_json})")

  Card256::WIDTHS.each do |device, (width, height)|
    context "when a visitor reads the page on #{device}", browser: true do
      before { open_page_at(width, height) }

      it "finds no section heading with one word alone on its last line" do
        headings = lines_of("h2")
        alone = headings.select { |lines| lines.size > 1 && !lines.last.include?(" ") }
        aggregate_failures do
          expect(headings.size).to be > 5
          expect(alone.map { |lines| lines.join(" / ") }).to eq([])
        end
      end

      it "finds the number in the first chart's title together with its words" do
        title = lines_of("[data-testid=anthropic-example] .ex-title").first
        expect(title.last).to end_with("7 of them for a review"), title.join(" / ")
      end
    end
  end

  context "when someone looks up a control in the style guide" do
    before { visit "/styleguide" }

    # Title => words of each caption; the driver reads no space where the line breaks.
    let(:captions) { all(".sg-caption").to_h { |el| [el.find("b").text, el.text.delete_prefix(el.find("b").text).strip] } }

    it "finds the outlined button and the Copy control, before and after the click, and where they belong" do
      aggregate_failures do
        expect(page).to have_css(".way-body a.go", text: "Open Plugins on claude.ai")
        expect(all(".way-body .copy button").map(&:text)).to eq(%w[Copy Copied])
        expect(captions["Outlined button"]).to eq("Only inside an open install way, for a step that leads to another page.")
        expect(captions["Copy"]).to eq("A value and its control, on one line. Only inside an open install way.")
        expect(captions["Copied"]).to eq("For two seconds after the click.")
        expect(page).not_to have_text("no outlined button")
      end
    end
  end

  context "when someone installs Loop and Ship" do
    %w[site/index.html README.md docs/install-walkthrough.md].each do |name|
      it "reads no sentence about confirming in #{name}" do
        expect(Card256.text(name)).not_to match(Card256::CONFIRM)
      end
    end
  end
end
