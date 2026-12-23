# Card 269: the plugin carries its logo for Claude's plugin list. Anthropic's directory
# takes a square PNG or JPEG of 512 to 2048 pixels a side and under 2 MB, inside the
# plugin's folder, named by "icon" in plugin.json; there is one picture for every size
# and for light and dark, so it has no tile and a transparent background.
#
# What it does not check: whether Claude shows the icon for a marketplace that people
# add themselves (undocumented; looked at by hand after the release).
require "digest"
require "json"

module Card269
  PLUGIN_DIR = File.join(ROOT, "plugins/loop-and-ship")
  # The approved picture: design canvas version 1798014756-d653, draft 4, L (Sven,
  # 2026-12-23). A new picture needs a new approval, then its digest goes here.
  APPROVED = "97475cc92893f5cce987962380c159742a7456270f2bc89437eb19580214da66"
  PNG_SIGNATURE = "\x89PNG\r\n\x1A\n".b
  RGBA = 6

  module_function

  def icon = JSON.parse(File.read(File.join(PLUGIN_DIR, ".claude-plugin/plugin.json"), encoding: "UTF-8"))["icon"]
  def path = File.expand_path(icon.to_s, PLUGIN_DIR)
  def bytes = icon && File.file?(path) ? File.binread(path) : "".b

  # Width, height and colour type from the PNG's first chunk (IHDR).
  def header = bytes.byteslice(16, 10).to_s.unpack("NNCC")
end

RSpec.describe "269 - Logo in Claude's plugin list", story: "269" do
  context "when Claude or Anthropic's directory looks for the plugin's icon" do
    it "finds it named in plugin.json, as a file inside the plugin's folder" do
      aggregate_failures do
        expect(Card269.icon).to start_with("./")
        expect(Card269.path).to start_with("#{Card269::PLUGIN_DIR}/")
        expect(File.file?(Card269.path)).to be(true)
      end
    end

    it "gets a square PNG of 512 to 2048 pixels a side, under 2 MB" do
      width, height, = Card269.header
      aggregate_failures do
        expect(Card269.bytes).to start_with(Card269::PNG_SIGNATURE)
        expect(width).to eq(height).and be_between(512, 2048)
        expect(Card269.bytes.bytesize).to be < 2 * 1024 * 1024
      end
    end
  end

  context "when someone sees the icon in a light or a dark list" do
    it "stands free, because the picture can be transparent" do
      expect(Card269.header.last).to eq(Card269::RGBA)
    end

    it "is the picture Sven approved" do
      expect(Digest::SHA256.hexdigest(Card269.bytes)).to eq(Card269::APPROVED)
    end
  end
end
