# Card 172: cards that are ready to be pulled are blue on the story map.
# The colors live in docs/loop-and-ship.md, section "Story map", row "Colors";
# every chat reads them there before it colors a card.
RSpec.describe "172 - Story map: ready cards in blue", story: "172" do
  let(:colors) do
    section = File.read(File.join(ROOT, "docs/loop-and-ship.md"), encoding: "UTF-8")[/^## Story map\n(.*?)(?=^## )/m, 1]
    section.lines.grep(/\A\| Colors \|/).first.to_s
  end

  context "when a chat looks up the color for a card in Ready for Delivery" do
    it "finds blue #2d9bf0 for it" do
      expect(colors).to include("Ready for Delivery `#2d9bf0`")
    end
  end

  context "when a chat looks up the other colors" do
    it "still finds live, in progress, open and open question, with open question winning over ready" do
      aggregate_failures do
        expect(colors).to include("live `#8fd14f`", "in progress `#ff8c00`", "open `#c4c4c4`", "open question pink")
        expect(colors).to match(/open question pink[^|]*also when ready/)
      end
    end
  end
end
