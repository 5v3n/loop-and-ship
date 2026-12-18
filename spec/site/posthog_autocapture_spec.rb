# Card 89: PostHog counts clicks across the whole landing page and how far
# visitors scroll, still without cookies. Refined with Sven in the control room on
# 2026-12-18. The page has no form field (Keep me posted is a mail link), so
# nothing typed can reach PostHog; a later form brings its own check (Sven, 17:45).
#
# The behaviour examples run posthog-js in headless Chrome (browser: true) and
# read the events it captures, before they would be sent. Every request to
# PostHog is blocked (spec_helper), so no example counts in the real project.
RSpec.describe "89 - Landing page: count clicks with PostHog autocapture", story: "89" do
  context "in the browser", browser: true do
    def driver = browser.driver

    # Opens the page and records every event posthog-js captures from then on.
    def open_and_listen
      driver.browser.network.clear_traffic
      open_page_at(1280, 900)
      driver.execute_script(<<~JS)
        window.__captured = [];
        window.posthog.on('eventCaptured', (e) => window.__captured.push({ event: e.event, properties: e.properties || {} }));
      JS
    end

    def captured = driver.evaluate_script("window.__captured")
    def named(event) = captured.select { |e| e["event"] == event }

    def leave_page
      driver.execute_script("window.dispatchEvent(new Event('pagehide'))")
      sleep 0.3
    end

    context "when someone clicks around the page" do
      it "counts a click on any link or button, with its text" do
        open_and_listen
        browser.find(".bar nav a", text: "How it works").click
        clicks = named("$autocapture").select { |e| e["properties"]["$event_type"] == "click" }
        expect(clicks.map { |e| e["properties"]["$el_text"] }).to include("How it works")
      end

      it "still stores nothing in the browser: no cookies, no local or session storage" do
        open_and_listen
        browser.find(".bar nav a", text: "How it works").click
        driver.execute_script("window.scrollTo(0, document.body.scrollHeight)")
        leave_page
        aggregate_failures do
          expect(driver.evaluate_script("window.posthog.config.cookieless_mode")).to eq("always")
          expect(driver.evaluate_script("document.cookie")).to eq("")
          expect(driver.evaluate_script("localStorage.length")).to eq(0)
          expect(driver.evaluate_script("sessionStorage.length")).to eq(0)
        end
      end
    end

    context "when someone scrolls to the end and leaves the page" do
      it "sends how far the page was scrolled" do
        open_and_listen
        driver.execute_script("window.scrollTo(0, document.body.scrollHeight)")
        sleep 0.5
        leave_page
        leave = named("$pageleave").last
        expect(leave&.dig("properties", "$prev_pageview_max_scroll_percentage")).to be >= 0.95
      end
    end

    context "when someone clicks the links the launch dashboard counts" do
      it "still sends Coming soon and Keep me posted under their names" do
        open_and_listen
        browser.find("[data-coming-soon]", match: :first).click
        browser.find("[data-soon-close]", match: :first).click
        browser.find("#start [data-keep-posted]", match: :first).click
        aggregate_failures do
          expect(named("coming_soon_click").first&.dig("properties", "target")).not_to be_nil
          expect(named("keep_me_posted_click").first&.dig("properties", "from")).not_to be_nil
        end
      end
    end

    context "while the specs run" do
      it "sends nothing to PostHog: every request is blocked" do
        open_and_listen
        browser.find(".bar nav a", text: "How it works").click
        leave_page
        to_posthog = driver.browser.network.traffic.select { |x| x.request&.url.to_s.match?(POSTHOG_HOSTS) }
        aggregate_failures do
          expect(to_posthog).not_to be_empty, "posthog-js tried to send nothing, so the block was not tested"
          expect(to_posthog.reject(&:blocked?).map { |x| x.request.url }).to eq([])
        end
      end
    end
  end

  context "when someone reads the privacy notice" do
    it "says the page counts page views, clicks on the page and how far it is scrolled" do
      visit "/privacy.html"
      aggregate_failures do
        expect(page).to have_text(
          "To learn whether people want to use Loop and Ship before its repository is public, and which parts " \
          "of the page they use, this page counts page views, clicks on the page (among them clicks on links " \
          "that lead to the repository, which open a \"Coming soon\" note instead, and on \"Keep me posted\") " \
          "and how far the page is scrolled. It never sends what you type into a field."
        )
        expect(page).to have_text(
          "It counts page views, clicks and how far the page is scrolled with PostHog, without cookies (see below)."
        )
        expect(page).not_to have_text("clicks on a few links")
      end
    end
  end
end
