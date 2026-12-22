# Card 151: the landing page uses the building blocks of the style guide from card 150
# (/styleguide, design draft version 1797432854-b4c5): no tinted or rounded boxes, no
# pill shapes, and green as the only colour, where a person acts.
#
# The specs read site/style.css and find, for each rule, the elements of the landing
# page it applies to (states such as :hover count as the element itself). They check
# what a rule may do, not how the page renders; that is checked by eye at acceptance.
require "nokogiri"

module SiteStyles
  PALETTE = {
    "ink" => "#141B34", "ink soft" => "#2A3250", "muted" => "#545D7A",
    "green" => "#0A7F45", "green dark" => "#086637", "green on ink" => "#5BD68F",
    "paper" => "#F5F6FA", "white" => "#FFFFFF", "line" => "#DCE0EC"
  }.freeze
  GREENS = PALETTE.values_at("green", "green dark", "green on ink").freeze
  PLAIN_GROUNDS = PALETTE.values_at("paper", "white", "ink", "green", "green dark").freeze
  # Card 193 (design draft 3, version 1797687932-572d; Sven, 2026-12-19 15:27): two
  # accents of the draft stay as named exceptions, every other rule holds. The line
  # above the headline and above each lever is in capitals, "Faster decisions" in green.
  # Its third, the waiting bar in light greens, left the page with card 247.
  CAPITALS_193 = /\A\.eyebrow\z/
  GREEN_TEXT_193 = /\A\.eyebrow\.green\z/
  # Card 247 (design version 1797870004-d528; Sven, 2026-12-21 17:12) adds named
  # exceptions, each tied to a place on the page by its data-testid; every other rule
  # holds. The two charts under "Building is no longer the slow part" draw in four
  # greys of their own, and the two marks on the line of our measured cards are round.
  # Green also marks our result and where the loop closes: the chart of our measured
  # cards, the sentence between the charts, the measured story below the chat, the
  # way back from Live to Refine, and the product loop.
  CHARTS_247 = %w[anthropic-example measured-cards].freeze
  CHART_GREYS_247 = ["#B9BECD", "#E6E9F1", "#D3D8E4", "#8A91A8"].freeze
  ROUND_MARKS_247 = %w[measured-cards].freeze
  GREEN_247 = %w[measured-cards bridge measured-story lap-back product-loop].freeze
  # Card 261 (install ways: a next step to click or copy; design version 1797956163-e30f;
  # Sven, 2026-12-22 17:16) adds three named exceptions inside an open install way, every
  # other rule holds: the frames of a button that leads out, of a value to copy and of the
  # drawn plus have corners of 6 px, the numbers of the steps stand in circles, and the
  # ground of the Copy control and of the drawn plus is ink soft.
  FRAMES_261 = ".way-body .go, .way-body .copy, .way-body .plus"
  STEP_NUMBER_261 = ".way-body ol.steps li::before"
  INK_SOFT_261 = ".way-body .copy button, .way-body .plus"
  NAMED_COLOURS = %w[black white red green blue gray grey silver orange yellow purple navy teal].freeze
  COLOUR = /#\h{3,8}\b|rgba?\([^)]*\)|hsla?\([^)]*\)|(?<![\w-])(?:#{NAMED_COLOURS.join("|")})(?![\w-])/i

  module_function

  def css = File.read(File.join(SITE, "style.css")).gsub(%r{/\*.*?\*/}m, "")

  # Every rule as [selector, {property => value}], rules inside @media included,
  # @font-face and @keyframes left out.
  def rules(text = css)
    out = []
    while (open = text.index("{"))
      head = text[0...open].strip
      depth = 0
      close = (open...text.size).find { |i| (depth += { "{" => 1, "}" => -1 }.fetch(text[i], 0)).zero? }
      body = text[(open + 1)...close]
      if head.start_with?("@media", "@supports") then out.concat(rules(body))
      elsif !head.start_with?("@")
        decls = body.split(";").filter_map { |d| d.split(":", 2).map(&:strip) if d.include?(":") }.to_h
        out << [head, decls]
      end
      text = text[(close + 1)..]
    end
    out
  end

  def variables = rules.select { |sel, _| sel == ":root" }.flat_map { |_, d| d.select { |k, _| k.start_with?("--") }.to_a }.to_h

  def resolve(value, vars = variables)
    value.gsub(/var\((--[\w-]+)\)/) { vars.fetch(Regexp.last_match(1), "") }
  end

  def colours_in(value) = value.scan(COLOUR).map { |c| c.start_with?("#") ? c.upcase : c.downcase }

  # The elements of a page a selector applies to, with states and pseudo-elements taken off.
  def plain(selector)
    selector.gsub(/::?[\w-]+(\([^)]*\))?/, "").gsub(/\s+/, " ").strip.then { |s| s.empty? || s.end_with?(">", "+", "~") ? "*" : s }
  end

  def matches(doc, selector)
    selector.split(",").flat_map { |s| doc.css(plain(s)).to_a }
  end

  # [selector, declarations, elements] for every rule that applies to something on the page.
  def applied(doc)
    vars = variables
    rules.filter_map do |sel, decls|
      next if sel == ":root"

      found = matches(doc, sel)
      [sel, decls.transform_values { |v| resolve(v, vars) }, found] unless found.empty?
    end
  end

  # Whether all these elements are of the kind a selector names (card 261).
  def only?(doc, nodes, selector) = nodes.any? && (nodes - doc.css(selector).to_a).empty?

  # Whether an element is, or lies inside, one of the places with these data-testids.
  def inside?(node, places)
    ([node] + node.ancestors.to_a).any? { |n| n.respond_to?(:[]) && places.include?(n["data-testid"]) }
  end

  # Card 105: the legend of the loop in the hero marks the team's decisions too
  # (data-decides="team"), in the same green as the steps below.
  def team_decides?(node) = %w[gate decision].include?(node["data-testid"]) || node["data-decides"] == "team"

  # Card 207 (approved by Sven, 2026-12-19 19:24): the open/close control of a
  # folded row (summary) is where a person acts, too.
  def acts_here?(node)
    %w[a button summary].include?(node.name) || node.ancestors("summary").any? ||
      node.ancestors.any? { |a| a.respond_to?(:[]) && team_decides?(a) } ||
      team_decides?(node)
  end
end

RSpec.describe "151 - Landing page: plainer components", story: "151" do
  include SiteStyles

  let(:doc) { visit("/"); Nokogiri::HTML(page.html) }
  let(:on_page) { applied(doc) }

  context "when someone looks at the landing page" do
    it "takes its whole look from the site's stylesheet, with no styles of its own" do
      aggregate_failures do
        expect(doc.css("style")).to be_empty
        expect(doc.css("body [style]").reject { |n| n.ancestors("svg").any? || n.name == "svg" }.map(&:name)).to eq([])
      end
    end

    # card 247: the charts' four greys, and only inside the two charts
    it "sees only the colours of the style guide: ink, paper and green, and four greys in the two charts" do
      vars = variables
      used = rules.flat_map { |_, decls| decls.values.flat_map { |v| colours_in(resolve(v, vars)) } }.uniq
      greys_elsewhere = on_page.flat_map do |sel, decls, nodes|
        grey = decls.any? { |prop, v| prop !~ /\A--/ && (colours_in(v) & SiteStyles::CHART_GREYS_247).any? }
        grey ? nodes.reject { |n| inside?(n, SiteStyles::CHARTS_247) }.map { |n| "#{sel} on <#{n.name} class=#{n['class'].inspect}>" } : []
      end
      aggregate_failures do
        expect(used - SiteStyles::PALETTE.values - SiteStyles::CHART_GREYS_247).to eq([])
        expect(greys_elsewhere.uniq).to eq([])
      end
    end

    # card 247: and in the five places named above
    it "sees green only where a person acts (links, buttons and the team's decisions), for our result and where the loop closes" do
      green_elsewhere = on_page.flat_map do |sel, decls, nodes|
        green = decls.any? { |prop, v| prop !~ /\A--/ && (colours_in(v) & SiteStyles::GREENS).any? }
        green &&= sel !~ SiteStyles::GREEN_TEXT_193
        if green
          nodes.reject { |n| acts_here?(n) || inside?(n, SiteStyles::GREEN_247) }.map { |n| "#{sel} on <#{n.name} class=#{n['class'].inspect}>" }
        else
          []
        end
      end
      expect(green_elsewhere.uniq).to eq([])
    end

    # card 247: the parts of the two charts are drawn in their greys
    it "sees no tinted boxes: every ground is paper, white or ink, and green only on a button; greys only in the two charts" do
      tinted = on_page.flat_map do |sel, decls, nodes|
        in_a_chart = nodes.all? { |n| inside?(n, SiteStyles::CHARTS_247) }
        decls.select { |prop, _| prop =~ /\Abackground(-color)?\z/ }
             .flat_map { |_, v| colours_in(v) - SiteStyles::PLAIN_GROUNDS }
             .reject { |c| in_a_chart && SiteStyles::CHART_GREYS_247.include?(c) }
             .reject { |c| c == SiteStyles::PALETTE["ink soft"] && only?(doc, nodes, SiteStyles::INK_SOFT_261) } # card 261
             .map { |c| "#{sel}: #{c}" }
      end
      expect(tinted).to eq([])
    end

    # card 247: and for the two marks on the line of our measured cards
    it "sees no rounded cards and no pill shapes: corners of at most 4 px, circles only for faces, the open/close control of a folded row and the marks on the chart's line" do
      rounded = on_page.filter_map do |sel, decls, nodes|
        radius = decls["border-radius"] or next
        corners = radius.split
        ok = corners.all? { |c| c == "0" || (c.end_with?("px") && c.to_f <= 4) } || (radius == "50%" && sel.include?("avatar")) ||
             (radius == "50%" && nodes.any? && nodes.all? { |n| n.ancestors("summary").any? }) || # card 207
             (radius == "50%" && nodes.any? && nodes.all? { |n| inside?(n, SiteStyles::ROUND_MARKS_247) }) || # card 247
             (radius == "50%" && sel == SiteStyles::STEP_NUMBER_261) || # card 261
             (radius == "6px" && only?(doc, nodes, SiteStyles::FRAMES_261)) # card 261
        "#{sel}: #{radius}" unless ok
      end
      expect(rounded).to eq([])
    end

    it "sees no labels in capital letters and no shadows" do
      loud = on_page.filter_map do |sel, decls, _|
        capitals = decls["text-transform"] == "uppercase" && sel !~ SiteStyles::CAPITALS_193
        "#{sel}: #{decls.slice('text-transform', 'box-shadow')}" if capitals || decls.key?("box-shadow")
      end
      expect(loud).to eq([])
    end
  end

  context "when someone wants to start from the first screen" do
    def styles_for(node) = on_page.select { |_, _, nodes| nodes.include?(node) }.map { |_, d, _| d }

    it "finds one main button in green, and the way to the repository as an underlined link, not an outlined button" do
      links = doc.css("[data-testid=hero] a")
      main = links.find { |a| a["href"] == "#start" }
      second = links.find { |a| a["href"] == REPO_URL }
      main_grounds = styles_for(main).flat_map { |d| d.slice("background", "background-color").values.flat_map { |v| colours_in(v) } }
      second_styles = styles_for(second)
      aggregate_failures do
        expect(main_grounds).to include(SiteStyles::PALETTE["green"])
        expect(second_styles.flat_map { |d| d.select { |k, v| k.start_with?("border") && k != "border-radius" && !%w[0 none].include?(v) }.keys }).to eq([])
        expect(second_styles.flat_map { |d| d.slice("background", "background-color").values.flat_map { |v| colours_in(v) } }).to eq([])
        expect(second_styles.map { |d| d["text-decoration"] }.compact).not_to include("none")
      end
    end
  end

  context "when someone reads where people decide" do
    it "sees each decision of the team marked in green, in the example thread and in the steps" do
      marked = doc.css("[data-testid=gate], [data-testid=decision]").map do |box|
        inside = box.css("*").to_a << box
        on_page.any? do |_, decls, nodes|
          (nodes & inside).any? && decls.any? { |prop, v| prop !~ /\A--/ && (colours_in(v) & SiteStyles::GREENS).any? }
        end
      end
      aggregate_failures do
        expect(marked.size).to eq(6)
        expect(marked).to all(be(true))
      end
    end
  end
end
