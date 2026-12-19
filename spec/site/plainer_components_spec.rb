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
  # Card 193 (design draft 3, version 1797687932-572d; Sven, 2026-12-19 15:27): three
  # accents of the draft stay as named exceptions, every other rule holds. The line
  # above the headline and above each lever is in capitals, "Faster decisions" in green,
  # and the waiting bar under "86 %" (card 212) shows the two waits in light greens and the rest in line grey.
  CAPITALS_193 = /\A\.eyebrow\z/
  GREEN_TEXT_193 = /\A\.eyebrow\.green\z/
  WAITING_BAR_193 = { "#C9E6D5" => /\A\.w-review\z/, "#E4F2EA" => /\A\.w-release\z/, "#DCE0EC" => /\A\.w-other\z/ }.freeze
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

    it "sees only the colours of the style guide: ink, paper and green, nothing else" do
      vars = variables
      used = rules.flat_map { |_, decls| decls.values.flat_map { |v| colours_in(resolve(v, vars)) } }.uniq
      expect(used - SiteStyles::PALETTE.values - SiteStyles::WAITING_BAR_193.keys).to eq([])
    end

    it "sees green only where a person acts: links, buttons and the team's decisions" do
      green_elsewhere = on_page.flat_map do |sel, decls, nodes|
        green = decls.any? { |prop, v| prop !~ /\A--/ && (colours_in(v) & SiteStyles::GREENS).any? }
        green &&= sel !~ SiteStyles::GREEN_TEXT_193
        green ? nodes.reject { |n| acts_here?(n) }.map { |n| "#{sel} on <#{n.name} class=#{n['class'].inspect}>" } : []
      end
      expect(green_elsewhere.uniq).to eq([])
    end

    it "sees no tinted boxes: every ground is paper, white or ink, and green only on a button" do
      tinted = on_page.flat_map do |sel, decls, _|
        decls.select { |prop, _| prop =~ /\Abackground(-color)?\z/ }
             .flat_map { |_, v| colours_in(v) - SiteStyles::PLAIN_GROUNDS }
             .reject { |c| SiteStyles::WAITING_BAR_193[c]&.match?(sel) }.map { |c| "#{sel}: #{c}" }
      end
      expect(tinted).to eq([])
    end

    it "sees no rounded cards and no pill shapes: corners of at most 4 px, circles only for faces and the open/close control of a folded row" do
      rounded = on_page.filter_map do |sel, decls, nodes|
        radius = decls["border-radius"] or next
        corners = radius.split
        ok = corners.all? { |c| c == "0" || (c.end_with?("px") && c.to_f <= 4) } || (radius == "50%" && sel.include?("avatar")) ||
             (radius == "50%" && nodes.any? && nodes.all? { |n| n.ancestors("summary").any? }) # card 207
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
