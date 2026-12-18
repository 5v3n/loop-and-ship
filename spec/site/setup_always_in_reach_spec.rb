# Card 160: once the hero's "Set up your loop" button has scrolled out of view,
# the header sticks to the top and shows a smaller green "Set up your loop", so a
# visitor convinced by the hero can start from anywhere on the page. Design draft 1
# approved by Sven on 2026-12-18 09:55, version 1797583979-b42b, artboards
# "160 - Draft 1" (desktop and phone) on the 150 canvas.
#
# Measured in headless Chrome (browser: true): sticking, rows and jump targets
# are layout only a browser shows. Scrolling is instant (reduced motion), so the
# examples never wait for a smooth scroll.
RSpec.describe "160 - Landing page: set up your loop always in reach", story: "160", browser: true do
  def driver = browser.driver

  desktop = [1280, 900]
  phone = [390, 844]
  green = "rgb(10, 127, 69)"   # --green, the main button
  line = "rgb(220, 224, 236)"  # --line
  paper = "rgb(245, 246, 250)" # --paper

  # Everything the examples look at, in one read. `shown` means a person sees it
  # and a screen reader reads it: rendered, not invisible, not transparent, not
  # inside aria-hidden or inert.
  def measure_js = <<~JS
    (() => {
      const header = document.querySelector("body > header");
      const box = (el) => { const r = el.getBoundingClientRect(); return { top: r.top, bottom: r.bottom, left: r.left, right: r.right, height: r.height }; };
      const shown = (el) => !!el && el.checkVisibility({ visibilityProperty: true, opacityProperty: true }) && !el.closest("[aria-hidden=true], [inert]");
      const button = [...header.querySelectorAll("a")].find((a) => a.textContent.trim() === "Set up your loop");
      const hero = [...document.querySelectorAll("[data-testid=hero] a")].find((a) => a.textContent.trim() === "Set up your loop");
      const nav = document.querySelector("nav[aria-label=Main]");
      const navLinks = [...nav.querySelectorAll("a")];
      const hs = getComputedStyle(header);
      const bs = button ? getComputedStyle(button) : null;
      const hb = box(header);
      return {
        scroll_y: window.scrollY,
        window_height: window.innerHeight,
        header: hb,
        header_line_width: parseFloat(hs.borderBottomWidth),
        header_line_color: hs.borderBottomColor,
        header_line_style: hs.borderBottomStyle,
        header_background: hs.backgroundColor,
        button_exists: !!button,
        button_shown: shown(button),
        button: button ? box(button) : null,
        button_href: button ? button.getAttribute("href") : null,
        button_background: bs ? bs.backgroundColor : null,
        button_transition: bs ? bs.transitionDuration : null,
        button_animation: bs ? bs.animationName : null,
        hero_button: box(hero),
        mark_shown: shown(header.querySelector(".brand-mark")),
        mark: box(header.querySelector(".brand-mark")),
        name_shown: shown(header.querySelector(".brand-name")),
        nav_shown: shown(nav) && navLinks.some((a) => shown(a)),
        nav: box(nav),
        nav_links_in_header_row: navLinks.filter((a) => {
          if (!shown(a)) return false;
          const r = a.getBoundingClientRect();
          return r.bottom > hb.top && r.top < hb.bottom;
        }).length
      };
    })()
  JS

  def measure = driver.evaluate_script(measure_js)

  # Reduced motion makes scrolling and jumps instant; reset after each example,
  # because all browser examples share one Chrome.
  def reduce_motion(on)
    features = on ? [{ name: "prefers-reduced-motion", value: "reduce" }] : []
    driver.browser.page.command("Emulation.setEmulatedMedia", features: features)
  end

  after { reduce_motion(false) }

  def open_at(size)
    reduce_motion(true)
    open_page_at(*size)
    settle
  end

  # Two frames and a moment, so scroll handlers and IntersectionObservers have run.
  def settle
    driver.evaluate_async_script(<<~JS)
      const done = arguments[0];
      requestAnimationFrame(() => requestAnimationFrame(() => setTimeout(() => done(true), 150)));
    JS
  end

  def scroll_to(y)
    driver.execute_script("window.scrollTo({ top: #{y}, behavior: 'instant' })")
    settle
  end

  # Positions on the page, in the reading order of a visitor.
  def hero_button_bottom_on_page
    driver.evaluate_script(<<~JS)
      (() => {
        const hero = [...document.querySelectorAll("[data-testid=hero] a")].find((a) => a.textContent.trim() === "Set up your loop");
        return hero.getBoundingClientRect().bottom + window.scrollY;
      })()
    JS
  end

  def section_top_on_page(id) = driver.evaluate_script("document.getElementById('#{id}').getBoundingClientRect().top + window.scrollY")

  # The hero's button in the middle of the window: still in view.
  def scroll_hero_button_into_middle
    scroll_to([hero_button_bottom_on_page - (measure["window_height"] / 2), 0].max)
  end

  # The hero's button well above the window: out of view.
  def scroll_past_hero_button = scroll_to(hero_button_bottom_on_page + 200)

  # Who has the keyboard focus after each Tab, starting from the logo.
  def tab_order_from_logo(steps)
    driver.execute_script("document.querySelector('body > header .brand').focus({ preventScroll: true })")
    describe_focus = <<~JS
      (() => {
        const el = document.activeElement;
        const where = el.closest("body > header") ? "header" : el.closest("[data-testid=hero]") ? "hero" : "page";
        return where + ": " + (el.getAttribute("aria-label") || el.textContent.trim());
      })()
    JS
    [driver.evaluate_script(describe_focus)] + Array.new(steps) do
      browser.find(:css, ":focus").send_keys(:tab)
      driver.evaluate_script(describe_focus)
    end
  end

  def in_one_row(*boxes) = boxes.map { |b| b["top"] }.max < boxes.map { |b| b["bottom"] }.min

  describe "1. The header sticks with a smaller green Set up your loop once the hero's button has scrolled away" do
    { "a desktop" => desktop, "a phone" => phone }.each do |device, size|
      context "on #{device} (#{size.first} px wide)" do
        context "at the top of the page" do
          it "sees the header as today: no Set up your loop in it" do
            open_at(size)
            m = measure
            aggregate_failures do
              expect(m["button_shown"]).to be(false), "the header shows its Set up your loop at the top of the page"
              expect(m["nav_shown"]).to be(true), "the nav is gone at the top of the page"
              expect(m["name_shown"]).to be(true), "the drawn name is gone at the top of the page"
            end
          end
        end

        context "while the hero's button is still in view" do
          it "sees only the hero's Set up your loop, not a second one in the header" do
            open_at(size)
            scroll_hero_button_into_middle
            m = measure
            aggregate_failures do
              expect(m["hero_button"]["top"]).to be > m["header"]["bottom"], "the hero's button is not in view"
              expect(m["button_shown"]).to be(false), "the header shows a second Set up your loop"
            end
          end
        end

        context "once the hero's button has scrolled out of view" do
          it "sees the header stuck to the top with a smaller green Set up your loop that leads to Get started" do
            open_at(size)
            scroll_past_hero_button
            m = measure
            aggregate_failures do
              expect(m["hero_button"]["bottom"]).to be < 0, "the hero's button is still in view"
              expect(m["header"]["top"]).to be_within(1).of(0), "the header did not stick to the top"
              expect(m["button_exists"]).to be(true), "the header has no link Set up your loop"
              expect(m["button_shown"]).to be(true), "the header's Set up your loop is not shown"
              expect(m["button_href"]).to eq("#start")
              expect(m["button_background"]).to eq(green)
              expect(m["button"]["height"]).to be < m["hero_button"]["height"], "the header's button is not smaller than the hero's" if m["button"]
            end
          end

          it "still sees it stuck further down, in Get started" do
            open_at(size)
            scroll_to(section_top_on_page("start"))
            m = measure
            aggregate_failures do
              expect(m["header"]["top"]).to be_within(1).of(0), "the header did not stick to the top"
              expect(m["button_shown"]).to be(true), "the header's Set up your loop is not shown"
            end
          end
        end
      end
    end
  end

  describe "2. One row: logo, nav and button on a desktop, only the mark and the button on a phone" do
    context "on a desktop (1280 px wide), scrolled past the hero's button" do
      it "sees logo, nav and Set up your loop in one row" do
        open_at(desktop)
        scroll_past_hero_button
        m = measure
        aggregate_failures do
          expect(m["header"]["top"]).to be_within(1).of(0), "the header did not stick to the top"
          expect(m["button_shown"]).to be(true), "the header's Set up your loop is not shown"
          expect(m["mark_shown"] && m["name_shown"]).to be(true), "the logo is not complete"
          expect(m["nav_links_in_header_row"]).to eq(3), "not all three nav links are in the stuck header"
          expect(in_one_row(m["mark"], m["nav"], m["button"])).to be(true), "logo, nav and button are not in one row" if m["button"]
        end
      end
    end

    context "on a phone (390 px wide)" do
      it "sees the nav at the top of the page, as today" do
        open_at(phone)
        expect(measure["nav_links_in_header_row"]).to eq(3)
      end

      it "sees only the mark and Set up your loop in one slim row once scrolled past the hero's button" do
        open_at(phone)
        scroll_past_hero_button
        m = measure
        aggregate_failures do
          expect(m["mark_shown"]).to be(true), "the mark is gone"
          expect(m["name_shown"]).to be(false), "the drawn name is still in the stuck row"
          expect(m["nav_links_in_header_row"]).to eq(0), "the nav is still in the stuck row"
          if m["button"]
            expect(in_one_row(m["mark"], m["button"])).to be(true), "mark and button are not in one row"
            expect(m["header"]["height"]).to be < 2 * m["button"]["height"], "the stuck row is not slim"
          end
        end
      end
    end

    # Between phone and desktop the draft shows nothing; the stuck header must
    # still be one row (the phone row where desktop's does not fit).
    { "a tablet held upright" => [768, 1024], "a tablet turned sideways" => [1024, 768] }.each do |device, size|
      context "on #{device} (#{size.first} px wide)" do
        it "sees the stuck header in one row" do
          open_at(size)
          scroll_past_hero_button
          m = measure
          aggregate_failures do
            expect(m["button_shown"]).to be(true), "the header's Set up your loop is not shown"
            expect(m["header"]["height"]).to be < 2 * m["button"]["height"], "the stuck header takes more than one row" if m["button"]
          end
        end
      end
    end
  end

  describe "3. A thin line under the stuck header, and the button appears without animation" do
    { "a desktop" => desktop, "a phone" => phone }.each do |device, size|
      context "on #{device} (#{size.first} px wide)" do
        it "sees no line under the header at the top of the page, as today" do
          open_at(size)
          m = measure
          expect(m["header_line_width"].zero? || m["header_line_style"] == "none").to be(true), "the header has a line at the top of the page"
        end

        it "sees a thin line in the line colour under the stuck header, on the page's paper, and a button that does not animate" do
          open_at(size)
          scroll_past_hero_button
          m = measure
          aggregate_failures do
            expect(m["header_line_width"]).to be_between(1, 2), "the line under the stuck header is not thin"
            expect(m["header_line_style"]).to eq("solid")
            expect(m["header_line_color"]).to eq(line)
            expect(m["header_background"]).to eq(paper), "the page shows through the stuck header"
            expect(m["button_transition"].to_s.split(", ").uniq).to eq(["0s"]), "the button fades or moves in"
            expect(m["button_animation"]).to eq("none")
          end
        end
      end
    end
  end

  describe "4. The stuck header covers no content: jumps land below it" do
    { "a desktop" => desktop, "a phone" => phone }.each do |device, size|
      context "on #{device} (#{size.first} px wide)" do
        { "How it works" => "how", "Get started" => "start" }.each do |link, id|
          it "jumps with #{link} in the nav to the start of its section, below the header" do
            open_at(size)
            browser.find("nav[aria-label=Main] a", text: link).click
            settle
            m = measure
            section_top = driver.evaluate_script("document.getElementById('#{id}').getBoundingClientRect().top")
            aggregate_failures do
              expect(m["scroll_y"]).to be > 0, "the page did not move"
              expect(section_top).to be >= m["header"]["bottom"] - 1, "the header covers the start of #{link}"
              expect(m["header"]["top"]).to be_within(1).of(0), "the header did not stick to the top"
            end
          end
        end

        it "jumps with the header's Set up your loop to Get started, below the header" do
          open_at(size)
          scroll_past_hero_button
          browser.find("body > header a", text: "Set up your loop").click
          settle
          m = measure
          section_top = driver.evaluate_script("document.getElementById('start').getBoundingClientRect().top")
          expect(section_top).to be_between(m["header"]["bottom"] - 1, m["window_height"]), "Get started is under the header or out of view"
        end
      end
    end
  end

  describe "5. Keyboard and screen readers reach header and button in the same order as before" do
    context "on a desktop at the top of the page" do
      it "tabs from the logo through the nav to the hero's Set up your loop, as before, with no second one in between" do
        open_at(desktop)
        expect(tab_order_from_logo(4)).to eq([
          "header: Loop and Ship, home",
          "header: How it works",
          "header: Get started",
          "header: GitHub",
          "hero: Set up your loop"
        ])
      end
    end

    context "on a desktop, scrolled past the hero's button" do
      it "tabs from the logo through the nav to the header's Set up your loop" do
        open_at(desktop)
        scroll_past_hero_button
        expect(tab_order_from_logo(4)).to eq([
          "header: Loop and Ship, home",
          "header: How it works",
          "header: Get started",
          "header: GitHub",
          "header: Set up your loop"
        ])
      end
    end

    context "on a phone, scrolled past the hero's button" do
      it "reaches the header's Set up your loop after the mark and before the hero's" do
        open_at(phone)
        scroll_past_hero_button
        order = tab_order_from_logo(5)
        aggregate_failures do
          expect(order.first).to eq("header: Loop and Ship, home")
          expect(order).to include("header: Set up your loop")
          expect(order.index("header: Set up your loop")).to be < (order.index("hero: Set up your loop") || order.size)
        end
      end
    end
  end
end
