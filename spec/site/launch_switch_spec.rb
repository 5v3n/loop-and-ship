# Card 206: on launch day the repository is public, so every link to it opens it.
# The fake door of 75 (consistency fixes and smoke test) goes: no click is held
# back, no "Coming soon" note opens, and the line "Coming soon: the marketplace
# opens together with the public repository. Keep me posted" leaves the install
# section without a replacement (Sven, 2026-12-19 17:31). The privacy notice says
# what the page counts from then on. Clicks on a repository link reach PostHog as
# an event of their own; coming_soon_click and keep_me_posted_click end.
#
# Proposals in this spec, open until Sven approves it (post for approval on the
# card): the event's name and its one property, the sentence of the privacy
# notice, and that the date under the proof numbers and the date of the privacy
# notice are the same day. The proof numbers themselves are counted on launch
# day; no number is pinned here.
#
# The browser examples run posthog-js in headless Chrome (browser: true) and read
# the events it captures before they would be sent; every request to PostHog is
# blocked (spec_helper). No example opens github.com: the spec keeps the browser
# on the page and records whether the page itself held the click back.
require "date"

module Card206
  # Constants stay in this module, so they do not leak into other spec files (lesson on 112).

  # The event a click on a repository link sends, with the property `target`.
  EVENT = "repository_link_click"
  GONE_EVENTS = %w[coming_soon_click keep_me_posted_click].freeze

  # Every link to the repository on the landing page, in the order of the page.
  # `target` is what a click reports to PostHog: the ids the fake door reported
  # with coming_soon_click, so the clicks before and after the launch compare.
  # `way` is the way to install that has to be opened before the link shows.
  LINKS = [
    { place: "the header",            within: ".site-header nav",                     text: "GitHub",
      href: REPO_URL,                                                 target: "nav-github" },
    { place: "the hero",              within: "[data-testid=hero]",                   text: "View on GitHub",
      href: REPO_URL,                                                 target: "hero-repository" },
    { place: "the proof",             within: "#proof",                               text: "Read card 105 on GitHub",
      href: "#{REPO_URL}/issues/105",                                 target: "proof-card" },
    # since 261 (install ways: a next step to click or copy)
    { place: "the own-account way",   within: "#start details[data-install-way=claude-ai-account]",
      text: "Each step in the walkthrough",
      href: "#{REPO_URL}/blob/production/docs/install-walkthrough.md#part-b-add-loop-and-ship-for-yourself",
      target: "install-own-account-walkthrough", way: "claude-ai-account" },
    # since 237 (install for organizations works with the public repository); words and part since 261
    { place: "the way for organizations", within: "#start details[data-install-way=claude-ai-organization]",
      text: "Walkthrough for owners",
      href: "#{REPO_URL}/blob/production/docs/install-walkthrough.md#part-a-owner-adds-loop-and-ship-for-the-whole-organization",
      target: "install-organization-walkthrough",
      way: "claude-ai-organization" },
    # since 165 (README: tested with which agents): the test repository's address begins like the repository's
    { place: "the way for any other agent", within: "#start details[data-install-way=skills-cli]", text: "test runs",
      href: "#{REPO_URL}-cli-test-runs",                               target: "install-test-runs", way: "skills-cli" },
    { place: "the zip way to install", within: "#start details[data-install-way=zip]", text: "Open the latest release ↗", # since 261
      href: "#{REPO_URL}/releases/latest",                            target: "install-zip", way: "zip" },
    { place: "the install section",   within: "#start",                               text: "install walkthrough",
      href: "#{REPO_URL}/blob/production/docs/install-walkthrough.md", target: "install-walkthrough" },
    # since 289 (landing page and README name Teams): the link to what Teams needs, in the README;
    # since 294 (hero without the Teams link) in the install section's last line, no longer in the hero
    # since 302 (landing page and README name GitLab) the two names are the links, and GitLab has one
    { place: "the install section",   within: "#start",                               text: "Microsoft Teams",
      href: "#{REPO_URL}#microsoft-teams",                            target: "start-teams-needs" },
    { place: "the install section",   within: "#start",                               text: "GitLab",
      href: "#{REPO_URL}#gitlab",                                     target: "start-gitlab-needs" },
    { place: "the footer",            within: "footer",                               text: "Repository",
      href: REPO_URL,                                                 target: "footer-repository" },
    { place: "the footer",            within: "footer",                               text: "Changelog",
      href: "#{REPO_URL}/blob/production/CHANGELOG.md",               target: "footer-changelog" }
  ].freeze

  # The last thing a visitor reads in the install section, outside the five ways.
  # since 294 (hero without the Teams link) with what Teams needs, since 302 also what GitLab needs
  INSTALL_SECTION_ENDS_WITH = "The longer version, with troubleshooting: install walkthrough. What it needs for Microsoft Teams and for GitLab."

  # What the privacy notice says the page counts, from launch day on.
  PRIVACY_COUNTS = "To learn which parts of the page people use, this page counts page views, clicks on the page " \
                   "(among them clicks on links that lead to the repository) and how far the page is scrolled. " \
                   "It never sends what you type into a field."
  # The same in the German text, which is binding since 87 (legal texts checked).
  PRIVACY_COUNTS_DE = "Um zu erfahren, welche Teile der Seite Menschen nutzen, zählt diese Seite Seitenaufrufe, " \
                      "Klicks auf der Seite (darunter Klicks auf Links, die zum Repository führen) und wie weit " \
                      "die Seite gescrollt wird. Sie sendet nie, was Sie in ein Feld eingeben."
  # The sections of the notice since 87: the English translation, then the German text.
  PRIVACY_SECTIONS = ["1. Privacy at a glance", "2. Hosting", "3. General notes and mandatory information",
                      "4. Data collection on this website", "5. Analysis tools",
                      "Datenschutzerklärung",
                      "1. Datenschutz auf einen Blick", "2. Hosting", "3. Allgemeine Hinweise und Pflichtinformationen",
                      "4. Datenerfassung auf dieser Website", "5. Analyse-Tools"].freeze
  FAKE_DOOR_WORDS = Regexp.union("Coming soon", "Keep me posted", "before its repository is public",
                                 "when the repository opens", "bevor sein Repository öffentlich")

  # What the browser examples share: the page with its events recorded, and the
  # browser kept on the page when a link leads away.
  module Browser
    def driver = browser.driver

    # Reduced motion makes the jump to #start instant; reset after each example,
    # because all browser examples share one Chrome.
    def reduce_motion(on)
      features = on ? [{ name: "prefers-reduced-motion", value: "reduce" }] : []
      driver.browser.page.command("Emulation.setEmulatedMedia", features: features)
    end

    # Opens the page and records every event posthog-js captures from then on.
    # A click on a link that leads to another site is recorded and kept on the
    # page by the spec, before any handler of the page runs; what the page then
    # does to hold the click back itself (preventDefault) is recorded, too.
    def open_and_listen
      reduce_motion(true)
      open_page_at(1280, 900)
      driver.execute_script(<<~JS)
        window.__captured = [];
        window.posthog.on('eventCaptured', (e) => window.__captured.push({ event: e.event, properties: e.properties || {} }));
        window.__followed = [];
        const stay = Event.prototype.preventDefault;
        window.addEventListener('click', (e) => {
          const link = e.target.closest ? e.target.closest('a[href^="https://"]') : null;
          if (!link) return;
          const click = { href: link.href, held_back_by_the_page: false };
          window.__followed.push(click);
          stay.call(e);
          e.preventDefault = () => { click.held_back_by_the_page = true; };
          Object.defineProperty(e, 'defaultPrevented', { get: () => click.held_back_by_the_page });
        }, true);
      JS
    end

    def captured = driver.evaluate_script("window.__captured")
    def followed = driver.evaluate_script("window.__followed")
    def named(event) = captured.select { |e| e["event"] == event }

    # The page's own events (PostHog's begin with "$"), each with the property that says where or which.
    def own_events
      captured.reject { |e| e["event"].start_with?("$") }.map { |e| [e["event"], e["properties"].slice("button", "way", "target")] }
    end

    def way(key) = browser.find("#start details[data-install-way='#{key}']")

    def click_repository_link(link)
      way(link[:way]).find("summary").click if link[:way]
      browser.find(link[:within]).find("a", exact_text: link[:text]).click
      sleep 0.2
    end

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
  end

  module_function

  def squish(text) = text.gsub(/\s+/, " ").strip
end

RSpec.describe "206 - Launch switch: links lead to the repo, the fake door goes", story: "206" do
  describe "1. Every link to the repository opens it; no \"Coming soon\" note appears any more" do
    context "when a visitor looks for the way to the repository" do
      it "finds twelve links to it and its test runs, from the header to the footer, none of them marked as coming soon" do # ten before card 289, eleven before card 302
        visit "/"
        links = all("a[href^='#{REPO_URL}']", visible: :all)
        aggregate_failures do
          expect(links.map { |a| [Card206.squish(a.text(:all)), a[:href]] }).to eq(Card206::LINKS.map { |l| [l[:text], l[:href]] })
          expect(links.select { |a| a["data-coming-soon"] }.map { |a| Card206.squish(a.text(:all)) }).to eq([])
        end
      end
    end

    context "when a visitor clicks a link to the repository", browser: true do
      include Card206::Browser
      after { reduce_motion(false) }

      Card206::LINKS.each do |link|
        it "is taken to #{link[:href]} by \"#{link[:text]}\" in #{link[:place]}, and no note appears" do
          open_and_listen
          click_repository_link(link)
          aggregate_failures do
            expect(followed).to eq([{ "href" => link[:href], "held_back_by_the_page" => false }])
            expect(browser.all("[role=dialog]", wait: 0).size).to eq(0)
            expect(browser.all("p", text: "Coming soon", wait: 0).map { |p| Card206.squish(p.text) }).to eq([])
          end
        end
      end
    end
  end

  describe "2. The line \"Coming soon ... Keep me posted\" and its dialog are gone, without a replacement" do
    before { visit "/" }

    context "when a visitor reads the install section" do
      it "reads the install walkthrough and what Teams and GitLab need as its last line, and nothing about coming soon" do # cards 294, 302
        outside_the_ways = all("#start p").reject { |p| p.has_ancestor?("details", wait: 0) }.map { |p| Card206.squish(p.text) }
        aggregate_failures do
          expect(outside_the_ways.last).to eq(Card206::INSTALL_SECTION_ENDS_WITH)
          expect(outside_the_ways.grep(Card206::FAKE_DOOR_WORDS)).to eq([])
        end
      end
    end

    context "when someone reads the whole page, shown or hidden" do
      it "finds no dialog, no \"Coming soon\", no \"Keep me posted\" and no mail that asks to be kept posted" do
        mails = all("a[href^='mailto:']", visible: :all).map { |a| a[:href] }
        aggregate_failures do
          expect(all("[role=dialog]", visible: :all).size).to eq(0)
          expect(find("body", visible: :all).text(:all).scan(Card206::FAKE_DOOR_WORDS).uniq).to eq([])
          expect(mails.grep(/Keep%20me%20posted/i)).to eq([])
        end
      end
    end
  end

  describe "3. The privacy notice no longer describes the fake door; it says what the page counts from then on" do
    before { visit "/privacy.html" }

    context "when someone reads what the page counts" do
      it "reads page views, clicks, among them clicks on links to the repository, and how far the page is scrolled" do
        paragraphs = all("main p").map { |p| Card206.squish(p.text) }
        aggregate_failures do
          expect(paragraphs.find { |p| p.start_with?("To learn") }.to_s).to start_with(Card206::PRIVACY_COUNTS)
          expect(paragraphs.find { |p| p.start_with?("Um zu erfahren") }.to_s).to start_with(Card206::PRIVACY_COUNTS_DE)
        end
      end
    end

    context "when someone looks for the \"Coming soon\" note and \"Keep me posted\"" do
      it "finds neither a section nor a sentence on them" do
        aggregate_failures do
          expect(all("main h2").map { |h| Card206.squish(h.text.delete("\u00AD")) }).to eq(Card206::PRIVACY_SECTIONS)
          expect(Card206.squish(find("main").text).scan(Card206::FAKE_DOOR_WORDS).uniq).to eq([])
        end
      end
    end
  end

  describe "4. The proof numbers carry the count of the launch day" do
    # The four numbers and their date are counted on launch day, so no number and
    # no date is pinned here. Pinned is what one edit on launch day has to keep
    # together: the date stands right below the four numbers. The privacy notice
    # carried the same date on launch day; since 261 (install ways: a next step to
    # click or copy) it changes on its own, so its date is that day or a later one.
    context "when someone compares the date under the proof numbers with the date of the privacy notice" do
      it "finds four numbers with their date right below, and that day or a later one on the privacy notice" do
        visit "/"
        numbers = all("#proof .stats b").map(&:text)
        below = all(:xpath, "//section[@id='proof']//div[contains(@class,'stats')]/following-sibling::p[1]").map(&:text).first.to_s
        visit "/privacy.html"
        privacy = all("main .updated").map(&:text).first.to_s
        aggregate_failures do
          expect(numbers.size).to eq(4)
          expect(numbers).to all(match(/\A\d+\z/))
          expect(below).to match(/\AAs of \d{1,2} [A-Z][a-z]+ \d{4}\.\z/)
          expect(privacy).to match(/\AAs of \d{1,2} [A-Z][a-z]+ \d{4}\z/)
          expect(Date.parse(privacy.delete_prefix("As of "))).to be >= Date.parse(below.delete_prefix("As of "))
        end
      end
    end
  end

  # 5. (built and accepted before the launch, released right after the repository
  # opens) is a rule for the release, not for the page: no example.

  describe "6. Clicks on a repository link reach PostHog as an event of their own; the fake door's events end" do
    context "when a visitor clicks a link to the repository", browser: true do
      include Card206::Browser
      after { reduce_motion(false) }

      it "counts each of the twelve links once as #{Card206::EVENT}, under the link's own id, and never as coming soon" do
        counted = []
        gone = []
        Card206::LINKS.each do |link|
          open_and_listen
          click_repository_link(link)
          counted << named(Card206::EVENT).map { |e| e["properties"].slice("target") }
          gone.concat(captured.map { |e| e["event"] }.select { |name| Card206::GONE_EVENTS.include?(name) })
        end
        aggregate_failures do
          expect(counted).to eq(Card206::LINKS.map { |l| [{ "target" => l[:target] }] })
          expect(gone).to eq([])
        end
      end
    end

    context "when someone reads the scripts the page loads" do
      it "finds coming_soon_click and keep_me_posted_click in none of them" do
        visit "/"
        scripts = all("script[src]", visible: :all).map { |s| s[:src] }
        still_there = scripts.flat_map do |src|
          Card206::GONE_EVENTS.select { |name| File.read(File.join(SITE, src)).include?(name) }.map { |name| "#{name} in #{src}" }
        end
        aggregate_failures do
          expect(scripts).not_to be_empty
          expect(still_there).to eq([])
        end
      end
    end

    context "when a visitor sets up, installs and follows the download link", browser: true do
      include Card206::Browser
      after { reduce_motion(false) }

      it "keeps counting Set up your loop, the way opened, the copied command and the download, next to the repository link" do
        open_and_listen
        browser.find("[data-testid=hero] [data-hero-start]", text: "Set up your loop").click
        sleep 0.2
        way("zip").find("summary").click
        way("zip").find("a", exact_text: "Open the latest release ↗").click
        sleep 0.2
        way("claude-code").find("summary").click
        copy_command("claude-code")
        expect(own_events).to contain_exactly(
          ["set_up_your_loop_click", { "button" => "hero" }],
          ["install_way_opened", { "way" => "zip" }],
          ["install_download_click", { "way" => "zip" }],
          ["install_step_click", { "way" => "zip", "target" => "latest-release" }], # since 261
          [Card206::EVENT, { "target" => "install-zip" }],
          ["install_way_opened", { "way" => "claude-code" }],
          ["install_command_copied", { "way" => "claude-code" }]
        )
      end
    end
  end
end
