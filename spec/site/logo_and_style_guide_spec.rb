# Card 150: the launch carries the line loop as its logo, and a first style guide
# page (/styleguide) says how the brand looks. The drawings in spec/fixtures/files/150
# are copied from the approved design draft, version 1797432854-b4c5:
# https://claude.ai/artifact/3sDkU6A8m7ppRmuHvqBwW6
require "nokogiri"

module LogoDrawing
  INK = "#141B34"
  PAPER = "#F5F6FA"
  GREEN = "#0A7F45"
  FIXTURES = File.join(ROOT, "spec/fixtures/files/150")

  module_function

  def fixture(name) = Nokogiri::XML(File.read(File.join(FIXTURES, name))).remove_namespaces!.at("svg")

  def file(path) = Nokogiri::XML(File.read(path)).remove_namespaces!.at("svg")

  # What a drawing draws, without its colours: every path and circle with its
  # position (transforms of the groups around it) and its line width.
  def strokes(svg)
    svg.css("path, circle").map do |shape|
      groups = shape.ancestors.take_while { |a| a != svg.parent }
      transforms = groups.reverse.map { |g| g["transform"] }.compact.join(" ")
      width = ([shape] + groups).map { |n| n["stroke-width"] }.compact.first
      geometry = shape.name == "path" ? shape["d"].split.join(" ") : %w[cx cy r].map { |a| shape[a] }.join(",")
      [transforms, shape.name, geometry, width]
    end
  end

  # An HTML page spells the attribute "viewbox", an SVG file "viewBox".
  def view_box(svg) = (svg["viewBox"] || svg["viewbox"]).to_s.split.map(&:to_f)

  def same_drawing?(svg, fixture_svg)
    view_box(svg) == view_box(fixture_svg) &&
      strokes(svg).sort == strokes(fixture_svg).sort
  end

  # Contains the drawing of the fixture (a file may hold mark and name together).
  def draws?(svg, fixture_svg) = (strokes(fixture_svg) - strokes(svg)).empty?

  def colours(svg)
    ([svg] + svg.css("*")).flat_map { |n| [n["stroke"], n["fill"]] }
                          .compact.reject { |c| c == "none" }.map(&:upcase).uniq
  end
end

LOGO_PAGES = {
  "landing page" => "/", "legal notice" => "/legal.html",
  "privacy page" => "/privacy.html", "style guide" => "/styleguide"
}.freeze

PALETTE = [
  ["Ink", "#141B34"], ["Ink soft", "#2A3250"], ["Muted", "#545D7A"],
  ["Green", "#0A7F45"], ["Green dark", "#086637"], ["Green on ink", "#5BD68F"],
  ["Paper", "#F5F6FA"], ["White", "#FFFFFF"], ["Line", "#DCE0EC"]
].freeze

RSpec.describe "150 - Logo and first style guide for the launch", story: "150" do
  include LogoDrawing

  def header_drawings = all("header .brand svg", visible: :all).map(&:native)

  context "when someone opens a page of loopandship.com" do
    LOGO_PAGES.each do |name, path|
      it "the #{name} shows the line loop and the drawn name in its header, in ink, never green" do
        visit path
        drawings = header_drawings
        mark = drawings.find { |svg| same_drawing?(svg, fixture("mark.svg")) }
        aggregate_failures do
          expect(mark).not_to be_nil, "no line loop of three lines in the header"
          expect(mark && mark["width"]).to eq("64")
          expect(drawings.count { |svg| same_drawing?(svg, fixture("name.svg")) }).to eq(1)
          expect(page).to have_css("header .brand svg[role=img][aria-label='loop and ship']", visible: :all)
          used = drawings.flat_map { |svg| colours(svg) }.uniq
          expect(used).to include(LogoDrawing::INK)
          expect(used - [LogoDrawing::INK, LogoDrawing::PAPER]).to eq([])
        end
      end

      it "the #{name} shows the solid loop in the browser tab, from the site's own folder" do
        visit path
        icon = first("link[rel=icon]", visible: :all, minimum: 0)
        expect(icon).not_to be_nil, "no browser tab icon"
        file = File.join(SITE, icon[:href].to_s)
        aggregate_failures do
          expect(icon[:type]).to eq("image/svg+xml")
          expect(icon[:href]).not_to match(%r{\A(/|[a-z][a-z0-9+.-]*:)}i)
          expect(File).to exist(file)
          next unless File.file?(file)

          expect(same_drawing?(LogoDrawing.file(file), fixture("solid-loop.svg"))).to be(true)
          expect(colours(LogoDrawing.file(file))).to eq([LogoDrawing::INK])
        end
      end
    end
  end

  context "when someone opens the style guide at /styleguide" do
    before { visit "/styleguide" }

    it "finds a page of the site, with the site's own stylesheet and nothing from other hosts" do
      aggregate_failures do
        expect(page.status_code).to eq(200)
        expect(page.title).to include("Style guide")
        expect(page.title).to include("Loop and Ship")
        expect(page).to have_css("h1", exact_text: "Style guide")
        expect(page).to have_css("link[rel=stylesheet][href='style.css']", visible: :all)
        expect(page).not_to have_css("style", visible: :all)
        files = all("link[href], script[src], img[src], source[src]", visible: :all).map { |el| el[:href] || el[:src] }
        expect(files.grep(%r{\A(/|[a-z][a-z0-9+.-]*:)}i)).to eq([])
      end
    end

    it "has the five parts of the approved design, in order" do
      expect(all("main h2").map(&:text)).to eq(["Logo", "Colours", "Type", "Buttons and links", "Who acts"])
    end

    it "shows the logo as mark and name, on ink, as mark alone and as solid loop" do
      within("[data-testid=logo]") do
        aggregate_failures do
          expect(all("[data-testid=logo-variant] b").map(&:text)).to eq(["Mark and name", "On ink", "Mark alone", "Solid loop"])
          drawings = all("svg", visible: :all).map(&:native)
          %w[mark.svg name.svg solid-loop.svg].each do |name|
            expect(drawings.any? { |svg| draws?(svg, fixture(name)) }).to be(true), "#{name} is not shown"
          end
          expect(page).to have_text("It is never green.")
        end
      end
    end

    it "offers the logo files as SVG from the site's own folder: mark and name, mark alone, solid loop" do
      within("[data-testid=logo]") do
        links = all("a[href$='.svg']")
        expect(links.size).to eq(3)
        files = links.map { |a| File.join(SITE, a[:href]) }
        expect(files).to all(satisfy { |f| File.file?(f) })
        next unless files.all? { |f| File.file?(f) }

        mark_and_name, mark_alone, solid = files.map { |f| LogoDrawing.file(f) }
        aggregate_failures do
          expect(draws?(mark_and_name, fixture("mark.svg")) && draws?(mark_and_name, fixture("name.svg"))).to be(true)
          expect(draws?(mark_alone, fixture("mark.svg"))).to be(true)
          expect(draws?(mark_alone, fixture("name.svg"))).to be(false)
          expect(same_drawing?(solid, fixture("solid-loop.svg"))).to be(true)
        end
      end
    end

    it "names the nine colours with their values, and green only where a person acts" do
      swatches = all("[data-testid=colour]").map(&:text)
      aggregate_failures do
        expect(swatches.size).to eq(PALETTE.size)
        PALETTE.each_with_index do |(name, value), i|
          expect(swatches[i]).to start_with(name)
          expect(swatches[i]).to include(value)
        end
        expect(page).to have_text("Green means: a person acts here.")
        expect(page).to have_text("Green is never a status")
      end
    end

    it "lists the type styles of the landing page, all in Archivo" do
      aggregate_failures do
        expect(all("[data-testid=type-style] b").map(&:text)).to eq(
          ["Heading 1", "Heading 2", "Heading 3", "Lead", "Text", "Note", "Narrow"]
        )
        expect(page).to have_text("One family, Archivo, served from this site.")
      end
    end

    it "names who acts: a person decides, a rule decides, Claude works" do
      within("[data-testid=who-acts]") do
        expect(all("[data-testid=marker]").map(&:text)).to eq(["Team decides", "Policy", "Claude"])
      end
    end
  end

  context "when the website follows the style guide" do
    let(:stylesheet) { File.read(File.join(SITE, "style.css")) }

    PALETTE.each do |name, value|
      it "the stylesheet holds #{name} (#{value}) as a colour of its own" do
        declared = stylesheet.scan(/--[\w-]+\s*:\s*(#\h{6})\s*;/).flatten.map(&:upcase)
        expect(declared).to include(value)
      end
    end
  end
end
