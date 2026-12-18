# Card 182: the Live area grows by two card rows, so done cards leave the band
# being pulled. The layout notes in docs/loop-and-ship.md say where things are.
RSpec.describe "182 - Story map: room for done cards in the Live area", story: "182" do
  let(:rows) do
    section = File.read(File.join(ROOT, "docs/loop-and-ship.md"), encoding: "UTF-8")[/^## Story map\n(.*?)(?=^## )/m, 1]
    section.lines.grep(/\A\|/).to_h { |line| line.split("|").map(&:strip)[1, 2] }
  end

  context "when a chat places a card after the growth" do
    it "finds the taller Live area and the bands moved down by 262" do
      aggregate_failures do
        expect(rows["Layout notes"]).to include("frame 3184 x 3386")
        expect(rows["Layout notes"]).to include("y 240-1481")
        expect(rows["Layout notes"]).to include("Public launch y 1493-1877", "Team adoption y 1908-2733", "Later y 2765-3341")
      end
    end
  end

  context "when a card closes and frees its sticker" do
    it "finds that the freed sticker is deleted without asking" do
      expect(rows["Pull order stickers"]).to include("a sticker freed by a closed card is deleted without asking")
    end
  end
end
