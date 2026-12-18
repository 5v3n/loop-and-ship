# Card 176: every open card of the band being pulled carries a sticker with
# its place in the pull order. How the stickers look and who keeps them lives
# in docs/loop-and-ship.md, section "Story map", so every chat keeps them alike.
RSpec.describe "176 - Story map: pull order stickers", story: "176" do
  let(:row) do
    section = File.read(File.join(ROOT, "docs/loop-and-ship.md"), encoding: "UTF-8")[/^## Story map\n(.*?)(?=^## )/m, 1]
    section.lines.grep(/\A\| Pull order stickers \|/).first.to_s
  end

  context "when a chat changes a rank, closes a card or adds one to the band" do
    it "finds what the stickers count and when to renumber them" do
      aggregate_failures do
        expect(row).to include("01, 02, ...", "counted by rank among the band's open cards")
        expect(row).to include("done and canceled cards carry none")
        expect(row).to include("in the same step as the ranks")
      end
    end

    it "finds how a sticker looks and where it sits on its card" do
      aggregate_failures do
        expect(row).to include("48 x 32", "`#141b34`", "top-right corner", "x = card x + 280, y = card y - 14")
        expect(row).to include("does not move with its card")
      end
    end
  end
end
