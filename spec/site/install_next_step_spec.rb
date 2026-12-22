# Card 261: whoever opens a way to install on the landing page finds something to
# act on: numbered steps, a button that leads out, and a Copy control next to the
# marketplace name and each command. A team reads the member way first, the
# owners' way second. Texts, colours and spacing come from the approved design,
# version 1797956163-e30f, artboards "Install-261-D-first", "Install-261-D-desktop"
# and "Install-261-D-phone" (Sven, 2026-12-22 17:16; it replaced draft B of 16:59
# after he had walked the own-account way to the end). He waived the spec review
# (17:03), so spec and build come in one go, this file first.
#
# Words the artboards do not have, because they cannot be seen: the name of each
# Copy control ("Copy <value>") and what a screen reader hears ("Copied <value>").
#
# What it does not check: claude.ai itself (menu names, the address of the Plugins
# page), a real screen reader, and that the own-account way works: Sven walked it
# by hand on 2026-12-22; the spec holds only what the walkthrough says about it.
require "json"

module Card261
  # Constants stay in this module, so they do not leak into other spec files (lesson on 112).
  PLUGINS = "https://claude.ai/plugins"
  WALKTHROUGH = "https://github.com/5v3n/loop-and-ship/blob/production/docs/install-walkthrough.md"
  PART_A = "#{WALKTHROUGH}#part-a-owner-adds-loop-and-ship-for-the-whole-organization"
  PART_B = "#{WALKTHROUGH}#part-b-add-loop-and-ship-for-yourself"
  RELEASE = "https://github.com/5v3n/loop-and-ship/releases/latest"
  TEST_RUNS = "https://github.com/5v3n/loop-and-ship-cli-test-runs"
  MARKETPLACE = "5v3n/loop-and-ship"
  # The plugin's folder, and what runs code in it: the steps name the scripts and their number.
  PLUGIN = "plugins/loop-and-ship"
  PLUGIN_URL = "https://github.com/5v3n/loop-and-ship/tree/production/#{PLUGIN}"

  # The link's words while the walkthrough has no screenshots, and from then on (criterion 7; card 82).
  WITHOUT_SCREENSHOTS = "Each step in the walkthrough"
  WITH_SCREENSHOTS = "Each step with a screenshot"

  # The steps every member takes for their own account: the same in the first two ways.
  OWN_ACCOUNT = [
    "1. Open the Plugins page on claude.ai.", "[Open Plugins on claude.ai ↗]",
    "2. Choose Add, then Add marketplace. Enter the repository and start the sync:", "5v3n/loop-and-ship [Copy]",
    "3. Not done yet: this added the marketplace, not the plugin. Claude now shows Loop and Ship. Press the + next " \
    "to it; on a computer it appears only when the pointer is over the row.",
    "4. Claude asks you to confirm, because the plugin contains components that run code: three small scripts, " \
    "two for the flow dashboard and one build script. Confirm.",
    "You are done when Claude says that Loop and Ship was added and is ready to use. It works in every new chat."
  ].freeze

  # What a visitor reads in each open way, line by line: steps with their number,
  # links in brackets where they are buttons, a value with its Copy control.
  READS = {
    "claude-ai-account" => [*OWN_ACCOUNT, WITHOUT_SCREENSHOTS],
    "claude-ai-organization" => [
      "Every member adds it for their own account. No owner needed:", *OWN_ACCOUNT,
      'No "Add marketplace" in the menu? Then your organization has switched it off: ask an owner.',
      "Owners: to give it to every member at once, add it as an organization marketplace. Walkthrough for owners"
    ],
    "claude-code" => [
      "Run these two commands in Claude Code:",
      "/plugin marketplace add 5v3n/loop-and-ship [Copy]", "/plugin install loop-and-ship@loop-and-ship [Copy]"
    ],
    "skills-cli" => [
      "Run this in your project folder:", "npx skills add 5v3n/loop-and-ship [Copy]",
      "It finds the skills and asks which to install and for which agents. Tried by hand with Codex CLI; " \
      "see the test runs. The skills follow the open Agent Skills standard."
    ],
    "zip" => [
      "1. Download loop-and-ship.zip from the latest release.", "[Open the latest release ↗]",
      "2. On claude.ai: Plugins, Add, Upload plugin."
    ]
  }.freeze

  # Every link in the ways, in the order of the page. `target` is what its click
  # reports; the test runs are something to read, not a step, and report none.
  LINKS = [
    { way: "claude-ai-account",      text: "Open Plugins on claude.ai ↗", href: PLUGINS,   target: "plugins" },
    { way: "claude-ai-account",      text: "three small scripts",         href: PLUGIN_URL, target: "plugin-folder" },
    { way: "claude-ai-account",      text: WITHOUT_SCREENSHOTS,           href: PART_B,    target: "walkthrough" },
    { way: "claude-ai-organization", text: "Open Plugins on claude.ai ↗", href: PLUGINS,   target: "plugins" },
    { way: "claude-ai-organization", text: "three small scripts",         href: PLUGIN_URL, target: "plugin-folder" },
    { way: "claude-ai-organization", text: "Walkthrough for owners",      href: PART_A,    target: "walkthrough-owners" },
    { way: "skills-cli",             text: "test runs",                   href: TEST_RUNS, target: nil },
    { way: "zip",                    text: "Open the latest release ↗",   href: RELEASE,   target: "latest-release" }
  ].freeze

  # Every value with a Copy control, in the order of the page.
  COPIES = [
    { way: "claude-ai-account",      value: MARKETPLACE },
    { way: "claude-ai-organization", value: MARKETPLACE },
    { way: "claude-code",            value: "/plugin marketplace add 5v3n/loop-and-ship" },
    { way: "claude-code",            value: "/plugin install loop-and-ship@loop-and-ship" },
    { way: "skills-cli",             value: "npx skills add 5v3n/loop-and-ship" }
  ].freeze

  # The style guide's colours, as a browser reports them.
  INK = "rgb(20, 27, 52)"
  INK_SOFT = "rgb(42, 50, 80)"
  MUTED = "rgb(84, 93, 122)"
  PAPER = "rgb(245, 246, 250)"
  LINE = "rgb(220, 224, 236)"
  GREEN_ON_INK = "rgb(91, 214, 143)"

  # How the parts of an open way look on the artboards.
  LOOKS = [
    { part: "a button that leads out", selector: ".way-body a.go",
      look: { "border-top-width" => "1px", "border-top-style" => "solid", "border-top-color" => GREEN_ON_INK,
              "border-top-left-radius" => "6px", "color" => GREEN_ON_INK, "font-size" => "15px", "font-weight" => "700",
              "padding-top" => "9px", "padding-left" => "16px", "margin-top" => "10px", "text-decoration-line" => "none" } },
    { part: "a value to copy", selector: ".way-body .copy",
      look: { "display" => "flex", "border-top-width" => "1px", "border-top-color" => MUTED,
              "border-top-left-radius" => "6px", "margin-top" => "10px" } },
    { part: "the value itself", selector: ".way-body .copy code",
      look: { "color" => PAPER, "font-size" => "15px", "padding-top" => "9px", "padding-left" => "14px" } },
    { part: "its Copy control", selector: ".way-body .copy button",
      look: { "background-color" => INK_SOFT, "color" => GREEN_ON_INK, "font-size" => "14px", "font-weight" => "700",
              "min-width" => "76px", "border-left-width" => "1px", "border-left-color" => MUTED } },
    { part: "a step", selector: ".way-body ol.steps li",
      look: { "color" => LINE, "font-size" => "16px", "padding-left" => "44px" } },
    { part: "a step's number", selector: ".way-body ol.steps li", pseudo: "::before",
      look: { "width" => "28px", "height" => "28px", "border-top-width" => "1px", "border-top-color" => MUTED,
              "border-top-left-radius" => "50%", "color" => PAPER, "font-size" => "14px", "font-weight" => "700" } },
    { part: "the words Not done yet", selector: ".way-body ol.steps li b",
      look: { "color" => PAPER, "font-weight" => "700" } },
    { part: "the plus drawn as a small button", selector: ".way-body .plus",
      look: { "width" => "22px", "height" => "22px", "border-top-width" => "1px", "border-top-color" => MUTED,
              "border-top-left-radius" => "6px", "background-color" => INK_SOFT, "color" => PAPER,
              "font-size" => "17px", "font-weight" => "700" } },
    { part: "the line that says when it is done, under the steps' text", selector: ".way-body ol.steps + p",
      look: { "margin-top" => "16px", "margin-left" => "44px", "color" => LINE, "font-size" => "16px" } },
    { part: "the line for owners, set apart", selector: ".way-body .owners",
      look: { "border-top-width" => "1px", "border-top-style" => "dashed", "border-top-color" => MUTED,
              "padding-top" => "14px", "margin-top" => "14px", "font-size" => "15px" } }
  ].freeze

  # Reads an open way's body as READS writes it.
  READ_WAY = <<~JS
    (() => {
      const body = document.querySelector("#start details[data-install-way='%s'] .way-body");
      const tidy = (s) => s.replace(/\\s+/g, ' ').trim();
      const lines = [];
      const copy = (box) => tidy(box.querySelector('code').textContent) + ' [' + tidy(box.querySelector('button').textContent) + ']';
      const block = (el, number) => {
        const rest = el.cloneNode(true);
        rest.querySelectorAll('.copy, a.go').forEach((part) => part.remove());
        lines.push((number ? number + '. ' : '') + tidy(rest.textContent));
        el.querySelectorAll('.copy, a.go').forEach((part) => {
          lines.push(part.matches('.copy') ? copy(part) : '[' + tidy(part.textContent) + ']');
        });
      };
      for (const el of body.children) {
        if (el.matches('ol')) Array.from(el.children).forEach((li, i) => block(li, i + 1));
        else if (el.matches('.copy')) lines.push(copy(el));
        else block(el);
      }
      return lines;
    })()
  JS

  module_function

  def file(name) = File.read(File.join(ROOT, name), encoding: "UTF-8")
  def squish(text) = text.gsub(/\s+/, " ").strip
  def readme_install = file("README.md")[/^## Install\n(.*?)(?=^## )/m, 1].to_s
  def readme_way(name) = readme_install.lines.find { |l| l.start_with?("- **#{name}**") }.to_s
  def walkthrough = file("docs/install-walkthrough.md")
  def walkthrough_row(name) = walkthrough.lines.find { |l| l.start_with?("| #{name} |") }.to_s
  def part_b = walkthrough[/^## Part B[^\n]*\n(.*?)(?=^## )/m, 1].to_s
  def screenshots? = part_b.match?(/!\[[^\]]*\]\([^)]+\)|<img\b/)

  # Whether the words stand in the text in this order.
  def in_order?(text, words)
    from = 0
    words.all? { |word| (at = text.index(word, from)) && (from = at + word.size) }
  end

  # What the browser examples share.
  module Browser
    def driver = browser.driver

    def open_page(width = 1280, height = 900)
      driver.browser.page.command("Browser.grantPermissions", permissions: %w[clipboardReadWrite clipboardSanitizedWrite],
                                                                        browserContextId: driver.browser.page.context_id)
      open_page_at(width, height)
      driver.execute_script(<<~JS)
        window.__captured = [];
        window.posthog.on('eventCaptured', (e) => window.__captured.push({ event: e.event, properties: e.properties || {} }));
        window.addEventListener('click', (e) => {
          if (e.target.closest && e.target.closest('a[href^="https://"]')) e.preventDefault();
        }, true);
      JS
    end

    def named(event)
      driver.evaluate_script("window.__captured").select { |e| e["event"] == event }.map { |e| e["properties"].slice("way", "target") }
    end

    def way(key) = browser.find("#start details[data-install-way='#{key}']")
    def open_way(key) = way(key).find("summary").click
    def open_all_ways = Card261::READS.each_key { |key| open_way(key) }

    # The Copy control next to a value.
    def copy_control(key, value)
      way(key).all(".copy").find { |box| box.find("code").text == value }&.find("button") or raise "no Copy control next to #{value} in #{key}"
    end

    def clipboard = driver.evaluate_async_script("navigator.clipboard.readText().then(arguments[0], (e) => arguments[0]('unreadable: ' + e))")

    # Puts a known text on the clipboard and reads it back, so a clipboard the spec cannot read never looks like a copy.
    def empty_clipboard
      driver.evaluate_async_script("navigator.clipboard.writeText('nothing copied yet').then(() => arguments[0](true), (e) => arguments[0]('' + e))")
      raise "the spec cannot read the clipboard: #{clipboard}" unless clipboard == "nothing copied yet"
    end

    # What a screen reader is told without the focus moving: the page's status regions.
    def announced = driver.evaluate_script("Array.from(document.querySelectorAll('#start [role=status]')).map((el) => el.textContent.trim()).join(' ').trim()")

    def wait_for(seconds = 5)
      deadline = Time.now + seconds
      sleep 0.05 until (result = yield) || Time.now > deadline
      result
    end

    def look(selector, pseudo, properties)
      driver.evaluate_script(<<~JS)
        (() => {
          const el = document.querySelector("#start #{selector}");
          if (!el) return null;
          const style = getComputedStyle(el, #{pseudo ? "'#{pseudo}'" : 'null'});
          return Object.fromEntries(#{properties.to_json}.map((p) => [p, style.getPropertyValue(p)]));
        })()
      JS
    end
  end
end

RSpec.describe "261 - Install ways: a next step to click or copy", story: "261" do
  describe "1. Each way, once open, reads and looks as on the artboard" do
    context "when a visitor opens a way", browser: true do
      include Card261::Browser

      Card261::READS.each do |key, lines|
        it "reads the steps, buttons and Copy controls of #{key} in the words of the design" do
          open_page
          open_way(key)
          expect(driver.evaluate_script(format(Card261::READ_WAY, key))).to eq(lines)
        end
      end

      Card261::LOOKS.each do |ex|
        it "sees #{ex[:part]} in the colours and sizes of the design" do
          open_page
          open_all_ways
          expect(look(ex[:selector], ex[:pseudo], ex[:look].keys)).to eq(ex[:look])
        end
      end
    end

    context "when a visitor follows a link in a way" do
      it "is led to the Plugins page, the plugin's folder, the matching part of the walkthrough, the test runs or the latest release" do
        visit "/"
        found = all("#start details a", visible: :all).map do |a|
          { way: a.ancestor("details", visible: :all)["data-install-way"], text: Card261.squish(a.text(:all)), href: a[:href] }
        end
        expect(found).to eq(Card261::LINKS.map { |l| l.slice(:way, :text, :href) })
      end

      # Sven, 2026-12-22 17:34; the artboards do not say where a link opens.
      it "keeps the steps in view: every link out of a way opens in a new tab, which gets no hold on this page" do
        visit "/"
        opens = all("#start details a", visible: :all).map { |a| [Card261.squish(a.text(:all)), a[:target], a[:rel].to_s.split] }
        expect(opens).to eq(Card261::LINKS.map { |l| [l[:text], "_blank", ["noopener"]] })
      end

      it "lands on a part the walkthrough really has" do
        anchors = Card261.walkthrough.scan(/^##+ (.+)$/).flatten.map { |h| h.downcase.gsub(/[^\w\s-]/, "").tr(" ", "-") }
        expect(anchors).to include(Card261::PART_A[/#(.+)/, 1], Card261::PART_B[/#(.+)/, 1])
      end

      it "finds in the plugin's folder the scripts the step names: two for the flow dashboard and one build script" do
        code = Dir.glob("**/*", base: File.join(ROOT, Card261::PLUGIN)).reject { |f| f.start_with?("evals/") }
                  .select { |f| File.file?(File.join(ROOT, Card261::PLUGIN, f)) && !%w[.md .json].include?(File.extname(f)) }
        expect(code.map { |f| [f[%r{skills/\w+/([\w-]+)/}, 1], File.basename(f)] })
          .to contain_exactly(%w[flow-dashboard flow.py], %w[flow-dashboard storymap.py], %w[rails-render-hosting render-build.sh])
      end
    end
  end

  describe "2. Copy puts the value on the clipboard and says so", browser: true do
    include Card261::Browser

    context "when a visitor clicks Copy" do
      Card261::COPIES.each do |ex|
        it "has \"#{ex[:value]}\" from #{ex[:way]} on the clipboard" do
          open_page
          empty_clipboard
          open_way(ex[:way])
          copy_control(ex[:way], ex[:value]).click
          wait_for { clipboard != "nothing copied yet" }
          expect(clipboard).to eq(ex[:value])
        end
      end

      it "reads \"Copied\" on that control alone, in ink on green, and \"Copy\" again after a moment" do
        open_page
        open_way("claude-code")
        first, second = Card261::COPIES.select { |c| c[:way] == "claude-code" }.map { |c| copy_control(c[:way], c[:value]) }
        first.click
        aggregate_failures do
          expect(wait_for { first.text == "Copied" }).to be(true)
          expect(second.text).to eq("Copy")
          expect(first.style("background-color", "color")).to eq("background-color" => Card261::GREEN_ON_INK, "color" => Card261::INK)
          sleep 1
          expect(first.text).to eq("Copied"), "it stays long enough to be read"
          expect(wait_for { first.text == "Copy" }).to be(true)
        end
      end
    end

    context "when a visitor uses the keyboard" do
      %i[enter space].each do |key|
        it "copies with the #{key} key, and the focus stays on the control, inside a ring that can be seen" do
          open_page
          empty_clipboard
          open_way("skills-cli")
          control = copy_control("skills-cli", "npx skills add 5v3n/loop-and-ship")
          way("skills-cli").find("summary").send_keys(:tab)
          on_control = driver.evaluate_script("document.activeElement === document.querySelector(\"[data-install-way='skills-cli'] .copy button\")")
          ring = control.style("outline-style", "outline-width", "outline-offset")
          control.send_keys(key)
          wait_for { clipboard != "nothing copied yet" }
          aggregate_failures do
            expect(on_control).to be(true), "Tab leads from the way to its Copy control"
            expect(ring["outline-style"]).to eq("solid")
            # The box around value and control cuts off what lies outside it, so the ring lies inside.
            expect(ring["outline-offset"].to_f).to be <= -ring["outline-width"].to_f
            expect(clipboard).to eq("npx skills add 5v3n/loop-and-ship")
            expect(driver.evaluate_script("document.activeElement.closest('.copy') !== null")).to be(true)
          end
        end
      end
    end

    context "when a visitor listens with a screen reader" do
      it "finds each control named after what it copies" do
        open_page
        open_all_ways
        names = browser.all("#start .copy button").map { |b| b["aria-label"] || b.text }
        expect(names).to eq(Card261::COPIES.map { |c| "Copy #{c[:value]}" })
      end

      it "hears what was copied, and heard nothing before" do
        open_page
        open_way("claude-ai-account")
        before = announced
        regions = driver.evaluate_script("document.querySelectorAll('#start [role=status]').length")
        copy_control("claude-ai-account", Card261::MARKETPLACE).click
        aggregate_failures do
          expect(regions).to be >= 1
          expect(before).to eq("")
          expect(wait_for { announced == "Copied #{Card261::MARKETPLACE}" }).to be(true), "heard: #{announced.inspect}"
        end
      end
    end

    context "when the browser does not let the page copy" do
      it "does not claim it did: the value is selected to copy by hand, and nothing is counted" do
        open_page
        open_way("claude-ai-account")
        driver.execute_script("navigator.clipboard.writeText = () => Promise.reject(new Error('not allowed'))")
        control = copy_control("claude-ai-account", Card261::MARKETPLACE)
        control.click
        aggregate_failures do
          expect(wait_for { driver.evaluate_script("window.getSelection().toString()") == Card261::MARKETPLACE }).to be(true)
          expect(control.text).to eq("Copy")
          expect(announced).to eq("")
          expect(named("install_copy")).to eq([])
        end
      end
    end
  end

  # What the second way reads, line by line, is part of 1; here only the order that matters.
  describe "3. For a team the member way comes first" do
    context "when a member of a team opens the second way" do
      it "reads the member's four steps and when they are done, then the line for a switched-off menu, and last the line for owners" do
        visit "/"
        text = Card261.squish(find("#start details[data-install-way='claude-ai-organization'] .way-body", visible: :all).text(:all))
        words = ["Every member adds it for their own account", "Open the Plugins page", "start the sync:",
                 "Not done yet:", "Claude asks you to confirm", "You are done when", "switched it off: ask an owner", "Owners: to give it to every member at once", "Walkthrough for owners"]
        aggregate_failures do
          expect(Card261.in_order?(text, words)).to be(true), "reads: #{text}"
          expect(text).to end_with("Walkthrough for owners")
        end
      end
    end
  end

  describe "4. The ways start closed; an open way is recognisably open in a wide and in a narrow window", browser: true do
    include Card261::Browser

    [{ width: 2100, height: 1200 }, { width: 375, height: 812 }].each do |window|
      context "when the window is #{window[:width]} px wide" do
        it "shows all ways closed with a plus, then the open one with a minus and its next step in view of the row, nothing cut off" do
          open_page(window[:width], window[:height])
          sign = ->(key) { driver.evaluate_script("getComputedStyle(document.querySelector(\"[data-install-way='#{key}'] .toggle\"), '::before').content") }
          closed = Card261::READS.keys.map { |key| [way(key)[:open], sign.call(key)] }
          open_all_ways
          open = Card261::READS.keys.map { |key| sign.call(key) }
          parts = driver.evaluate_script(<<~JS)
            Array.from(document.querySelectorAll('#start .way-body .go, #start .way-body .copy, #start .way-body .copy button')).map((el) => {
              const box = el.getBoundingClientRect();
              const row = el.closest('details').getBoundingClientRect();
              return { shown: box.width > 0 && box.height > 0, inside: box.left >= row.left - 0.5 && box.right <= row.right + 0.5 };
            })
          JS
          aggregate_failures do
            expect(closed).to all(satisfy { |open_state, s| !open_state && s == '"+"' })
            expect(open).to all(eq("\"\u2212\""))
            expect(parts.size).to eq(3 + (Card261::COPIES.size * 2))
            expect(parts).to all(eq("shown" => true, "inside" => true))
            expect(driver.evaluate_script("document.documentElement.scrollWidth")).to be <= window[:width]
          end
        end
      end
    end

    it "uses the whole width of a phone for an open way, as on the artboard" do
      open_page(375, 812)
      open_way("claude-ai-organization")
      expect(look(".way-body", nil, %w[padding-right])).to eq("padding-right" => "0px")
    end
  end

  describe "5. Clicks on the steps and on Copy are counted with their way", browser: true do
    include Card261::Browser

    context "when a visitor clicks a link that leads to the next step" do
      it "counts install_step_click with the way and the target, and none for the test runs" do
        counted = Card261::LINKS.map do |link|
          open_page
          open_way(link[:way])
          way(link[:way]).find("a", exact_text: link[:text]).click
          sleep 0.2
          named("install_step_click")
        end
        expect(counted).to eq(Card261::LINKS.map { |l| l[:target] ? [{ "way" => l[:way], "target" => l[:target] }] : [] })
      end
    end

    context "when a visitor clicks Copy" do
      it "counts install_copy once with the way, and not as a command copied by hand" do
        counted = Card261::COPIES.map do |ex|
          open_page
          open_way(ex[:way])
          copy_control(ex[:way], ex[:value]).click
          wait_for(2) { named("install_copy").any? }
          [named("install_copy"), named("install_command_copied")]
        end
        expect(counted).to eq(Card261::COPIES.map { |c| [[{ "way" => c[:way] }], []] })
      end
    end

    # Sven, 2026-12-22 17:34. The English sentence, word for word, is in the spec of 207.
    context "when a visitor reads in the privacy notice what is counted" do
      it "finds the copied marketplace name next to the commands, in English and in German" do
        visit "/privacy.html"
        text = Card261.squish(page.text)
        aggregate_failures do
          expect(text).to include("when you copy a command or the marketplace name, or click its download link; it never reads what you copy.")
          expect(text).to include("wann Sie einen Befehl oder den Namen des Marketplace kopieren oder den Download-Link anklicken; sie liest nie, was Sie kopieren.")
        end
      end
    end

    context "when a visitor opens a way" do
      it "still counts install_way_opened" do
        open_page
        open_way("claude-ai-organization")
        sleep 0.2
        expect(named("install_way_opened")).to eq([{ "way" => "claude-ai-organization" }])
      end
    end
  end

  describe "6. README and install walkthrough name the same steps as the page" do
    # The steps Sven walked on 2026-12-22, and no section names the Plugins page no longer has.
    let(:steps) do
      [Card261::PLUGINS, "Add marketplace", "5v3n/loop-and-ship", "start the sync", "Not done yet", "**+**",
       "only when the pointer is over the row", "confirm", "three small scripts", "added and is ready to use"]
    end
    let(:gone) { /Add from a repository|From your marketplaces|Your plugins/ }

    context "when someone installs for their own account" do
      it "finds in both the Plugins page, the sync, the plus under the pointer, the question about code and the end, in this order" do
        aggregate_failures do
          expect(Card261.in_order?(Card261.readme_install[/^### Your own claude\.ai account.*?(?=^### )/m].to_s, steps)).to be(true), "README"
          expect(Card261.in_order?(Card261.part_b, steps)).to be(true), "walkthrough, Part B"
          expect(Card261.readme_install.scan(gone)).to eq([])
          expect(Card261.walkthrough.scan(gone)).to eq([])
        end
      end
    end

    context "when a member of a team reads the second way" do
      it "reads in both that every member adds it for their own account, before what an owner can do" do
        readme = Card261.readme_way("Your team or organization on claude.ai")
        row = Card261.walkthrough_row("Your team or organization on claude.ai")
        aggregate_failures do
          expect(Card261.in_order?(readme, ["every member adds it for their own account", "no owner needed", "ask an owner", "To give it to every member at once"])).to be(true), "README: #{readme}"
          expect(Card261.in_order?(row, ["every member: Part B, then Part C", "an owner, for everyone at once: Part A"])).to be(true), "walkthrough: #{row}"
          expect(Card261.part_b).to include("switched it off: ask an owner")
        end
      end
    end

    context "when someone looks up in the walkthrough who does what" do
      it "finds the member of an organization first, with Part B, and the owner after that" do
        table = Card261.walkthrough[/^Who does what:\n\n(.*?)\n\n/m, 1].to_s.lines
        member = table.index { |l| l.start_with?("| Member of a Claude Team or Enterprise organization") }
        owner = table.index { |l| l.start_with?("| Owner of") }
        aggregate_failures do
          expect(member).not_to be_nil
          expect(owner).to be > member.to_i
          expect(table[member.to_i]).to include("Part B, then Part C")
        end
      end
    end
  end

  # The words change with 82 (install walkthrough: screenshots), not before.
  describe "7. The link promises screenshots only once the walkthrough shows them" do
    context "when a visitor reads the link below the own-account steps" do
      it "reads \"#{Card261::WITHOUT_SCREENSHOTS}\" until Part B has screenshots, then \"#{Card261::WITH_SCREENSHOTS}\"" do
        visit "/"
        link = all("#start details[data-install-way='claude-ai-account'] a", visible: :all).last
        words = Card261.screenshots? ? Card261::WITH_SCREENSHOTS : Card261::WITHOUT_SCREENSHOTS
        expect(link.text(:all)).to eq(words)
      end
    end
  end

  describe "8. The walkthrough says when the own-account way was tried" do
    context "when someone looks up when each way was last tried" do
      it "finds 2026-12-22 with release 1.1.1 for the own account, and only three ways not tried since the repository is public" do
        aggregate_failures do
          expect(Card261.walkthrough_row("Your own claude.ai account").split("|").map(&:strip).last(2).first).to start_with("2026-12-22 (Sven, with v1.1.1")
          expect(Card261.walkthrough).to include("the other three were last tried while the repository was private")
        end
      end
    end
  end
end
