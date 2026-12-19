# Card 166: wherever the hero is one column, the loop from 105 (the loop in the
# hero) sits centered under the intro instead of hugging the left edge. Bug from
# 105; no design draft, only the position changes (refinement, 2026-12-18).
#
# Measured in headless Chrome (browser: true), because where the hero turns into
# one column is decided by its flex layout, not by a fixed breakpoint.
# Card 193 (design draft 3): the intro and the loop share the row under the
# headline, so the loop sits beside the intro on wide screens and under it in one
# column; the example thread moved out of the hero.
RSpec.describe "166 - Landing page: the loop centered on phones", story: "166", browser: true do
  # Left and right edges in pixels of the hero's text column, the loop figure and
  # its three parts (the drawing shown at this width, the legend, the caption).
  MEASURE = <<~JS.freeze
    (() => {
      const box = (el) => { const r = el.getBoundingClientRect(); return { left: r.left, right: r.right, top: r.top, bottom: r.bottom }; };
      const q = (s) => document.querySelector(s);
      const figure = q("[data-testid=hero] figure[data-testid=loop]");
      const drawing = [...figure.querySelectorAll("svg")].find((svg) => svg.getBoundingClientRect().width > 0);
      return {
        column: box(q("[data-testid=hero] .hero-text")),
        figure: box(figure),
        drawing: box(drawing),
        legend: box(figure.querySelector("[data-testid=legend]").firstElementChild),
        caption: box(figure.querySelector("figcaption")),
        caption_align: getComputedStyle(figure.querySelector("figcaption")).textAlign,
        scroll_width: document.documentElement.scrollWidth,
        window_width: window.innerWidth
      };
    })()
  JS

  def measure = browser.driver.evaluate_script(MEASURE)
  def middle(box) = (box["left"] + box["right"]) / 2.0

  ONE_COLUMN = {
    "a phone held upright" => [390, 844],
    "a tablet held upright" => [768, 1024],
    "a phone turned sideways" => [844, 390],
    "a tablet turned sideways" => [1024, 768]
  }.freeze

  ONE_COLUMN.each do |device, (width, height)|
    context "when someone opens the page on #{device} (#{width} px wide)" do
      it "sees the loop with its legend and caption centered under the intro, the text inside still left-aligned" do
        open_page_at(width, height)
        m = measure
        aggregate_failures do
          expect(m["figure"]["top"]).to be >= m["column"]["bottom"], "the hero is not one column at #{width} px"
          expect(middle(m["figure"])).to be_within(1).of(middle(m["column"])), "the loop is not centered in the column"
          expect(m["drawing"]["left"]).to be_within(1).of(m["figure"]["left"]), "the drawing does not start where the figure starts"
          expect(m["legend"]["left"]).to be_within(1).of(m["figure"]["left"]), "the legend does not start where the figure starts"
          expect(m["caption"]["left"]).to be_within(1).of(m["figure"]["left"]), "the caption does not start where the figure starts"
          expect(m["caption_align"]).to eq("start").or eq("left")
        end
      end

      it "can not scroll the page sideways" do
        open_page_at(width, height)
        m = measure
        expect(m["scroll_width"]).to be <= m["window_width"]
      end
    end
  end

  {
    "a laptop" => [1280, 800],
    "a large screen" => [1440, 900]
  }.each do |device, (width, height)|
    context "when someone opens the page on #{device} (#{width} px wide, two columns)" do
      it "sees the loop beside the intro, as in design draft 3 (card 193)" do
        open_page_at(width, height)
        m = measure
        aggregate_failures do
          expect(m["figure"]["top"]).to be < m["column"]["bottom"], "the hero is not two columns at #{width} px"
          expect(m["figure"]["left"]).to be >= m["column"]["right"]
        end
      end
    end
  end
end
