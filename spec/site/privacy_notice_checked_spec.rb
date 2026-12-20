# Card 87: the privacy notice rests on a checked source. Sven chose the free privacy
# generator of eRecht24 (control room, 2026-12-20 16:00 to 16:54); its output of
# 2026-12-20 (hosting on GitHub Pages, server log files, contact by e-mail, analysis
# tools; no cookies, contact form, newsletter or social media) is the German text,
# its placeholders filled with the details of the legal notice and without the phone
# line, plus three sections of our own that the free generator lacks. The English
# text comes first and is a translation of it, with the same sections in the same
# order, as on the legal notice (layout approved by Sven, 2026-12-20 16:54).
#
# What the spec checks: facts and structure, not every word. The German headings are
# eRecht24's own and pinned as the generator wrote them; the English ones are a
# translation and not pinned. That both parts have the same sections in the same
# order is read from the headings' ids: each English heading has the id of its German
# counterpart without "de-" (e.g. "storage-period" and "de-storage-period"), so every
# section can be linked to in both languages.
#
# What it does not check: the wording of the translation, and whether the legal text
# holds up. No lawyer has checked it, and nothing here claims otherwise.
#
# Card 206 (launch switch, pull request 221) changes this page on launch day: it
# removes "Keep me posted" and sets the date again. The English PostHog section stays
# word for word as on main today, so 206's change to it still applies after a rebase.
require "nokogiri"

module Card87
  # Constants stay in this module, so they do not leak into other spec files (lesson on 112).

  # eRecht24's headings, in its order (output of 2026-12-20, HTML source on its last page).
  ERECHT24_HEADINGS = [
    "1. Datenschutz auf einen Blick",
    "Allgemeine Hinweise",
    "Datenerfassung auf dieser Website",
    "Wer ist verantwortlich für die Datenerfassung auf dieser Website?",
    "Wie erfassen wir Ihre Daten?",
    "Wofür nutzen wir Ihre Daten?",
    "Welche Rechte haben Sie bezüglich Ihrer Daten?",
    "Analyse-Tools und Tools von Drittanbietern",
    "2. Hosting",
    "Externes Hosting",
    "3. Allgemeine Hinweise und Pflichtinformationen",
    "Datenschutz",
    "Hinweis zur verantwortlichen Stelle",
    "Speicherdauer",
    "Allgemeine Hinweise zu den Rechtsgrundlagen der Datenverarbeitung auf dieser Website",
    "Empfänger von personenbezogenen Daten",
    "Widerruf Ihrer Einwilligung zur Datenverarbeitung",
    "Widerspruchsrecht gegen die Datenerhebung in besonderen Fällen sowie gegen Direktwerbung (Art. 21 DSGVO)",
    "Beschwerderecht bei der zuständigen Aufsichtsbehörde",
    "Recht auf Datenübertragbarkeit",
    "Auskunft, Berichtigung und Löschung",
    "Recht auf Einschränkung der Verarbeitung",
    "SSL- bzw. TLS-Verschlüsselung",
    "4. Datenerfassung auf dieser Website",
    "Server-Log-Dateien",
    "Anfrage per E-Mail, Telefon oder Telefax"
  ].freeze
  RESPONSIBLE = "Hinweis zur verantwortlichen Stelle"
  HOSTER = "GitHub, Inc., 88 Colin P. Kelly Jr. Street, San Francisco, CA 94107, USA (GitHub Pages)"
  SOURCE = "https://www.e-recht24.de"
  CONTACT = "mailto:hello@loopandship.com"

  # Our own three sections, which the free generator lacks: what each says, per language.
  OWN_SECTIONS = [
    { name: "PostHog, cookieless, PostHog Cloud EU",
      en: ["PostHog Cloud EU", "cookieless"],
      de: ["PostHog Cloud EU", /cookie/i, /Frankfurt/] },
    { name: "the transfer to the USA at GitHub with the EU-US Data Privacy Framework",
      en: ["GitHub", "USA", "EU-US Data Privacy Framework"],
      de: ["GitHub", "USA", /Data Privacy Framework|Datenschutzrahmen/] },
    { name: "no cookies and no files from other hosts",
      en: ["This page sets no cookies and loads no files from other hosts"],
      de: [/keine Cookies/, /keine Dateien/] }
  ].freeze

  # The English PostHog section as on main at 00970a5, word for word: 206 (launch
  # switch) changes its first paragraph and must still apply after a rebase.
  POSTHOG_ON_MAIN = [
    "To learn whether people want to use Loop and Ship before its repository is public, and which parts of the " \
    "page they use, this page counts page views, clicks on the page (among them clicks on links that lead to the " \
    "repository, which open a \"Coming soon\" note instead, and on \"Keep me posted\") and how far the page is " \
    "scrolled. It never sends what you type into a field. It also counts which way to install you open, and when " \
    "you copy one of its commands or click its download link; it never reads what you copy. We use PostHog Cloud " \
    "EU, a service of PostHog Inc., 2261 Market St., #4008, San Francisco, CA 94114, USA, with servers in the EU " \
    "(Frankfurt).",
    "PostHog runs in cookieless mode: it stores nothing in your browser, neither cookies nor local or session " \
    "storage. Instead of a cookie, PostHog's servers compute a privacy-preserving hash, so visits can be counted " \
    "without recognising you on other sites or over time. Your browser sends PostHog your IP address and browser " \
    "information with each request; we do not use them to identify you. The script is served from this page's " \
    "own address.",
    "Legal basis is Art. 6(1)(f) GDPR: our legitimate interest in knowing, with as little data as possible, " \
    "whether the page reaches people. You can object at any time by writing to us, or block the requests to " \
    "eu.i.posthog.com in your browser. Details: PostHog privacy policy."
  ].freeze

  AS_OF = { en: "As of 20 December 2026", de: "Stand: 20. Dezember 2026" }.freeze

  HEADINGS = "h2, h3, h4, h5, h6"

  module_function

  # Text as visitors read it: soft hyphens (eRecht24 writes &shy;) and line breaks gone.
  def squish(text) = text.to_s.delete("\u00AD").gsub(/\s+/, " ").strip

  def main(html) = Nokogiri::HTML(html, nil, "UTF-8").at("main")

  # The heading of the German part: an h2 of main in German, as on the legal notice.
  def german_heading(main) = main&.at_xpath("./h2[@lang='de']")

  # The German part: the element in German right after its heading.
  def german(main)
    nxt = german_heading(main)&.next_element
    nxt if nxt && nxt["lang"] == "de"
  end

  # The English part: everything in main before the German heading (all of main without one).
  def english(main)
    return [] unless main

    stop = german_heading(main)
    main.element_children.take_while { |n| n != stop }
  end

  # One element, a list of them, or none, as a list (Array() would list an element's attributes).
  def list(nodes) = nodes.is_a?(Nokogiri::XML::Node) ? [nodes] : Array(nodes)

  def headings(nodes)
    list(nodes).flat_map { |n| n.matches?(HEADINGS) ? [n] : n.css(HEADINGS).to_a }
  end

  def text(nodes) = squish(list(nodes).map(&:text).join(" "))

  def level(heading) = heading.name[1].to_i

  # A section: its heading and what follows it, up to the next heading of the same or a higher level.
  def section(heading)
    nodes = [heading]
    sib = heading.next_element
    while sib && !(sib.matches?(HEADINGS) && level(sib) <= level(heading))
      nodes << sib
      sib = sib.next_element
    end
    nodes
  end

  def sections(part) = headings(part).map { |h| section(h) }

  # The first section of a part whose heading has this text.
  def section_titled(part, words)
    heading = headings(part).find { |h| squish(h.text).include?(words) }
    heading && section(heading)
  end

  # The first section of a part whose text has every one of the patterns.
  def section_with(part, patterns)
    sections(part).find { |s| patterns.all? { |p| p.is_a?(Regexp) ? text(s).match?(p) : text(s).include?(p) } }
  end

  # Whether `wanted` appears in `list` in this order, other entries allowed in between.
  def in_order?(list, wanted)
    rest = list.dup
    wanted.all? { |w| (i = rest.index(w)) && rest.shift(i + 1) }
  end

  # The provider's address lines on the legal notice, in English and in German.
  def legal_address(lang)
    doc = Nokogiri::HTML(File.read(File.join(SITE, "legal.html"), encoding: "UTF-8"), nil, "UTF-8")
    address = lang == :de ? doc.at("main div[lang=de] address") : doc.at("main > address")
    address.inner_html.split(%r{<br\s*/?>}).map { |line| squish(Nokogiri::HTML.fragment(line).text) }.reject(&:empty?)
  end
end

RSpec.describe "87 - Landing page: legal texts checked", story: "87" do
  let(:main) { visit "/privacy.html"; Card87.main(page.html) }
  let(:de) { Card87.german(main) }
  let(:en) { Card87.english(main) }
  let(:de_headings) { Card87.headings(de) }
  let(:en_headings) { Card87.headings(en) }

  context "when someone opens the privacy notice" do
    it "reads the English text first, then the German text under its own heading in German, like the legal notice" do
      aggregate_failures do
        expect(main.element_children.first&.name).to eq("h1")
        expect(Card87.squish(main.at("h1")&.text)).to eq("Privacy")
        expect(Card87.squish(Card87.german_heading(main)&.text)).to eq("Datenschutzerklärung")
        expect(de).not_to be_nil, "the German heading is followed by the German text (lang=\"de\")"
        expect(en_headings).not_to be_empty
      end
    end

    it "is told in English that the English text is a translation and that the German text prevails" do
      english = Card87.text(en)
      aggregate_failures do
        expect(english).to match(/translation/i)
        expect(english).to match(/German (text|version)[^.]*prevails/i)
      end
    end

    it "finds the sections of the eRecht24 text in German, with eRecht24's headings and in eRecht24's order" do
      found = de_headings.map { |h| Card87.squish(h.text) }
      missing = Card87::ERECHT24_HEADINGS - found
      aggregate_failures do
        expect(missing).to eq([])
        expect(Card87.in_order?(found, Card87::ERECHT24_HEADINGS)).to be(true), "eRecht24's order, got: #{found.inspect}"
      end
    end

    it "finds GitHub Pages as the hoster and the source line to e-recht24.de in the German text" do
      german = Card87.text(de)
      aggregate_failures do
        expect(german).to include(Card87::HOSTER)
        expect(german).to include("Quelle:")
        expect(Array(de&.css("a")).map { |a| a["href"] }).to include(Card87::SOURCE)
      end
    end

    it "finds the same sections in English, in the same order, each linkable in both languages" do
      de_ids = de_headings.map { |h| h["id"] }
      en_ids = en_headings.map { |h| h["id"] }
      aggregate_failures do
        expect(de_headings).not_to be_empty
        expect(de_ids).to all(start_with("de-")), "every German heading has an id starting with de-, got: #{de_ids.inspect}"
        expect(en_ids).to eq(de_ids.map { |id| id.to_s.delete_prefix("de-") })
        expect(en_headings.map { |h| Card87.level(h) }).to eq(de_headings.map { |h| Card87.level(h) })
      end
    end
  end

  context "when someone looks for who is responsible" do
    it "finds the name, address and e-mail of the legal notice in both languages, no placeholder and no phone line" do
      responsible_de = de_headings.find { |h| Card87.squish(h.text) == Card87::RESPONSIBLE }
      responsible_en = responsible_de && en_headings.find { |h| h["id"] == responsible_de["id"].to_s.delete_prefix("de-") }
      all_text = Card87.text(main)
      aggregate_failures do
        expect(responsible_de).not_to be_nil, "German section \"#{Card87::RESPONSIBLE}\""
        expect(responsible_en).not_to be_nil, "its English counterpart"
        { de: responsible_de, en: responsible_en }.each do |lang, heading|
          next unless heading

          section = Card87.section(heading)
          expect(Card87.text(section)).to include(*Card87.legal_address(lang))
          expect(section.flat_map { |n| n.css("a").map { |a| a["href"] } }).to include(Card87::CONTACT)
        end
        expect(all_text.scan(/\[[^\]]*\]/)).to eq([])
        expect(all_text.scan(/(?:Telefon|Phone|Tel\.)\s*:/i)).to eq([])
      end
    end
  end

  context "when someone wants to know what the page does beyond the eRecht24 text" do
    Card87::OWN_SECTIONS.each do |own|
      it "finds a section on #{own[:name]} in English and in German" do
        aggregate_failures do
          expect(Card87.section_with(en, own[:en])).not_to be_nil, "English: a section with #{own[:en].inspect}"
          expect(Card87.section_with(de, own[:de])).not_to be_nil, "German: a section with #{own[:de].inspect}"
        end
      end
    end

    it "reads the English PostHog section word for word as on main, so 206 (launch switch) still applies" do
      heading = en_headings.find { |h| Card87.squish(h.text).include?("PostHog") }
      paragraphs = heading ? Card87.section(heading).select { |n| n.name == "p" }.map { |p| Card87.squish(p.text) } : []
      expect(paragraphs).to eq(Card87::POSTHOG_ON_MAIN)
    end
  end

  context "while the repository is private, until 206 (launch switch) removes it" do
    it "finds the section on \"Keep me posted\" in both languages, with the address to write to" do
      aggregate_failures do
        { en: en, de: de }.each do |lang, part|
          section = Card87.section_titled(part, "Keep me posted")
          expect(section).not_to be_nil, "#{lang}: a section on \"Keep me posted\""
          expect(Array(section).flat_map { |n| n.css("a").map { |a| a["href"] } }).to include(Card87::CONTACT)
        end
      end
    end
  end

  context "when someone checks how current the privacy notice is" do
    it "reads #{Card87::AS_OF[:en]} in English and #{Card87::AS_OF[:de]} in German" do
      aggregate_failures do
        expect(Card87.squish(en.flat_map { |n| n.matches?(".updated") ? [n] : n.css(".updated").to_a }.first&.text)).to eq(Card87::AS_OF[:en])
        expect(Card87.squish(de&.at_css(".updated")&.text)).to eq(Card87::AS_OF[:de])
      end
    end
  end
end
