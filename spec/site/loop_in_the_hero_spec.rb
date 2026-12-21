# Card 105: the hero shows how Loop and Ship works as one figure, build, measure,
# learn, drawn as the two loops of the mark, with the steps of "How a card moves"
# on them. The drawings in spec/fixtures/files/105 are copied from the approved
# design draft 11, version 1797530446-2931, artboards "105 - Draft 11: two arrows
# per crossing line" (desktop and phone): draft 9 (version 1797528586-5c7c) with
# two arrows instead of three on Refine to Spec and on Staging to Live.
# https://claude.ai/artifact/3sDkU6A8m7ppRmuHvqBwW6
#
# The page is read without a browser: the specs check the drawing, its words and
# which drawing the stylesheet shows at which width. How it looks on a real screen
# is checked by eye at acceptance.
require "nokogiri"

module LoopFigure
  FIXTURES = File.join(ROOT, "spec/fixtures/files/105")
  GREEN = "#0A7F45"
  # Where the two lines cross, in each drawing's own coordinates (from the draft).
  CROSSING = { "wide" => [241.42, 0.0], "tall" => [0.0, -241.42] }.freeze
  PHONE = "(max-width: 600px)"

  module_function

  def fixture(name) = Nokogiri::XML(File.read(File.join(FIXTURES, "#{name}.svg"))).remove_namespaces!.at("svg")

  # An HTML page spells the attribute "viewbox", an SVG file "viewBox".
  def view_box(svg) = (svg["viewBox"] || svg["viewbox"]).to_s.split.map(&:to_f)

  # What a drawing draws: every line, arrowhead, box and word with its attributes,
  # without the names and test ids the page adds for itself.
  def marks(svg)
    svg.css("path, rect, text, circle").map do |node|
      attrs = node.attributes.to_h { |k, v| [k.downcase, v.value.split.join(" ")] }
                  .reject { |k, _| k == "class" || k.start_with?("data-", "aria-") }
      [node.name, attrs.sort, node.name == "text" ? node.text.strip : nil]
    end.sort_by(&:inspect)
  end

  def center(rect) = [rect["x"].to_f + rect["width"].to_f / 2, rect["y"].to_f + rect["height"].to_f / 2]

  def boxes(svg)
    svg.css("[data-testid=loop-step]").to_h { |step| [step.at("text").text.strip, center(step.at("rect"))] }
  end

  def text_at(svg, word)
    node = svg.css("text").find { |t| t.text.strip == word }
    node && [node["x"].to_f, node["y"].to_f]
  end

  # The stylesheet's rules as [media condition or nil, selector, {property => value}].
  def rules(text = File.read(File.join(SITE, "style.css")).gsub(%r{/\*.*?\*/}m, ""), media = nil)
    out = []
    while (open = text.index("{"))
      head = text[0...open].strip
      depth = 0
      close = (open...text.size).find { |i| (depth += { "{" => 1, "}" => -1 }.fetch(text[i], 0)).zero? }
      body = text[(open + 1)...close]
      if head.start_with?("@media") then out.concat(rules(body, head.delete_prefix("@media").strip))
      elsif !head.start_with?("@")
        out << [media, head, body.split(";").filter_map { |d| d.split(":", 2).map(&:strip) if d.include?(":") }.to_h]
      end
      text = text[(close + 1)..]
    end
    out
  end

  # Whether the stylesheet shows a drawing: on a desktop the rules outside any
  # @media, on a phone those plus the ones for the phone width.
  def shown?(doc, svg, phone:)
    display = nil
    rules.each do |media, selector, decls|
      next unless decls.key?("display")
      next unless media.nil? || (phone && media == PHONE)
      next unless selector.split(",").any? { |s| doc.css(s.gsub(/::?[\w-]+(\([^)]*\))?/, "").strip).include?(svg) }

      display = decls["display"]
    end
    display != "none"
  end
end

RSpec.describe "105 - Landing page: the loop in the hero", story: "105" do
  include LoopFigure

  let(:doc) { visit("/"); Nokogiri::HTML(page.html) }
  let(:figure) { doc.at("[data-testid=hero] figure[data-testid=loop]") }
  let(:wide) { drawing("wide") }
  let(:tall) { drawing("tall") }

  def drawing(shape)
    figure&.at("svg[data-testid=loop-#{shape}]") ||
      raise(RSpec::Expectations::ExpectationNotMetError, "no drawing data-testid=loop-#{shape} in a figure data-testid=loop in the hero")
  end
  let(:steps_below) { doc.css("#how [data-testid=step-name]").map { |s| s.text.sub(/\A\d+\s+/, "") } }

  context "when someone opens the page on a desktop" do
    # card 193 (design draft 3): the loop sits beside the intro; the example thread moved further down
    it "sees the loop in the hero after the intro and the line about the plugin" do
      hero = doc.at("#top")
      order = hero.css(".lead, .note, figure[data-testid=loop], [data-testid=example-thread]").map do |n|
        n["data-testid"] || n["class"]
      end
      aggregate_failures do
        expect(figure).not_to be_nil, "no figure data-testid=loop in the hero text"
        expect(order).to eq(%w[lead note note loop]) # card 247: what a harness is, then the line about the plugin
      end
    end

    it "sees the mark drawn large and lying down, drawn like the approved draft" do
      aggregate_failures do
        expect(view_box(wide)).to eq(view_box(fixture("loop-wide")))
        expect(marks(wide)).to eq(marks(fixture("loop-wide")))
        expect(shown?(doc, wide, phone: false)).to be(true)
        expect(shown?(doc, tall, phone: false)).to be(false)
      end
    end

    it "finds Build in the left loop with Spec at the bottom, Build on the left and Staging on top; Live at the bottom and Refine on top of the other loop" do
      at = boxes(wide)
      aggregate_failures do
        expect(at.keys).to match_array(%w[Spec Build Staging Live Refine])
        expect(%w[Spec Build Staging].map { |s| at[s][0] }.max).to be < %w[Live Refine].map { |s| at[s][0] }.min
        expect(at["Build"][0]).to be < at["Spec"][0]
        expect(at["Spec"][1]).to be > at["Build"][1]
        expect(at["Staging"][1]).to be < at["Build"][1]
        expect(at["Live"][1]).to be > at["Refine"][1]
      end
    end

    it "reads Build in its loop, Measure above Learn beside Live and Refine, and ship above the crossing" do
      x, y = LoopFigure::CROSSING["wide"]
      aggregate_failures do
        expect(text_at(wide, "Build")[0]).to be < x
        expect(text_at(wide, "Measure")[0]).to be > x
        expect(text_at(wide, "Measure")[1]).to be < text_at(wide, "Learn")[1]
        expect(text_at(wide, "ship")[1]).to be < y
      end
    end
  end

  context "when someone opens the page on a phone" do
    it "sees the intro, then the loop" do # card 193: the example thread moved out of the hero
      ids = doc.css("#top .hero-text, #top figure[data-testid=loop], #top [data-testid=example-thread]").map { |n| n["data-testid"] || n["class"] }
      expect(ids).to eq(%w[hero-text loop])
    end

    it "sees the mark standing upright, drawn like the approved draft" do
      aggregate_failures do
        expect(view_box(tall)).to eq(view_box(fixture("loop-tall")))
        expect(marks(tall)).to eq(marks(fixture("loop-tall")))
        expect(shown?(doc, tall, phone: true)).to be(true)
        expect(shown?(doc, wide, phone: true)).to be(false)
      end
    end

    it "finds Build in the top loop with Spec left, Build on top and Staging right; Live left and Refine right in the loop below" do
      at = boxes(tall)
      aggregate_failures do
        expect(at.keys).to match_array(%w[Spec Build Staging Live Refine])
        expect(%w[Spec Build Staging].map { |s| at[s][1] }.max).to be < %w[Live Refine].map { |s| at[s][1] }.min
        expect(at["Spec"][0]).to be < at["Build"][0]
        expect(at["Build"][0]).to be < at["Staging"][0]
        expect(at["Build"][1]).to be < at["Spec"][1]
        expect(at["Live"][0]).to be < at["Refine"][0]
      end
    end

    it "reads Build in the top loop, Measure beside the crossing, Learn in the loop below, and ship left of the crossing" do
      x, y = LoopFigure::CROSSING["tall"]
      aggregate_failures do
        expect(text_at(tall, "Build")[1]).to be < y
        expect(text_at(tall, "Learn")[1]).to be > y
        expect((text_at(tall, "Measure")[1] - y).abs).to be < 20
        expect(text_at(tall, "ship")[0]).to be < x
      end
    end
  end

  context "when someone follows the loop" do
    %w[wide tall].each do |shape|
      it "sees the order from solid arrowheads, with nothing on the crossing (#{shape} drawing)" do
        svg = shape == "wide" ? wide : tall
        x, y = LoopFigure::CROSSING[shape]
        arrows = svg.css("[data-testid=arrow]")
        near = svg.css("rect, text").select do |n|
          px, py = n.name == "rect" ? center(n) : [n["x"].to_f, n["y"].to_f]
          Math.hypot(px - x, py - y) < 30
        end
        aggregate_failures do
          expect(arrows.size).to be >= 4
          expect(arrows.map { |a| a["fill"]&.upcase }.uniq).to eq(["#141B34"])
          expect(near.map(&:text)).to eq([])
        end
      end

      it "sees the phase words Build, Measure and Learn larger than the step names (#{shape} drawing)" do
        svg = shape == "wide" ? wide : tall
        phases = svg.css("[data-testid=phase]")
        smallest_phase = phases.map { |t| t["font-size"].to_f }.min
        largest_step = svg.css("[data-testid=loop-step] text").map { |t| t["font-size"].to_f }.max
        aggregate_failures do
          expect(phases.map { |t| t.text.strip }).to match_array(%w[Build Measure Learn])
          expect(smallest_phase.to_f).to be > largest_step.to_f
        end
      end
    end
  end

  context "when someone compares the loop with How a card moves" do
    it "finds the same five step names, with no numbers in the loop, in the same turn of the loop" do
      %w[wide tall].each do |shape|
        svg = shape == "wide" ? wide : tall
        names = svg.css("[data-testid=loop-step]").map { |s| s.text.strip }
        start = steps_below.index(names.first)
        aggregate_failures(shape) do
          expect(names.size).to eq(5)
          expect(names.grep(/\d/)).to eq([])
          expect(start && steps_below.rotate(start)).to eq(names)
        end
      end
    end

    it "finds a green box where the team decides and a dashed one where a policy decides, as in the steps below" do
      below = doc.css("#how .steps > li").to_h do |li|
        [li.at("[data-testid=step-name]").text.sub(/\A\d+\s+/, ""), li.at("[data-testid=decision]") ? "team" : "policy"]
      end
      %w[wide tall].each do |shape|
        svg = shape == "wide" ? wide : tall
        aggregate_failures(shape) do
          svg.css("[data-testid=loop-step]").each do |step|
            name = step.text.strip
            rect = step.at("rect")
            expect(step["data-decides"]).to eq(below[name]), "#{name}: decides"
            if below[name] == "team"
              expect(rect["fill"]&.upcase).to eq(LoopFigure::GREEN), "#{name}: not green"
            else
              expect(rect["stroke-dasharray"]).not_to be_nil, "#{name}: not dashed"
            end
          end
        end
      end
    end
  end

  context "when someone reads the caption" do
    it "reads build, measure, learn with the lesson that becomes a card, a link to One card, one lap of the loop, and the legend" do
      visit "/"
      within("[data-testid=hero] figure[data-testid=loop]") do
        expect(page).to have_css(
          "figcaption",
          exact_text: "Build, measure, learn: every card runs the loop, and every lesson becomes a new card. " \
                      "The boxes are the steps under One card, one lap of the loop"
        )
        expect(page).to have_link("One card, one lap of the loop", href: "#how")
        expect(all("[data-testid=legend] > *").map(&:text)).to eq(["Team decides", "Policy"])
      end
    end
  end

  context "when someone uses a screen reader" do
    it "hears the steps in order and who decides at each" do
      label = "Build, measure, learn, drawn as the Loop and Ship mark. " \
              "Build: Spec, a policy decides; Build, the team decides; Staging, a policy decides. " \
              "The card ships where the lines cross. Measure: Live, the team decides. " \
              "Learn: Refine, the team decides, then back to Spec."
      aggregate_failures do
        [wide, tall].each do |svg|
          expect(svg["role"]).to eq("img")
          expect(svg["aria-label"]).to eq(label)
        end
      end
    end
  end
end
