# Card 207: the install section shows the one sentence that starts Loop and Ship
# in a chat, always visible, and under it every way to install the plugin first,
# each folded up; the README and the install walkthrough name the same five ways
# in the same order and words. PostHog learns which way a visitor opens and,
# where the page can see it, which one they use. Design draft 3 approved by Sven
# on 2026-12-19 18:43, version 1797701483-1199, artboards "Install3" on the
# design canvas; the texts come from it. With 206 (launch switch) the "Coming
# soon" line below the ways is gone, and the two links open the repository.
module Card207
  # Constants stay in this module, so they do not leak into other spec files (lesson on 112).
  WAYS = [
    { key: "claude-ai-account", name: "Your own claude.ai account", for: "Pro or Max, web or desktop app",
      text: "Open Plugins, Add, Add marketplace, and enter 5v3n/loop-and-ship. Then add loop-and-ship with the plus sign." },
    { key: "claude-ai-organization", name: "Your team or organization on claude.ai", for: "Team or Enterprise",
      # since 237 (install for organizations works with the public repository)
      text: "An owner creates a small private repository of their own that lists Loop and Ship, and adds it as an organization marketplace under Organization settings, Plugins & skills. Organization sync takes only private repositories; the install walkthrough has the one file to copy." },
    { key: "claude-code", name: "Claude Code", for: "In the terminal",
      commands: ["/plugin marketplace add 5v3n/loop-and-ship", "/plugin install loop-and-ship@loop-and-ship"] },
    { key: "skills-cli", name: "Any other agent", for: "Codex, Cursor, Copilot and many more, through the skills CLI",
      commands: ["npx skills add 5v3n/loop-and-ship"],
      text: "It finds the skills and asks which to install and for which agents." },
    { key: "zip", name: "Without a marketplace", for: "When your organization blocks marketplaces and npx",
      text: "Every release carries zips. Download loop-and-ship.zip from the latest release. On claude.ai: Plugins, Add, Upload plugin." }
  ].freeze

  NAMES = WAYS.map { |w| w[:name] }.freeze

  # What a visitor reads in the install section outside the five ways, in order.
  OUTSIDE_THE_WAYS = [
    "Once it's installed, setup is one sentence in a chat with Claude:", # card 212
    '"Set up Loop and Ship for my product."',
    "Claude first checks that it may write to your repository. Then it asks who decides what and where your story map, tracker and team chat live, then writes the answers to docs/loop-and-ship.md.",
    "What you need: a repository Claude may write to, your team chat or the issue comments, a story map and a tracker.",
    "Install it once. Pick the way you work:", # card 212
    "The longer version, with troubleshooting: install walkthrough."
  ].freeze

  PRIVACY = "It also counts which way to install you open, and when you copy one of its commands or click its download link; it never reads what you copy."

  RELEASES = "https://github.com/5v3n/loop-and-ship/releases/latest"
  WALKTHROUGH = "https://github.com/5v3n/loop-and-ship/blob/production/docs/install-walkthrough.md"

  module_function

  def file(name) = File.read(File.join(ROOT, name), encoding: "UTF-8")

  # The order in which the five names first appear in a text.
  def order_in(text) = NAMES.sort_by { |name| text.index(name) || Float::INFINITY }.select { |name| text.include?(name) }

  def squish(text) = text.gsub(/\s+/, " ").strip
end

RSpec.describe "207 - Install instructions for every way in", story: "207" do
  context "when a visitor reaches Set up your loop" do
    before { visit "/" }

    def outside_the_ways
      all("#start p").reject { |p| p.has_ancestor?("details", wait: 0) }.map { |p| Card207.squish(p.text) }
    end

    it "reads the prompt first, then what Claude does and what is needed, then how to install, never folded" do
      expect(outside_the_ways).to eq(Card207::OUTSIDE_THE_WAYS)
    end

    it "finds the five ways in this order, each with whom it is for, all closed at the start" do
      ways = all("#start details[data-install-way]", visible: :all)
      aggregate_failures do
        expect(ways.map { |w| w["data-install-way"] }).to eq(Card207::WAYS.map { |w| w[:key] })
        expect(ways.map { |w| Card207.squish(w.find("summary [data-testid=way-name]", visible: :all).text(:all)) }).to eq(Card207::NAMES)
        expect(ways.map { |w| Card207.squish(w.find("summary [data-testid=way-for]", visible: :all).text(:all)) }).to eq(Card207::WAYS.map { |w| w[:for] })
        expect(ways.map { |w| w[:open] }).to all(be_nil)
      end
    end

    Card207::WAYS.each do |way|
      it "tells how to install for #{way[:name]} in the words of the design" do
        details = find("#start details[data-install-way='#{way[:key]}']", visible: :all)
        aggregate_failures do
          (way[:commands] || []).each { |c| expect(details.all("code", visible: :all).map { |code| code.text(:all) }).to include(c) }
          expect(Card207.squish(details.all("p", visible: :all).map { |p| p.text(:all) }.join(" "))).to include(way[:text]) if way[:text]
        end
      end
    end

    it "links the zip to the latest release and the walkthrough to its long version" do
      aggregate_failures do
        release = find("#start details[data-install-way=zip] a", text: "latest release", visible: :all)
        expect(release[:href]).to eq(Card207::RELEASES)
        walkthrough = all("#start a", text: "install walkthrough").last # the one below the ways
        expect(walkthrough[:href]).to eq(Card207::WALKTHROUGH)
      end
    end
  end

  context "when someone reads the README or the install walkthrough" do
    it "finds the same five ways in the same order and words in the README's Install section" do
      install = Card207.file("README.md")[/^## Install\n(.*?)(?=^## )/m, 1].to_s
      expect(Card207.order_in(install)).to eq(Card207::NAMES)
    end

    it "finds the same five ways in the same order and words in the install walkthrough" do
      expect(Card207.order_in(Card207.file("docs/install-walkthrough.md"))).to eq(Card207::NAMES)
    end

    it "finds when each way was last tried, and which of them since the repository is public" do
      walkthrough = Card207.file("docs/install-walkthrough.md")
      rows = walkthrough.lines.grep(/\A\|/).map { |l| l.split("|").map(&:strip)[1..-2] }
      tried = Card207::NAMES.map { |name| rows.find { |r| r[0] == name } }
      aggregate_failures do
        expect(tried).to all(be_an(Array)), "every way has a row in a table of the walkthrough"
        expect(tried.compact.map(&:last)).to all(match(/\A\d{4}-\d{2}-\d{2}\b/))
        expect(walkthrough).to include("Since 2026-12-21 the repository is public")
      end
    end
  end

  context "when someone reads the privacy notice" do
    it "finds a sentence on counting the way opened, the copied command and the download" do
      visit "/privacy.html"
      expect(Card207.squish(page.text)).to include(Card207::PRIVACY)
    end
  end

  context "in the browser", browser: true do
    def driver = browser.driver

    def open_and_listen
      open_page_at(1280, 900)
      driver.execute_script(<<~JS)
        window.__captured = [];
        window.posthog.on('eventCaptured', (e) => window.__captured.push({ event: e.event, properties: e.properties || {} }));
      JS
    end

    def captured = driver.evaluate_script("window.__captured")
    def named(event) = captured.select { |e| e["event"] == event }.map { |e| e["properties"].slice("way") }
    def way(key) = browser.find("#start details[data-install-way='#{key}']")
    def open?(key) = driver.evaluate_script("document.querySelector(\"#start details[data-install-way='#{key}']\").open")

    # Selects the first command of a way and copies it, as a visitor does with mouse and keyboard.
    def copy_command(key)
      driver.execute_script(<<~JS)
        const code = document.querySelector("#start details[data-install-way='#{key}'] code");
        const range = document.createRange(); range.selectNodeContents(code);
        const selection = window.getSelection(); selection.removeAllRanges(); selection.addRange(range);
        code.dispatchEvent(new ClipboardEvent('copy', { bubbles: true, cancelable: true }));
      JS
      sleep 0.2
    end

    context "when a visitor opens a way" do
      it "opens it by a click and by a key, and counts the way opened, not the closing" do
        open_and_listen
        way("claude-code").find("summary").click
        sleep 0.2
        way("claude-code").find("summary").click
        browser.find("#start details[data-install-way=zip] summary").send_keys(:enter)
        sleep 0.2
        aggregate_failures do
          expect(open?("claude-code")).to be(false)
          expect(open?("zip")).to be(true)
          expect(named("install_way_opened")).to eq([{ "way" => "claude-code" }, { "way" => "zip" }])
        end
      end
    end

    context "when a visitor copies a command" do
      [
        { key: "claude-code", counted: true },
        { key: "skills-cli", counted: true },
        { key: "claude-ai-account", counted: false }
      ].each do |ex|
        it "#{ex[:counted] ? "counts" : "does not count"} a copy in #{ex[:key]}" do
          open_and_listen
          way(ex[:key]).find("summary").click
          copy_command(ex[:key])
          expect(named("install_command_copied")).to eq(ex[:counted] ? [{ "way" => ex[:key] }] : [])
        end
      end
    end

    # Card 206: the download link really leads to github.com now. The example keeps
    # the browser on the page: it stops the click's navigation before any handler
    # of the page runs, so the page still counts the click and no spec opens another site.
    def stay_on_the_page
      driver.execute_script(<<~JS)
        window.addEventListener('click', (e) => {
          if (e.target.closest && e.target.closest('a[href^="https://"]')) e.preventDefault();
        }, true);
      JS
    end

    context "when a visitor clicks the download link" do
      it "counts the download link of the zip way" do
        open_and_listen
        stay_on_the_page
        way("zip").find("summary").click
        way("zip").find("a", text: "latest release").click
        sleep 0.2
        expect(named("install_download_click")).to eq([{ "way" => "zip" }])
      end
    end

    context "when PostHog counts all this" do
      it "still stores nothing in the browser" do
        open_and_listen
        way("claude-code").find("summary").click
        copy_command("claude-code")
        aggregate_failures do
          expect(driver.evaluate_script("document.cookie")).to eq("")
          expect(driver.evaluate_script("localStorage.length")).to eq(0)
          expect(driver.evaluate_script("sessionStorage.length")).to eq(0)
        end
      end
    end
  end
end
