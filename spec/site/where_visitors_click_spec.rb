# Card 197: every click on a "Set up your loop" button tells PostHog where the
# visitor was: which button (the header's, which stays in reach since 160; the
# hero's; the one at the end), the section in view (a fixed id, its heading as it
# reads at the click, and its position in the order of the page) and how far the
# page was scrolled, in percent. Refined with Sven in the control room on
# 2026-12-19; it reports the sections of 193 (the next frontier is faster
# decisions). Read in PostHog first; the launch dashboard is card 200.
#
# Card 247 (landing page and README: positioning and hero; design version
# 1797870004-d528) changed the sections: the chat, one card's round and the two loops
# are sections of their own, and the three levers stand in one section, "levers",
# with lever-1 to lever-3 as ids inside it. A click reports the section, "levers".
# The list below and the examples that scrolled to a single lever changed with it.
#
# The section in view is the one under the middle of the window. The examples run
# posthog-js in headless Chrome (browser: true) and read the events it captures
# before they would be sent; every request to PostHog is blocked (spec_helper).

# The sections of the page in the order a visitor scrolls past them; the
# position a click reports is the place in this list, counted from 1. In a module,
# so the constant does not leak into other spec files (lesson on 112).
module Card197
  SECTIONS = [
    { id: "top",        heading: "Build at AI speed. Stay in control without the long waits." }, # card 247, as the next five
    { id: "slow-part",  heading: "Building is no longer the slow part" },
    { id: "thread",     heading: "These meetings could have been a group chat" },
    { id: "lap",        heading: "One card, one lap of the loop" },
    { id: "loops",      heading: "Every iteration improves your product. And the way you build it." },
    { id: "levers",     heading: "Three ways your decisions get faster" },
    { id: "waits",      heading: "See what your cards wait for" },
    { id: "proof",      heading: "This page was built the same way" },
    { id: "playbook",   heading: "Works with Anthropic's AI-native SDLC playbook, and takes on the bottleneck it describes" },
    { id: "start",      heading: "Set up your loop. And ship." }
  ].freeze
end

RSpec.describe "197 - Landing page: where visitors click Set up your loop", story: "197" do
  context "when a chat reads the page" do
    it "finds every section with its fixed id, in the order of the page" do
      visit "/"
      expect(all("main > section", visible: :all).map { |s| s[:id] }).to eq(Card197::SECTIONS.map { |s| s[:id] })
    end
  end

  context "in the browser", browser: true do
    def driver = browser.driver

    # Reduced motion makes scrolling and the jump to #start instant; reset after
    # each example, because all browser examples share one Chrome.
    def reduce_motion(on)
      features = on ? [{ name: "prefers-reduced-motion", value: "reduce" }] : []
      driver.browser.page.command("Emulation.setEmulatedMedia", features: features)
    end

    after { reduce_motion(false) }

    # Two frames and a moment, so scroll handlers and IntersectionObservers have run.
    def settle
      driver.evaluate_async_script(<<~JS)
        const done = arguments[0];
        requestAnimationFrame(() => requestAnimationFrame(() => setTimeout(() => done(true), 150)));
      JS
    end

    # Opens the page and records every event posthog-js captures from then on.
    def open_and_listen
      reduce_motion(true)
      open_page_at(1280, 900)
      driver.execute_script(<<~JS)
        window.__captured = [];
        window.posthog.on('eventCaptured', (e) => window.__captured.push({ event: e.event, properties: e.properties || {} }));
      JS
      settle
    end

    def captured = driver.evaluate_script("window.__captured")
    def named(event) = captured.select { |e| e["event"] == event }

    def scroll_to(y)
      driver.execute_script("window.scrollTo({ top: #{y}, behavior: 'instant' })")
      settle
    end

    # Sections are found by their place on the page, not by their id, so the
    # examples tell a missing id from a missing click.
    def section_js(id) = "document.querySelectorAll('main > section')[#{Card197::SECTIONS.index { |s| s[:id] == id }}]"

    # Scrolls so the top of section `id` sits `above` pixels above the middle of
    # the window (a negative value: below it).
    def put_top_of(id, above:)
      top = driver.evaluate_script("#{section_js(id)}.getBoundingClientRect().top + window.scrollY")
      middle = driver.evaluate_script("window.innerHeight") / 2
      scroll_to(top - middle + above)
    end

    # Scrolls the end's button into the middle of the window.
    def bring_end_button_into_middle
      driver.execute_script("#{section_js('playbook')}.querySelector('a.button').scrollIntoView({ block: 'center', behavior: 'instant' })")
      settle
    end

    # How far the page is scrolled, in percent, as a reader of the numbers would compute it.
    def scrolled_percent_now
      driver.evaluate_script("Math.round(window.scrollY / (document.documentElement.scrollHeight - window.innerHeight) * 100)")
    end

    def button(which)
      {
        "header" => -> { browser.find(".site-header .header-start", text: "Set up your loop") },
        "hero" => -> { browser.find("[data-testid=hero] [data-hero-start]", text: "Set up your loop") },
        "end" => -> { browser.all("main > section")[Card197::SECTIONS.index { |s| s[:id] == "playbook" }].find("a.button", text: "Set up your loop") }
      }.fetch(which).call
    end

    # Clicks a button and returns what PostHog captured for it, plus the scroll
    # depth right before the click.
    def click_set_up_your_loop(which)
      percent = scrolled_percent_now
      button(which).click
      settle
      [named("set_up_your_loop_click").last&.fetch("properties"), percent]
    end

    def where(id)
      index = Card197::SECTIONS.index { |s| s[:id] == id }
      { "section_id" => id, "section_heading" => Card197::SECTIONS[index][:heading], "section_position" => index + 1 }
    end

    def expect_click(props, button:, section:, percent:)
      aggregate_failures do
        expect(props).not_to be_nil, "no set_up_your_loop_click was captured"
        expect(props&.slice("button", "section_id", "section_heading", "section_position"))
          .to eq({ "button" => button }.merge(where(section)))
        expect(props&.fetch("scroll_percent", nil)).to be_within(1).of(percent)
      end
    end

    context "when someone clicks Set up your loop in the hero, before scrolling" do
      it "sends the hero's button, the first section and 0 percent" do
        open_and_listen
        props, percent = click_set_up_your_loop("hero")
        expect(percent).to eq(0)
        expect_click(props, button: "hero", section: "top", percent: 0)
      end
    end

    context "when someone clicks Set up your loop in the header, halfway down the page" do
      it "sends the header's button, the section under the middle of the window and how far the page was scrolled" do
        open_and_listen
        put_top_of("levers", above: 40)
        props, percent = click_set_up_your_loop("header")
        expect_click(props, button: "header", section: "levers", percent: percent)
      end
    end

    context "when someone clicks Set up your loop at the end" do
      it "sends the end's button and the playbook section" do
        open_and_listen
        bring_end_button_into_middle
        props, percent = click_set_up_your_loop("end")
        expect_click(props, button: "end", section: "playbook", percent: percent)
      end
    end

    context "when two sections are in the window at the click" do
      [
        { top_of: "levers",  above_the_middle: 40,  counts: "levers" },
        { top_of: "levers",  above_the_middle: -40, counts: "loops" },
        { top_of: "proof",   above_the_middle: 40,  counts: "proof" },
        { top_of: "proof",   above_the_middle: -40, counts: "waits" }
      ].each do |ex|
        side = ex[:above_the_middle].positive? ? "above" : "below"
        it "counts #{ex[:counts]} when the top of #{ex[:top_of]} is #{ex[:above_the_middle].abs} px #{side} the middle of the window" do
          open_and_listen
          put_top_of(ex[:top_of], above: ex[:above_the_middle])
          props, = click_set_up_your_loop("header")
          expect(props&.slice("section_id", "section_position")).to eq(where(ex[:counts]).slice("section_id", "section_position"))
        end
      end
    end

    context "when a heading reads differently at the click" do
      it "sends the heading as it reads then, and the same id" do
        open_and_listen
        driver.execute_script("#{section_js('levers')}.querySelector('h2').textContent = 'Three ways to decide faster'")
        put_top_of("levers", above: 40)
        props, = click_set_up_your_loop("header")
        expect(props&.slice("section_id", "section_heading")).to eq("section_id" => "levers", "section_heading" => "Three ways to decide faster")
      end
    end

    context "when PostHog counts the click as before" do
      it "still counts it as a click on the page, and stores nothing in the browser" do
        open_and_listen
        click_set_up_your_loop("hero")
        clicks = named("$autocapture").select { |e| e["properties"]["$event_type"] == "click" }
        aggregate_failures do
          expect(clicks.map { |e| e["properties"]["$el_text"] }).to include("Set up your loop")
          expect(driver.evaluate_script("window.posthog.config.cookieless_mode")).to eq("always")
          expect(driver.evaluate_script("document.cookie")).to eq("")
          expect(driver.evaluate_script("localStorage.length")).to eq(0)
          expect(driver.evaluate_script("sessionStorage.length")).to eq(0)
        end
      end
    end
  end
end
