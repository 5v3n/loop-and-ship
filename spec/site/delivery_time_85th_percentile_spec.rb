# Card 215: the landing page says how long a card takes with the 85th percentile, the
# usual Kanban measure, next to the median. One sentence changes, the one under the
# big number "49 min" in the waiting section; the big number, the headline, the bar
# and the footnote stay as card 212 (clear for first-time visitors) left them.
# Words only, no design draft (acceptance criterion 4).
#
# Card 247 (landing page and README: positioning and hero; design version
# 1797870004-d528) took that sentence, the big number, the headline, the bar and the
# footnote off the page: the delivery time is now stated on the 66 cards of two
# products (52 minutes, 85 % within 3.1 hours; spec/site/positioning_and_hero_spec.rb).
# The three examples that read them on the page left with them. What stays is how the
# numbers of Loop and Ship's own 33 cards are counted: the chart's source line still
# names their median, 49 minutes.

module Card215
  BIG_NUMBER = "49 min"
  SENTENCE = "Half of the cards are live within 49 minutes of the go-ahead, 85 % within 6 hours. " \
             "Acceptance test and build included."
  # Source: status history of the 33 cards with Done between 12 and 18 December 2026,
  # counted from the first delivery status to Done (the flow dashboard's clock; control
  # room, 2026-12-20). Delivery times in minutes, one decimal, sorted.
  DELIVERY_MINUTES = [
    10.1, 10.3, 11.5, 14.8, 17.7, 19.9, 24.2, 27.1, 30.9, 34.1, 34.2,
    40.2, 40.8, 43.4, 45.0, 48.0, 48.9, 49.6, 55.0, 58.0, 79.1, 82.0,
    157.0, 157.9, 188.0, 189.0, 205.9, 356.9, 387.0, 665.0, 970.1, 2708.1, 2869.5
  ].freeze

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
end

RSpec.describe "215 - Landing page: delivery time as the 85th percentile", story: "215" do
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
