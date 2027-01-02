# Card 247: the landing page says in one line what Loop and Ship is and how it
# differs, and the hero is settled. Order, texts and look are those of the approved
# design version 1797870004-d528 (artboards P247-page-g-desktop and
# P247-page-g-phone, "order 7"; Sven, 2026-12-21 17:12 and 17:18):
# https://claude.ai/artifact/3sDkU6A8m7ppRmuHvqBwW6
# The README's part (point 11) is in spec/docs/readme_positioning_and_chart_spec.rb.
#
# The examples follow the twelve points of the card's acceptance criterion. Texts
# and order are read without a browser; what only a browser shows (what is drawn
# how wide, what a phone shows instead, what PostHog sends) is measured in headless
# Chrome (browser: true), with every request to PostHog blocked (spec_helper).
#
# The design does not show the page's title and description, nor the counting:
# their words and names here are proposed with this spec, for Sven to approve with it.
#
# Not checked here: how the page looks against the design (by eye at acceptance),
# widths between phone and desktop beyond those of 166 (the loop centered on
# phones), the recount of the second product's delivery times (taken as recorded
# on 217, timeline, flow numbers and stories from a second product), and the mark
# in PostHog on the day of the release (a release step).
require "digest"
require "fileutils"
require "json"
require "tmpdir"

module Card247
  FOLLOW_UP = "https://claude.com/resources/articles/the-path-to-an-ai-native-sdlc-where-and-how-to-start"

  # 1. Order: the sections a visitor scrolls past, by their fixed ids, each with its heading.
  SECTIONS = [
    ["top",       "Build at AI speed. Stay in control without the long waits."],
    ["slow-part", "Building is no longer the slow part"],
    ["thread",    "These meetings could have been a group chat"],
    ["lap",       "One card, one lap of the loop"],
    ["loops",     "Every iteration improves your product. And the way you build it."],
    ["levers",    "Three ways your decisions get faster"],
    ["waits",     "See what your cards wait for"],
    ["proof",     "This page was built the same way"],
    ["playbook",  "Works with Anthropic's AI-native SDLC playbook, and takes on the bottleneck it describes"],
    ["start",     "Set up your loop. And ship."]
  ].freeze
  # What left the page: the big lines of the story tiles and the words of the bar of waits.
  TILES = ["22:21 → 22:24", "9 → 4 cards waiting for review", "01, 02, 03", "7 drafts, 0 lines of code",
           "2 of 3 places", "8 times in a day"].freeze
  BAR_OF_WAITS = ["Claude works", "Waiting for a review", "Waiting for the go-ahead to release", "People work", "86 %"].freeze

  # 2. Hero, variant B of the draft. Card 267 (hero MVP, design version 1798809324-12d2) replaced its line,
  # lead, last line and title: the hero is variant C since then.
  HERO_VARIANT = "C"
  LINE = "For product teams and solo builders"
  HEADLINE = SECTIONS[0][1]
  LEAD = "Loop and Ship is a Claude plugin that runs your product workflow from idea to automated tests, build, " \
         "review and release. It adapts to the tracker, statuses and chat you already use. You decide what gets " \
         "built and what goes live. Claude does the routine steps in between. The median card goes live 52 minutes " \
         "after the go-ahead."
  # The term that needs explaining is "harness"; this is its explanation.
  HARNESS = "An agent harness gives AI the tools, rules and feedback loops it needs to work reliably. " \
            "Loop and Ship applies the same principle to your whole product development process."
  PLUGIN = "It works in Slack and Microsoft Teams threads and in GitHub and GitLab ticket comments, on claude.ai and in Claude Code. " \
           "Your code can live on GitHub or, with Claude Code, on GitLab." # cards 267, 289, 302
  # Proposed with the spec (the design shows neither): the title is the name and the
  # line above the headline, as today's title is; the description is the hero's lead.
  TITLE = "Loop and Ship: a Claude plugin for product teams and solo builders" # card 267
  DESCRIPTION = LEAD

  # 3. The claim with two charts.
  SLOW_PART_ENDS = '"Code is written in minutes at Build, then waits for days at Deploy."'
  EXAMPLE = {
    kicker: "Anthropic's example",
    title: "In Anthropic's example, a change waits 15 of its 20 days, 7 of them for a review",
    brace: "Waiting: 15 of 20 days",
    drawing: "A bar of 20 days: 5 days of work and 15 days of waiting. Of the waiting, 2 days fall on planning, " \
             "2 on design, 1 on testing, 7 on the review before the deploy and 3 on the release.",
    # Days per part of the bar, left to right, with the label under each part.
    days: [[5, "Work, all stages"], [2, "Plan"], [2, "Design"], [1, "Test"], [7, "Review before the deploy"], [3, "Release"]],
    legend: "Days. Light: work across all stages. Grey: waiting at Plan, Design, Test and for the release. " \
            "Dark: waiting for the review before the deploy.",
    source: "Source: Anthropic, The path to an AI-native SDLC: where and how to start, 17 December 2026. " \
            "An illustration of where work waits, not a measurement. Chart drawn by us."
  }.freeze
  BRIDGE = "Loop and Ship's process harness shortens these waits. Your team decides in the card's thread instead of " \
           "at the next meeting, routine go-aheads follow rules you set, and you review a short acceptance test " \
           "instead of the diff."
  MEASURED = {
    kicker: "Measured: 66 cards of two products",
    title: "With Loop and Ship, 85 % of the cards are live within 3.1 hours of the go-ahead, and 97 % within a day",
    dora: "For scale: DORA, the yearly industry report on software delivery, puts its top group at under a day " \
          "from commit to production. Our clock starts earlier, at the go-ahead.",
    drawing: "A timeline of 24 hours from the go-ahead. Half of the cards are live after 52 minutes, 85 percent " \
             "after 3.1 hours, 97 percent within the day. One day is the mark of DORA's top group.",
    labels: ["85 % live: 3.1 hours", "97 % live", "50 % live: 52 minutes", "One day: the mark of DORA's top group"],
    axis: ["Go-ahead", "6 h", "12 h", "18 h", "24 h"],
    legend: ["50 % live: 52 minutes", "85 % live: 3.1 hours",
             "End of the line, one day: 97 % live. It is the mark of DORA's top group."],
    source: "Source: the tracker's status history of 66 cards, 33 each from Loop and Ship itself and a second " \
            "product built with it (medians 49 and 58 minutes). Our cards are small. DORA's 2024 report counts " \
            "from commit to production."
  }.freeze

  # 8. The numbers, as recorded on 217 (timeline, flow numbers and stories from a
  # second product) for the 66 cards of both products, counted the way the flow
  # dashboard counts: from the first delivery status to Done.
  MEDIAN_MINUTES = 52
  PERCENTILE_85_HOURS = 3.1
  CARDS = 66
  # Live within a day: 31 of Loop and Ship's 33 cards (the two longest of the times in
  # spec/site/delivery_time_85th_percentile_spec.rb took 45 and 48 hours) and all 33
  # of the second product (its longest took 4.7 hours).
  WITHIN_A_DAY = 31 + 33
  DAY_MINUTES = 24 * 60
  # Numbers of the 33 cards of Loop and Ship alone, which the page no longer states,
  # apart from the two medians the source line of the measured chart names side by side.
  OF_33_CARDS = /\b49 min|\b58 min|\b6 hours\b|\b86 %|\b94 %|\b33 cards\b/
  # The second product has no name. Its name is not written here either: every word
  # of the page, and every two and three words in a row, are compared by fingerprint.
  NAME_FINGERPRINTS = %w[b15e93c7b11bd2c5 0b216707ead1c984 238266ef049948bc].freeze

  # 4. The chat.
  CHAT_INTRO = "A card usually waits three times for a meeting: to be refined, to be reviewed, to be released. " \
               "Here each of the three is a reply in the card's thread, written when someone has a minute. " \
               "What repeats needs no reply at all: it follows a rule you set, with a limit."
  # The meeting each decision replaces, when and who decides in the chat instead
  # (time, name, what they do), and one line on it.
  INSTEAD_OF_MEETINGS = [
    ["Refinement meeting", ["13:12", "Jule", "picks it up"], "A question in the thread becomes a card."],
    ["Review meeting", ["14:20", "Sven", "approves the spec"], "Two scenarios in plain words, read in a minute."],
    ["Release meeting", ["17:05", "Jule", "gives the go-ahead"], "Live four minutes later."]
  ].freeze
  STORY = "A product team swapped its review meeting for reviews in the team chat, by someone who didn't build " \
          "the card. Its review queue fell from 9 to 4 cards in a day and a half."

  # 5. One card's round.
  LAP_INTRO = "This is the path of a single card, not a project plan in phases. A team runs many laps a day. " \
              "People decide at three points; in between Claude does the work, on its own where a policy allows it."
  LAP_TIME = ["One card, one lap", "52 min", "median, go-ahead to live"].freeze
  LAP_KEY = "Filled square: the team decides in the thread. Outlined square: a policy from your settings decides, " \
            "with a limit. Claude's steps take minutes; the waits between them are what Loop and Ship shortens."
  # Step, who decides, the team's words or the policy, Claude's command, and what Claude does (shown on a phone).
  STEPS = [
    ["1 Refine", "decision", "Team decides", "Turn this group chat into a story", "/to-card",
     "Writes the card with an acceptance criterion and puts it on the map and in the tracker."],
    ["2 Spec", "policy", "Policy", "Next card; limit: 2 between spec and live", "/to-spec",
     "Turns the acceptance criterion into a failing acceptance test, the spec, and posts it for approval."],
    ["3 Build", "decision", "Team decides", "Spec looks good, go build it", "/implement",
     "Makes the acceptance test pass and opens the pull request."],
    ["4 Staging", "policy", "Policy", "CI passes; limit: 3 waiting on staging", "/release",
     "Puts it on staging and asks for a review in the thread."],
    ["5 Live", "decision", "Team decides", "We've all tested it and it works. Ship it!", "/release",
     "Releases it, reports back in the thread and closes the card."]
  ].freeze
  BACK_ON_A_DESKTOP = "Every lesson becomes a new card"
  BACK_ON_A_PHONE = "Back to 1 Refine: every lesson becomes a new card."
  RING_ON_A_PHONE = "A ring with the five steps, 1 Refine to 5 Live; from 5 an arrow leads back to 1."

  # 6. The two loops.
  LOOPS_INTRO = "Two loops run on every card. One asks whether the team builds the right thing, the other whether " \
                "it builds it the right way. A lesson from either becomes a new card."
  LOOPS = [
    { hook: "product-loop", name: "Product loop", question: "Are we building the right product?",
      practices: ["User stories", "Priority by impact and effort", "Acceptance tests", "Product feedback", "Product improvement"] },
    { hook: "process-loop", name: "Process loop", question: "Are we building it the right way?",
      practices: ["Workflow policies", "Work-in-progress limits", "Flow metrics", "Bottleneck analysis", "Process improvement"] }
  ].freeze
  INTO_THE_THREE_WAYS = "Claude's steps take minutes. Loop and Ship shortens the waits between them in three ways."

  # 7. Three ways to faster decisions.
  WAYS = [
    ["Routine go-aheads become rules, each with a limit",
     "Some decisions repeat: start the next card, build what was approved, put a green build on staging. " \
     "A standing go-ahead turns such a decision into a policy in your settings. You set whose go-ahead counts " \
     "for the rest: one person, several people or the whole team."],
    ["Review the acceptance test, not the diff",
     "A diff grows with everything Claude writes. An acceptance test stays small: a few scenarios in plain words " \
     "that say when the card is done. One of you approves it in the thread, Claude builds until it passes, " \
     "and CI checks the rest."],
    ["Speed works best when applied in the right direction",
     "An agent builds whatever is next in the tracker. With Loop and Ship the whole team works from one story map, " \
     "and every card carries its rank: impact divided by effort. Speed then goes into the card everyone agreed on."]
  ].freeze

  # 10. What a click on Set up your loop says about where it happened (since 197,
  # where visitors click Set up your loop), plus which hero the visitor saw.
  CLICK_SAYS = %w[button section_id section_heading section_position scroll_percent hero_variant].freeze
  COUNTED = ["$pageview", "$autocapture", "repository_link_click", "set_up_your_loop_click", "install_way_opened", "$pageleave"].freeze

  DESKTOP = [1280, 900].freeze
  PHONE = [390, 844].freeze
  GREEN = "rgb(10, 127, 69)"

  # Measurements of the page as a browser lays it out, one read per window width.
  MEASURED_AT = {} # filled while the examples run
  # `seen` means a visitor sees it at this width; texts are read as written, before
  # the stylesheet turns a label into capitals.
  MEASURE = <<~JS.freeze
    (() => {
      const GREENS = ["rgb(10, 127, 69)", "rgb(8, 102, 55)", "rgb(91, 214, 143)"];
      const shown = (el) => !!el && el.checkVisibility({ visibilityProperty: true }) && el.getClientRects().length > 0;
      const box = (el) => {
        const r = el.getBoundingClientRect();
        return { left: r.left + window.scrollX, right: r.right + window.scrollX, top: r.top + window.scrollY,
                 bottom: r.bottom + window.scrollY, width: r.width, height: r.height };
      };
      const words = (el) => el.textContent.replace(/\\s+/g, " ").trim();
      const all = (sel, root) => (root ? [...root.querySelectorAll(sel)] : []);
      const seen = (sel, root) => all(sel, root).filter(shown);
      const hook = (name) => "[data-testid=" + name + "]";
      const reads = (root, text) => all("*", root).filter((el) => shown(el) && words(el) === text).map(box)[0] || null;
      const paints = (el) => {
        const s = getComputedStyle(el);
        const found = [s.color, s.backgroundColor];
        ["Top", "Right", "Bottom", "Left"].forEach((side) => {
          if (parseFloat(s["border" + side + "Width"]) > 0) found.push(s["border" + side + "Color"]);
        });
        if (el instanceof SVGElement) found.push(s.fill, s.stroke);
        return found;
      };
      const green = (el) => paints(el).some((c) => GREENS.includes(c));
      const ground = (el) => { const s = getComputedStyle(el); return el instanceof SVGElement ? s.fill : s.backgroundColor; };
      const smallest_text = (root) => Math.min(...all("*", root)
        .filter((el) => shown(el) && [...el.childNodes].some((n) => n.nodeType === 3 && n.textContent.trim()))
        .map((el) => parseFloat(getComputedStyle(el).fontSize)));

      const chart = (name) => {
        const figure = document.querySelector(hook(name));
        if (!figure) return null;
        const line = seen(hook("day-line"), figure)[0];
        const mark = (which) => {
          const el = seen(hook(which), figure)[0];
          if (!el || !line) return null;
          const l = line.getBoundingClientRect(), m = el.getBoundingClientRect();
          return { at: ((m.left + m.right) / 2 - l.left) / l.width, ends_at: (m.right - l.left) / l.width, ground: ground(el) };
        };
        return {
          segments: seen(hook("segment"), figure).map((s) => ({ days: words(s), width: s.getBoundingClientRect().width, ground: ground(s) })),
          line: line ? box(line) : null,
          marks: { "mark-50": mark("mark-50"), "mark-85": mark("mark-85"), "mark-day": mark("mark-day") },
          labels: seen(hook("chart-labels"), figure).map(words),
          legend: seen(hook("chart-legend"), figure).flatMap((el) => { const items = all("li", el); return items.length ? items.map(words) : [words(el)]; }),
          green_outside_links: all("*", figure).filter((el) => shown(el) && !el.closest("a") && green(el))
            .map((el) => "<" + el.tagName.toLowerCase() + "> " + words(el).slice(0, 40))
        };
      };

      const lap = document.querySelector("#lap");
      const steps = seen(hook("step-name"), lap).map((name) => {
        const step = name.closest("li") || name;
        const who = seen(hook("decision") + ", " + hook("policy"), step)[0];
        return { name: words(name), box: box(step), decides: who ? who.getAttribute("data-testid") : null,
                 says: who ? words(who) : null, text: words(step), smallest_text: smallest_text(step) };
      });
      const time = seen(hook("lap-time"), lap).map((el) => ({ text: words(el), box: box(el) }));
      const middle = time[0] ? { x: (time[0].box.left + time[0].box.right) / 2, y: (time[0].box.top + time[0].box.bottom) / 2 } : null;
      const rings = seen("svg", lap).filter((svg) => {
        const b = box(svg);
        return middle && b.left <= middle.x && b.right >= middle.x && b.top <= middle.y && b.bottom >= middle.y;
      });
      const hero = document.querySelector("[data-testid=hero]");
      const line_above = hero && hero.querySelector(hook("eyebrow"));

      return {
        window_width: window.innerWidth,
        scroll_width: document.documentElement.scrollWidth,
        sections: all("main > section", document).map((s) => s.id),
        hero_line: line_above && shown(line_above) ? box(line_above) : null,
        harness: reads(hero, #{HARNESS.to_json}),
        example: chart("anthropic-example"),
        measured: chart("measured-cards"),
        lap: {
          steps: steps,
          time: time,
          back: seen(hook("lap-back"), lap).map((el) => ({ text: words(el), box: box(el) })),
          rings: rings.map((svg) => ({ label: svg.getAttribute("role") === "img" ? svg.getAttribute("aria-label") : null, box: box(svg) })),
          key: reads(lap, #{LAP_KEY.to_json})
        },
        ways: ["lever-1", "lever-2", "lever-3"].map((id) => document.getElementById(id)).filter(shown).map(box)
      };
    })()
  JS

  # Records every event posthog-js captures, from the page view on: it listens as
  # soon as the page's own script sets up PostHog.
  RECORD = <<~JS.freeze
    window.__captured = [];
    (() => {
      let ph;
      Object.defineProperty(window, "posthog", {
        configurable: true,
        get() { return ph; },
        set(v) {
          ph = v;
          try { v.on("eventCaptured", (e) => window.__captured.push({ event: e.event, properties: e.properties || {} })); } catch (err) {}
        }
      });
    })();
  JS

  module_function

  def squish(text) = text.to_s.gsub(/\s+/, " ").strip

  # A text without its spaces and line breaks: two texts with the same words in the
  # same order compare equal, however the page breaks them into elements.
  def tight(text) = text.to_s.gsub(/\s+/, "")

  # The parts found in the text in this order; a part that is missing, or comes too early, is nil.
  def in_order(text, parts)
    from = 0
    parts.map do |part|
      at = text.index(part, from)
      from = at + part.size if at
      at && part
    end
  end

  # Every word, and every two and three words in a row written as one, of a text.
  def spellings(text)
    words = text.downcase.scan(/[a-z0-9]+/)
    (1..3).flat_map { |n| words.each_cons(n).map(&:join) }.uniq
  end

  def names_the_second_product?(text)
    spellings(text).any? { |word| NAME_FINGERPRINTS.include?(Digest::SHA256.hexdigest(word)[0, 16]) }
  end

  # Where on the line of one day a time lies, as a share of its length.
  def share_of_the_day(minutes) = minutes.to_f / DAY_MINUTES

  # The direction of a box seen from a point, in degrees clockwise from straight up.
  def direction(box, from)
    x = (box["left"] + box["right"]) / 2.0 - from[0]
    y = (box["top"] + box["bottom"]) / 2.0 - from[1]
    (Math.atan2(x, -y) * 180 / Math::PI) % 360
  end

  def middle(box) = [(box["left"] + box["right"]) / 2.0, (box["top"] + box["bottom"]) / 2.0]
end

RSpec.describe "247 - Landing page and README: positioning and hero", story: "247" do
  def squish(text) = Card247.squish(text)
  def tight(text) = Card247.tight(text)
  def hook(name) = "[data-testid=#{name}]"

  # The part of the page with this selector; without it the example fails in plain words.
  def part(selector, called)
    expect(page).to have_css(selector), "the page has no #{called} (#{selector})"
    find(selector)
  end

  # The page as a browser lays it out at this window size.
  def measured(size)
    Card247::MEASURED_AT[size] ||= begin
      open_page_at(*size)
      browser.driver.evaluate_script(Card247::MEASURE)
    end
  end

  describe "1. Order of the page" do
    before { visit "/" }

    context "when a visitor scrolls down the page" do
      it "passes the hero, the claim with two charts, the chat, one card's round, the two loops, the three ways, " \
         "the flow dashboard, then proof, playbook and start" do
        sections = all("main > section").map { |s| [s[:id], squish(s.first("h1, h2", minimum: 0)&.text)] }
        expect(sections).to eq(Card247::SECTIONS)
      end

      it "finds no story tiles and no bar of waits any more" do
        text = squish(find("main").text(:all))
        aggregate_failures do
          expect(all("[data-testid=tile]", visible: :all).size).to eq(0)
          expect(Card247::TILES.select { |line| text.include?(line) }).to eq([])
          expect(Card247::BAR_OF_WAITS.select { |words| text.include?(words) }).to eq([])
          expect(all("main [role=img]", visible: :all).map { |img| img["aria-label"].to_s }.grep(/Claude works/)).to eq([])
        end
      end
    end
  end

  describe "2. Hero: one line says what kind of thing Loop and Ship is" do
    before { visit "/" }

    context "when a product person lands on the page" do
      it "reads the line above the headline, the headline and the lead of variant B, with the way to start and to the repository" do
        within("[data-testid=hero]") do
          aggregate_failures do
            expect(page).to have_css("[data-testid=eyebrow]", exact_text: Card247::LINE)
            expect(page).to have_css("h1", exact_text: Card247::HEADLINE)
            expect(page).to have_text(Card247::LEAD)
            expect(page).to have_link("Set up your loop", href: "#start")
            expect(page).to have_link("View on GitHub", href: REPO_URL)
            expect(page).to have_css("figure[data-testid=loop]")
          end
        end
      end

      it "finds the explanation of the term harness below it, before the line about the plugin" do
        hero = squish(find("[data-testid=hero]").text)
        parts = [Card247::LINE, Card247::HEADLINE, Card247::LEAD, Card247::HARNESS, Card247::PLUGIN]
        expect(Card247.in_order(hero, parts)).to eq(parts)
      end
    end

    { "a desktop" => Card247::DESKTOP, "a phone" => Card247::PHONE }.each do |device, size|
      context "when a product person lands on the page on #{device} (#{size.first} px wide)", browser: true do
        it "sees the explanation of the term below the line that uses it" do
          m = measured(size)
          aggregate_failures do
            expect(m["hero_line"]).not_to be_nil, "the line above the headline is not shown"
            expect(m["harness"]).not_to be_nil, "the explanation of the term is not shown in the hero"
            expect(m["harness"]["top"]).to be >= m["hero_line"]["bottom"] if m["hero_line"] && m["harness"]
          end
        end
      end
    end

    context "when the page shows up in search results and link previews" do
      def meta(key) = first("meta[property='#{key}'], meta[name='#{key}']", visible: :all, minimum: 0)&.[](:content)

      it "carries the name, what it is and for whom as its title" do # card 267: no longer the name and the hero's line
        aggregate_failures do
          expect(page.title).to eq(Card247::TITLE)
          expect(meta("og:title")).to eq(Card247::TITLE)
        end
      end

      it "carries the hero's lead as its description" do
        aggregate_failures do
          expect(meta("description")).to eq(Card247::DESCRIPTION)
          expect(squish(find("[data-testid=hero]").text)).to include(meta("description").to_s)
          expect(meta("og:description")).to eq(Card247::DESCRIPTION)
        end
      end
    end
  end

  describe "3. The claim with two charts" do
    before { visit "/" }

    context "when a visitor reads why building is no longer the slow part" do
      it "reads the claim, then Anthropic's example, then how Loop and Ship shortens these waits, then our measured cards" do
        within("#slow-part") do
          aggregate_failures do
            expect(page).to have_css("h2", exact_text: "Building is no longer the slow part")
            expect(squish(find("p", text: "waits for days at Deploy").text)).to end_with(Card247::SLOW_PART_ENDS)
            expect(page).to have_xpath(".//*[@data-testid='anthropic-example']/following::*[@data-testid='bridge']" \
                                       "/following::*[@data-testid='measured-cards']"),
                            "not in this order: Anthropic's example, the sentence between the charts, our measured cards"
            expect(page).to have_css(hook("bridge"), exact_text: Card247::BRIDGE)
          end
        end
      end

      it "sees Anthropic's example first: one change, 20 days, 15 of them waiting, 7 of those for a review" do
        example = Card247::EXAMPLE
        within(part("#slow-part #{hook('anthropic-example')}", "chart of Anthropic's example")) do
          text = squish(page.text(:all))
          labels = all(hook("chart-labels"), visible: :all).map { |l| l.text(:all) }.join(" ")
          aggregate_failures do
            expect(Card247.in_order(text, example.values_at(:kicker, :title, :brace))).to eq(example.values_at(:kicker, :title, :brace))
            expect(text).to start_with(example[:kicker])
            expect(first("[role=img]", minimum: 0)&.[]("aria-label")).to eq(example[:drawing])
            expect(all(hook("segment"), visible: :all).map { |s| s.text(:all).to_i }).to eq(example[:days].map(&:first))
            expect(Card247.in_order(labels, example[:days].map(&:last))).to eq(example[:days].map(&:last))
          end
        end
      end

      it "is told that Anthropic's example is an illustration and not a measurement, with its source" do
        within(part("#slow-part #{hook('anthropic-example')}", "chart of Anthropic's example")) do
          aggregate_failures do
            expect(squish(page.text(:all))).to end_with(Card247::EXAMPLE[:source])
            expect(page).to have_link("The path to an AI-native SDLC: where and how to start", href: Card247::FOLLOW_UP)
          end
        end
      end

      it "then sees our measured cards on a line of one day, with DORA's top group introduced in a sentence" do
        ours = Card247::MEASURED
        within(part("#slow-part #{hook('measured-cards')}", "chart of our measured cards")) do
          text = squish(page.text(:all))
          labels = all(hook("chart-labels"), visible: :all).map { |l| squish(l.text(:all)) }.join(" ")
          aggregate_failures do
            expect(Card247.in_order(text, ours.values_at(:kicker, :title, :dora))).to eq(ours.values_at(:kicker, :title, :dora))
            expect(text).to start_with(ours[:kicker])
            expect(first("[role=img]", minimum: 0)&.[]("aria-label")).to eq(ours[:drawing])
            expect((ours[:labels] + ours[:axis]).reject { |label| labels.include?(label) }).to eq([])
            expect(text).to end_with(ours[:source])
          end
        end
      end
    end

    context "when a visitor looks at the two charts on a desktop (1280 px wide)", browser: true do
      it "sees Anthropic's example as a bar whose parts are as wide as their days" do
        segments = measured(Card247::DESKTOP).dig("example", "segments").to_a
        total = segments.sum { |s| s["width"].to_f }
        aggregate_failures do
          expect(segments.map { |s| s["days"].to_i }).to eq(Card247::EXAMPLE[:days].map(&:first))
          segments.each do |s|
            expect(s["width"] / total).to be_within(0.015).of(s["days"].to_i / 20.0), "the part of #{s['days']} days"
          end
        end
      end

      it "sees our cards on a line of one day: 50 % after 52 minutes, 85 % after 3.1 hours, and DORA's top group as its end" do
        marks = measured(Card247::DESKTOP).dig("measured", "marks") || {}
        aggregate_failures do
          expect(marks["mark-50"]&.fetch("at")).to be_within(0.01).of(Card247.share_of_the_day(Card247::MEDIAN_MINUTES))
          expect(marks["mark-85"]&.fetch("at")).to be_within(0.01).of(Card247.share_of_the_day(Card247::PERCENTILE_85_HOURS * 60))
          expect(marks["mark-day"]&.fetch("ends_at")).to be_within(0.01).of(1.0)
        end
      end

      it "sees two charts of different form: a bar of parts, then a line with marks" do
        m = measured(Card247::DESKTOP)
        aggregate_failures do
          expect(m.dig("example", "segments").to_a.size).to eq(6)
          expect(m.dig("example", "line")).to be_nil
          expect(m.dig("measured", "line")).not_to be_nil
          expect(m.dig("measured", "segments").to_a.size).to eq(0)
        end
      end

      it "sees green only for our result: nothing in Anthropic's example is green but the link to its source" do
        m = measured(Card247::DESKTOP)
        aggregate_failures do
          expect(m["example"]).not_to be_nil, "no chart of Anthropic's example"
          expect(m.dig("example", "green_outside_links")).to eq([])
          expect(m.dig("measured", "marks", "mark-85", "ground")).to eq(Card247::GREEN)
          expect(m.dig("measured", "marks", "mark-50", "ground")).not_to eq(Card247::GREEN)
          expect(m.dig("measured", "marks", "mark-day", "ground")).not_to eq(Card247::GREEN)
        end
      end

      it "reads the labels on the charts, and no legend" do
        m = measured(Card247::DESKTOP)
        on_the_bar = m.dig("example", "labels").to_a.join(" ")
        on_the_line = m.dig("measured", "labels").to_a.join(" ")
        aggregate_failures do
          expect(Card247.in_order(on_the_bar, Card247::EXAMPLE[:days].map(&:last))).to eq(Card247::EXAMPLE[:days].map(&:last))
          expect((Card247::MEASURED[:labels] + Card247::MEASURED[:axis]).reject { |label| on_the_line.include?(label) }).to eq([])
          expect([m.dig("example", "legend"), m.dig("measured", "legend")]).to eq([[], []])
        end
      end
    end

    context "when a visitor looks at the two charts on a phone (390 px wide)", browser: true do
      it "reads a legend under each chart instead of the labels on it" do
        m = measured(Card247::PHONE)
        aggregate_failures do
          expect([m.dig("example", "labels"), m.dig("measured", "labels")]).to eq([[], []])
          expect(m.dig("example", "legend")).to eq([Card247::EXAMPLE[:legend]])
          expect(m.dig("measured", "legend")).to eq(Card247::MEASURED[:legend])
        end
      end

      it "still sees the bar's parts as wide as their days and the marks of the line at their times" do
        m = measured(Card247::PHONE)
        segments = m.dig("example", "segments").to_a
        total = segments.sum { |s| s["width"].to_f }
        marks = m.dig("measured", "marks") || {}
        aggregate_failures do
          expect(segments.size).to eq(6)
          segments.each { |s| expect(s["width"] / total).to be_within(0.015).of(s["days"].to_i / 20.0), "the part of #{s['days']} days" }
          expect(marks["mark-50"]&.fetch("at")).to be_within(0.015).of(Card247.share_of_the_day(Card247::MEDIAN_MINUTES))
          expect(marks["mark-85"]&.fetch("at")).to be_within(0.015).of(Card247.share_of_the_day(Card247::PERCENTILE_85_HOURS * 60))
        end
      end
    end
  end

  describe "4. The chat: the team decides in the card's thread instead of waiting for a meeting" do
    before { visit "/" }

    context "when a visitor reads the section on the chat" do
      it "reads that each of the three meetings is a reply in the card's thread, and that what repeats follows a rule" do
        within(part("#thread", "section on the chat")) do
          aggregate_failures do
            expect(page).to have_css("h2", exact_text: "These meetings could have been a group chat")
            expect(page).to have_text(Card247::CHAT_INTRO)
          end
        end
      end

      it "finds the chat's three decisions named above it, each with the meeting it replaces, its time and who decided" do
        within(part("#thread", "section on the chat")) do
          named = all(hook("meeting-swap")).map { |swap| tight(swap.text) }
          expected = Card247::INSTEAD_OF_MEETINGS.map { |meeting, (time, name, does), line| tight("#{meeting} #{time} · #{name} #{does} #{line}") }
          aggregate_failures do
            expect(named).to eq(expected)
            expect(page).to have_xpath(".//*[@data-testid='meeting-swap'][last()]/following::*[@data-testid='example-thread']"),
                            "the three decisions are not named above the chat"
          end
        end
      end

      it "finds each of them in the chat below, at that time and by that person" do
        within(part("#thread [data-testid=example-thread]", "chat in the section on the chat")) do
          gates = all("[data-testid=gate]").map { |gate| [gate.first("time").text, squish(gate.text)] }
          aggregate_failures do
            expect(gates.map(&:first)).to eq(Card247::INSTEAD_OF_MEETINGS.map { |_, (time, *), _| time })
            Card247::INSTEAD_OF_MEETINGS.zip(gates).each do |(_, (time, name, does), _), (_, said)|
              expect(said.to_s).to include(name).and(include(does)), "#{time}: #{said.inspect}"
            end
            # "Live four minutes later."
            minutes = ->(clock) { clock.to_s.split(":").map(&:to_i).then { |h, m| h * 60 + m.to_i } }
            expect(minutes.(all("time").map(&:text).last) - minutes.(gates.last&.first)).to eq(4)
          end
        end
      end

      it "finds one measured story below the chat" do
        within(part("#thread", "section on the chat")) do
          aggregate_failures do
            expect(all(hook("measured-story")).map { |story| squish(story.text) }).to eq([Card247::STORY])
            expect(page).to have_xpath(".//*[@data-testid='example-thread']/following::*[@data-testid='measured-story']"),
                            "the story does not stand below the chat"
          end
        end
      end
    end
  end

  describe "5. One card's round, not a line" do
    context "when a visitor reads how a card moves" do
      before { visit "/" }

      it "reads that this is the path of a single card, not a project plan in phases" do
        within(part("#lap", "section on one card's round")) do
          aggregate_failures do
            expect(page).to have_css("h2", exact_text: "One card, one lap of the loop")
            expect(page).to have_text(Card247::LAP_INTRO)
            expect(page).to have_css("#how"), "How it works in the menu no longer leads to the round"
          end
        end
      end
    end

    { "a desktop" => Card247::DESKTOP, "a phone" => Card247::PHONE }.each do |device, size|
      context "when a visitor looks at the round on #{device} (#{size.first} px wide)", browser: true do
        let(:lap) { measured(size)["lap"] }

        it "sees the five steps once, 1 Refine to 5 Live, and at each who decides: the team or a policy" do
          steps = lap["steps"]
          aggregate_failures do
            expect(steps.map { |s| s["name"] }).to eq(Card247::STEPS.map(&:first))
            Card247::STEPS.zip(steps).each do |(name, decides, who, words, command), step|
              next unless step

              expect(step["decides"]).to eq(decides), "#{name}: who decides is not shown"
              expect(step["says"].to_s).to start_with(who).and(include(words)), "#{name}: #{step['says'].inspect}"
              expect(step["text"]).to include(command), "#{name}: Claude's command"
            end
          end
        end

        it "sees the measured time of one round in the middle of a ring: 52 min, median, go-ahead to live" do
          aggregate_failures do
            expect(lap["time"].map { |t| tight(t["text"]) }).to eq([tight(Card247::LAP_TIME.join)])
            expect(lap["rings"].size).to eq(1), "no ring is drawn around the time of a round"
          end
        end

        it "sees every step of the round inside the window" do
          boxes = lap["steps"].map { |s| s["box"] } + lap["time"].map { |t| t["box"] } + lap["back"].map { |b| b["box"] }
          aggregate_failures do
            expect(lap["steps"].size).to eq(5)
            expect(boxes.map { |b| b["left"] }.min.to_f).to be >= 0
            expect(boxes.map { |b| b["right"] }.max.to_f).to be <= measured(size)["window_width"]
          end
        end
      end
    end

    context "when a visitor looks at the round on a desktop (1280 px wide)", browser: true do
      let(:lap) { measured(Card247::DESKTOP)["lap"] }

      it "sees the steps lying around the time of a round, clockwise from 1 Refine to 5 Live" do
        centre = lap["time"].first && Card247.middle(lap["time"].first["box"])
        expect(centre).not_to be_nil, "no time of a round for the steps to lie around"
        directions = lap["steps"].map { |s| Card247.direction(s["box"], centre) }
        turns = directions.each_cons(2).map { |a, b| (b - a) % 360 } + [(directions.first - directions.last) % 360]
        aggregate_failures do
          expect(directions.size).to eq(5)
          expect(turns.sum).to be_within(0.5).of(360), "the steps do not run once around the middle: #{directions.map(&:round)}"
          expect(turns).to all(be_between(40, 110)), "the steps are not spread around the ring: #{turns.map(&:round)}"
        end
      end

      it "sees Live lead back to Refine: every lesson becomes a new card, between the two" do
        back = lap["back"]
        live, refine = lap["steps"].values_at(4, 0).map { |s| s && Card247.middle(s["box"]) }
        aggregate_failures do
          expect(back.map { |b| b["text"] }).to eq([Card247::BACK_ON_A_DESKTOP])
          if back.first && live && refine
            expect(Card247.middle(back.first["box"])[0]).to be_between(*[live[0], refine[0]].minmax)
          end
        end
      end

      it "reads what the filled and the outlined square mean" do
        expect(lap["key"]).not_to be_nil
      end
    end

    context "when a visitor looks at the round on a phone (390 px wide)", browser: true do
      let(:lap) { measured(Card247::PHONE)["lap"] }

      it "sees the ring with the five steps, described for a screen reader, and the steps as a list below it" do
        steps = lap["steps"].map { |s| s["box"] }
        aggregate_failures do
          expect(lap["rings"].map { |r| r["label"] }).to eq([Card247::RING_ON_A_PHONE])
          expect(steps.size).to eq(5)
          expect(steps.each_cons(2).map { |a, b| b["top"] >= a["bottom"] - 1 }).to all(be(true)), "the steps do not stand one below the other"
          expect(steps.first["top"]).to be >= lap["rings"].first["box"]["bottom"] - 1 if steps.first && lap["rings"].first
        end
      end

      it "reads at each step what Claude does, in letters of at least 13 px" do
        aggregate_failures do
          expect(lap["steps"].size).to eq(5)
          Card247::STEPS.zip(lap["steps"]).each do |(name, *, does), step|
            next unless step

            expect(step["text"]).to include(does), "#{name}: what Claude does"
            expect(step["smallest_text"]).to be >= 13, "#{name}: letters of #{step['smallest_text']} px"
          end
        end
      end

      it "reads after 5 Live that it goes back to 1 Refine: every lesson becomes a new card" do
        back = lap["back"]
        aggregate_failures do
          expect(back.map { |b| b["text"] }).to eq([Card247::BACK_ON_A_PHONE])
          expect(back.first["box"]["top"]).to be >= lap["steps"].last["box"]["bottom"] - 1 if back.first && lap["steps"].last
        end
      end
    end
  end

  describe "6. The two loops: each round improves the product and the way it is built" do
    before { visit "/" }

    context "when a visitor reads on after the round" do
      it "reads that two loops run on every card, and that a lesson from either becomes a new card" do
        within(part("#loops", "section on the two loops")) do
          aggregate_failures do
            expect(page).to have_css("h2", exact_text: "Every iteration improves your product. And the way you build it.")
            expect(page).to have_text(Card247::LOOPS_INTRO)
          end
        end
      end

      Card247::LOOPS.each do |loop|
        it "finds the #{loop[:name].downcase} with its question and its five practices: #{loop[:practices].join(', ')}" do
          within(part("#loops #{hook(loop[:hook])}", loop[:name].downcase)) do
            aggregate_failures do
              expect(Card247.in_order(squish(page.text), loop.values_at(:name, :question))).to eq(loop.values_at(:name, :question))
              expect(all("li").map { |li| tight(li.text) }).to eq(loop[:practices].each_with_index.map { |name, i| tight("#{i + 1} #{name}") })
            end
          end
        end
      end

      it "finds the product loop first, and the sentence that leads into the three ways last" do
        within(part("#loops", "section on the two loops")) do
          aggregate_failures do
            expect(all("#{hook('product-loop')}, #{hook('process-loop')}").map { |l| l["data-testid"] }).to eq(%w[product-loop process-loop])
            expect(squish(page.text)).to end_with(Card247::INTO_THE_THREE_WAYS)
          end
        end
      end
    end
  end

  describe "7. Three ways to faster decisions" do
    context "when a visitor reads the three ways" do
      before { visit "/" }

      it "reads the heading Three ways your decisions get faster under the line Faster decisions" do
        within(part("#levers", "section with the three ways")) do
          aggregate_failures do
            expect(page).to have_css("[data-testid=eyebrow]", exact_text: "Faster decisions")
            expect(page).to have_css("h2", exact_text: "Three ways your decisions get faster")
            expect(all("[id]").map { |way| way[:id] }).to eq(%w[lever-1 lever-2 lever-3])
          end
        end
      end

      Card247::WAYS.each_with_index do |(heading, text), i|
        it "finds way #{i + 1} of 3, \"#{heading}\", with its text" do
          within(part("#levers #lever-#{i + 1}", "way #{i + 1} among the three ways")) do
            aggregate_failures do
              expect(page).to have_css("h3", exact_text: heading)
              expect(tight(page.text)).to eq(tight("#{i + 1} of 3 #{heading} #{text}"))
            end
          end
        end
      end
    end

    context "when a visitor looks at them on a desktop (1280 px wide)", browser: true do
      it "sees the three side by side" do
        ways = measured(Card247::DESKTOP)["ways"]
        aggregate_failures do
          expect(ways.size).to eq(3)
          expect(ways.map { |w| w["top"] }.minmax.reduce(:-).to_f.abs).to be <= 2
          expect(ways.each_cons(2).map { |a, b| b["left"] >= a["right"] }).to all(be(true))
        end
      end
    end

    context "when a visitor looks at them on a phone (390 px wide)", browser: true do
      it "sees the three one below the other" do
        ways = measured(Card247::PHONE)["ways"]
        aggregate_failures do
          expect(ways.size).to eq(3)
          expect(ways.map { |w| w["left"] }.minmax.reduce(:-).to_f.abs).to be <= 1
          expect(ways.each_cons(2).map { |a, b| b["top"] >= a["bottom"] }).to all(be(true))
        end
      end
    end
  end

  describe "8. Numbers: the delivery time on the 66 cards of two products, everywhere on the page" do
    before { visit "/" }
    let(:main_text) { squish(find("main").text(:all)) }

    context "when a visitor meets the delivery time in the hero, in the chart and in the round" do
      it "reads 52 minutes each time" do
        aggregate_failures do
          expect(squish(find("[data-testid=hero]").text)).to include("The median card goes live 52 minutes after the go-ahead.")
          expect(squish(find("#slow-part").text(:all))).to include("50 % live: 52 minutes")
          expect(tight(first("#lap", minimum: 0)&.text(:all))).to include(tight("52 min median, go-ahead to live"))
        end
      end

      it "finds it named with its base: 66 cards of two products, 33 each" do
        within("#slow-part") do
          aggregate_failures do
            expect(page).to have_text("Measured: 66 cards of two products")
            expect(page).to have_text("the tracker's status history of 66 cards, 33 each from Loop and Ship itself and a second product built with it")
          end
        end
      end

      it "finds no number of Loop and Ship's 33 cards alone, apart from both products' medians side by side in the chart's source" do
        source = Card247::MEASURED[:source]
        aggregate_failures do
          expect(main_text.scan(source).size).to eq(1)
          expect(main_text.sub(source, "").scan(Card247::OF_33_CARDS)).to eq([])
          expect(first("meta[name=description]", visible: :all)[:content].scan(Card247::OF_33_CARDS)).to eq([])
        end
      end

      it "finds the second product without its name, in what the page shows and in its source" do
        aggregate_failures do
          expect(main_text).to include("a second product built with it")
          expect(Card247.names_the_second_product?(File.read(File.join(SITE, "index.html"), encoding: "UTF-8"))).to be(false)
        end
      end
    end

    context "when the numbers of the chart are counted on the 66 cards, the way the flow dashboard counts" do
      it "gets 97 % live within a day from 64 of 66 cards, and the marks of the line from 52 minutes and 3.1 hours" do
        aggregate_failures do
          expect((100.0 * Card247::WITHIN_A_DAY / Card247::CARDS).round).to eq(97)
          expect((100 * Card247.share_of_the_day(Card247::MEDIAN_MINUTES)).round(1)).to eq(3.6)
          expect((100 * Card247.share_of_the_day(Card247::PERCENTILE_85_HOURS * 60)).round(1)).to eq(12.9)
          expect(Card247::MEASURED[:title]).to include("85 % of the cards are live within #{Card247::PERCENTILE_85_HOURS} hours", "97 % within a day")
          expect(Card247::MEASURED[:labels]).to include("50 % live: #{Card247::MEDIAN_MINUTES} minutes")
        end
      end
    end
  end

  describe "9. Evidence: nothing is called automatic that runs on request" do
    before { visit "/" }

    context "when a visitor reads about the flow dashboard" do
      it "reads that the team asks for it in the thread, and nowhere on the page that something is automatic" do
        aggregate_failures do
          expect(find("#waits")).to have_text('Ask for it in the thread: "Show me the flow dashboard."')
          # card 267: the hero names "automated tests", the step between idea and build; they are tests a machine
          # runs, not something that is said to run by itself.
          expect(squish(find("main").text(:all)).gsub("automated tests", "").scan(/\S*automat\S*/i)).to eq([])
        end
      end
    end
  end

  describe "10. Counting keeps up with the page" do
    context "when a chat reads the page" do
      before { visit "/" }

      it "finds the fixed ids of the new sections: slow-part, thread, lap, loops, levers with lever-1 to lever-3, waits" do
        ids = %w[slow-part thread lap loops levers waits]
        aggregate_failures do
          expect(all("main > section").map { |s| s[:id] } & ids).to eq(ids)
          expect(all("#levers [id]").map { |way| way[:id] }).to eq(%w[lever-1 lever-2 lever-3])
        end
      end

      it "finds which hero the page shows written on the hero: C" do # card 267: B before
        expect(find("[data-testid=hero]")["data-hero-variant"]).to eq(Card247::HERO_VARIANT)
      end
    end

    context "in the browser", browser: true do
      def driver = browser.driver

      # Reduced motion makes the jump to #start instant; reset after each example,
      # because all browser examples share one Chrome.
      def reduce_motion(on)
        features = on ? [{ name: "prefers-reduced-motion", value: "reduce" }] : []
        driver.browser.page.command("Emulation.setEmulatedMedia", features: features)
      end

      after { reduce_motion(false) }

      def settle
        driver.evaluate_async_script(<<~JS)
          const done = arguments[0];
          requestAnimationFrame(() => requestAnimationFrame(() => setTimeout(() => done(true), 150)));
        JS
      end

      # One visit: the page view, a click on View on GitHub (held back, so the browser
      # stays on the page), a click on Set up your loop, a way to install opened, and
      # leaving the page. Returns every event posthog-js captured, from the first on.
      def events_of_a_visit(address = "file://#{File.join(SITE, 'index.html')}")
        recording = driver.browser.page.command("Page.addScriptToEvaluateOnNewDocument", source: Card247::RECORD)
        reduce_motion(true)
        browser.current_window.resize_to(*Card247::DESKTOP)
        driver.visit(address)
        driver.evaluate_async_script("document.fonts.ready.then(() => arguments[0](true))")
        driver.execute_script(<<~JS)
          document.addEventListener("click", (e) => {
            if (e.target.closest && e.target.closest('a[href^="https://"]')) e.preventDefault();
          }, true);
        JS
        settle
        browser.find("[data-testid=hero] a", text: "View on GitHub").click
        browser.find("[data-testid=hero] [data-hero-start]", text: "Set up your loop").click
        settle
        driver.execute_script("document.querySelector('[data-install-way=zip]').open = true")
        settle
        driver.execute_script("window.dispatchEvent(new Event('pagehide'))")
        sleep 0.3
        driver.evaluate_script("window.__captured")
      ensure
        driver.browser.page.command("Page.removeScriptToEvaluateOnNewDocument", identifier: recording["identifier"]) if recording
      end

      # A copy of the site whose hero names another variant, as a later test of two heroes would.
      def with_hero(variant)
        Dir.mktmpdir("site-247") do |copy|
          FileUtils.cp_r(File.join(SITE, "."), copy)
          path = File.join(copy, "index.html")
          html = File.read(path, encoding: "UTF-8")
          other = html.sub(/data-hero-variant="[^"]*"/, %(data-hero-variant="#{variant}"))
          File.write(path, other)
          yield "file://#{path}", other != html
        end
      end

      def heroes(events) = events.map { |e| [e["event"], e["properties"]["hero_variant"]] }

      context "when a visitor opens the page, clicks around and leaves" do
        it "sends with every event, from the page view on, which hero the visitor saw: C" do
          events = events_of_a_visit
          aggregate_failures do
            expect(events.map { |e| e["event"] }).to include(*Card247::COUNTED)
            expect(heroes(events).reject { |_, hero| hero == Card247::HERO_VARIANT }).to eq([])
          end
        end

        it "says with a click on Set up your loop what it said before, plus the hero, and nothing else" do
          click = events_of_a_visit.find { |e| e["event"] == "set_up_your_loop_click" }
          own = click.to_h.fetch("properties", {}).keys.reject { |key| key.start_with?("$") || %w[token distinct_id].include?(key) }
          expect(own).to match_array(Card247::CLICK_SAYS)
        end

        it "still stores nothing in the browser: no cookies, no local or session storage" do
          events = events_of_a_visit
          aggregate_failures do
            expect(heroes(events).map(&:last).uniq).to eq([Card247::HERO_VARIANT])
            expect(driver.evaluate_script("window.posthog.config.cookieless_mode")).to eq("always")
            expect(driver.evaluate_script("document.cookie")).to eq("")
            expect(driver.evaluate_script("localStorage.length")).to eq(0)
            expect(driver.evaluate_script("sessionStorage.length")).to eq(0)
          end
        end
      end

      context "when the page later shows another hero, D, and nothing else changes" do
        it "sends D with every event" do
          with_hero("D") do |address, named|
            events = events_of_a_visit(address)
            aggregate_failures do
              expect(named).to be(true), "the hero does not name its variant, so no other can be put in its place"
              expect(events.map { |e| e["event"] }).to include(*Card247::COUNTED)
              expect(heroes(events).reject { |_, hero| hero == "D" }).to eq([])
            end
          end
        end
      end
    end

    context "when someone reads the privacy notice" do
      it "still reads what the page counts: page views, clicks and how far it is scrolled, nothing you type" do
        visit "/privacy.html"
        expect(page).to have_text(
          "To learn which parts of the page people use, this page counts page views, clicks on the page " \
          "(among them clicks on links that lead to the repository) and how far the page is scrolled. " \
          "It never sends what you type into a field."
        )
      end
    end
  end

  describe "12. Width: nothing scrolls sideways" do
    { "a phone" => Card247::PHONE, "a desktop" => Card247::DESKTOP }.each do |device, size|
      context "when a visitor opens the page on #{device} (#{size.first} px wide)", browser: true do
        it "can not scroll the page sideways, and finds all its sections" do
          m = measured(size)
          aggregate_failures do
            expect(m["sections"]).to eq(Card247::SECTIONS.map(&:first))
            expect(m["scroll_width"]).to be <= m["window_width"]
          end
        end
      end
    end
  end
end
