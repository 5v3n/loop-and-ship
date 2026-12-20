# Card 215: the landing page says how long a card takes with the 85th percentile, the
# usual Kanban measure, next to the median. One sentence changes, the one under the
# big number "49 min" in the waiting section; the big number, the headline, the bar
# and the footnote stay as card 212 (clear for first-time visitors) left them.
# Words only, no design draft (acceptance criterion 4).
require "digest"

module Card215
  BIG_NUMBER = "49 min"
  SENTENCE = "Half of the cards are live within 49 minutes of the go-ahead, 85 % within 6 hours. " \
             "Acceptance test and build included."
  REPLACED = "The median card, from the go-ahead to start it until it is live."

  # Source: status history of the 33 cards with Done between 12 and 18 December 2026,
  # counted from the first delivery status to Done (the flow dashboard's clock; control
  # room, 2026-12-20). Delivery times in minutes, one decimal, sorted.
  DELIVERY_MINUTES = [
    10.1, 10.3, 11.5, 14.8, 17.7, 19.9, 24.2, 27.1, 30.9, 34.1, 34.2,
    40.2, 40.8, 43.4, 45.0, 48.0, 48.9, 49.6, 55.0, 58.0, 79.1, 82.0,
    157.0, 157.9, 188.0, 189.0, 205.9, 356.9, 387.0, 665.0, 970.1, 2708.1, 2869.5
  ].freeze

  # What stays, compared with the page on main at 9806260 (after card 212) without
  # pinning its words and numbers a second time: card 212's spec holds them. Each
  # entry is the fingerprint of the text as visitors read it.
  ON_MAIN = {
    "headline" => "8c597c8abc0946ad",
    "bar" => "65ef0f1ab485e215",
    "footnote" => "6f62796d4d7c2d56"
  }.freeze

  module_function

  # Percentile by linear interpolation between the two neighbouring values: the place
  # is share x (count - 1), counted from 0.
  def percentile(sorted, share)
    place = share * (sorted.size - 1)
    below, above = sorted[place.floor], sorted[place.ceil]
    below + (above - below) * (place - place.floor)
  end

  def median_minutes = percentile(DELIVERY_MINUTES, 0.5)
  def percentile_85_hours = percentile(DELIVERY_MINUTES, 0.85) / 60.0

  # The stats of the waiting section as [big number, sentence below].
  def stats(page)
    page.all("#waiting .stats p").map { |p| [p.first("b").text, p.first("span").text] }
  end

  # The parts that stay, as visitors read them. The bar: its spoken label, the numbers
  # in its four parts and the key below it.
  def unchanged_parts(page)
    figure = page.find("#waiting figure.waits")
    bar = [figure.find(".waits-bar")["aria-label"]] + figure.all(".waits-bar span").map(&:text) +
          figure.all(".waits-key li").map(&:text)
    { "headline" => page.find("#waiting h2").text, "bar" => bar.join(" | "), "footnote" => figure.find("figcaption").text }
  end

  def fingerprint(text) = Digest::SHA256.hexdigest(text)[0, 16]
end

RSpec.describe "215 - Landing page: delivery time as the 85th percentile", story: "215" do
  before { visit "/" }

  context "when a visitor who knows flow metrics reads how long a card takes" do
    it "reads under the big number that half of the cards are live within 49 minutes, and 85 % within 6 hours" do
      aggregate_failures do
        expect(Card215.stats(page).to_h[Card215::BIG_NUMBER]).to eq(Card215::SENTENCE)
        expect(find("#waiting").text).not_to include(Card215::REPLACED)
      end
    end

    it "still sees 49 min as the big number, first in the section" do
      expect(Card215.stats(page).first.first).to eq(Card215::BIG_NUMBER)
    end

    it "finds the headline, the bar and the footnote word for word as they were" do
      aggregate_failures do
        Card215.unchanged_parts(page).each do |part, text|
          expect(Card215.fingerprint(text)).to eq(Card215::ON_MAIN.fetch(part)),
                                               "the #{part} is no longer the one on main at 9806260; it reads: #{text}"
        end
      end
    end
  end

  context "when the numbers of that sentence are counted from the 33 cards, the way the flow dashboard counts" do
    it "gets 49 minutes as the median and 6.0 hours as the 85th percentile by linear interpolation" do
      times = Card215::DELIVERY_MINUTES
      aggregate_failures do
        expect(times.size).to eq(33)
        expect(times).to eq(times.sort)
        expect(Card215.median_minutes.round(1)).to eq(48.9)
        expect(Card215.percentile_85_hours.round(1)).to eq(6.0)
        expect(Card215::BIG_NUMBER).to eq("#{Card215.median_minutes.round} min")
        expect(Card215::SENTENCE).to start_with(
          "Half of the cards are live within #{Card215.median_minutes.round} minutes of the go-ahead, " \
          "85 % within #{Card215.percentile_85_hours.round} hours."
        )
      end
    end
  end
end
