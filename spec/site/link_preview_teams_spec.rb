require "zlib"

# Card 185: in Teams' small link card (a link inside a message with text) the
# preview picture still shows the whole mark, centred, and nothing is cut at the
# sides. Teams shows the picture 120 x 95 px, cropped around its centre: of the
# 1200 x 630 picture only x 202 to 998 stay visible (Sven's screenshot,
# 2026-12-18). Design draft J v2 approved by Sven on 2026-12-18 22:17, version
# 1797628595-3227 on the 150 canvas: the mark centred above the statement and the
# address, everything inside that centre.
#
# Checked on the picture file in site/ itself, pixel by pixel. Whether Teams
# really shows it so is checked after the release (criterion 4), and how the
# picture looks against draft J v2 in the acceptance. The tags the apps read stay
# checked by the spec of card 159.
#
# Card 257 (link preview picture follows the positioning): design draft N,
# approved by Sven on 2026-12-22 11:14, version 1797934383-c794 on the 150 canvas,
# artboard Preview-N: the layout of draft J v2 on the dark ground (#141B34), the
# mark and the claim in white, the address in light grey-blue (#C9CEDD, as in the
# design; Sven, 11:22), the claim in three lines ("Build at AI speed." / "Stay in
# control" / "without the long waits."). New address
# link-preview-v3.png; the file of draft J v2 stays, so previews already sent keep
# their picture. How the picture looks against draft N is the acceptance; how
# Teams and LinkedIn show it is looked at after the release (criterion 6).
RSpec.describe "185 - Link preview: readable in Teams' small card", story: "185" do
  picture = File.join(SITE, "link-preview-v3.png")
  background = [0x14, 0x1B, 0x34] # draft N's dark ground (257)
  white = [0xFF, 0xFF, 0xFF]
  address_grey = [0xC9, 0xCE, 0xDD] # draft N's address
  teams_keeps = 202..997 # the columns Teams' small card shows

  # The picture's pixels as rows of [r, g, b], read without an image library.
  def pixels(path)
    data = File.binread(path)
    width = height = bpp = nil
    idat = +""
    pos = 8
    while pos < data.bytesize
      length, type = data[pos, 8].unpack("Na4")
      body = data[pos + 8, length]
      case type
      when "IHDR"
        width, height, depth, color = body.unpack("NNCC")
        raise "only 8-bit RGB or RGBA pictures are read here" unless depth == 8 && [2, 6].include?(color)

        bpp = color == 6 ? 4 : 3
      when "IDAT" then idat << body
      end
      pos += 12 + length
    end
    raw = Zlib::Inflate.inflate(idat).bytes
    stride = width * bpp
    previous = Array.new(stride, 0)
    (0...height).map do |y|
      filter = raw[y * (stride + 1)]
      line = raw[y * (stride + 1) + 1, stride]
      line.each_index do |i|
        left = i >= bpp ? line[i - bpp] : 0
        up = previous[i]
        up_left = i >= bpp ? previous[i - bpp] : 0
        line[i] = (line[i] + case filter
                             when 0 then 0
                             when 1 then left
                             when 2 then up
                             when 3 then (left + up) / 2
                             when 4
                               p = left + up - up_left
                               pa, pb, pc = (p - left).abs, (p - up).abs, (p - up_left).abs
                               pa <= pb && pa <= pc ? left : (pb <= pc ? up : up_left)
                             end) & 0xFF
      end
      previous = line
      line.each_slice(bpp).map { |px| px.first(3) }
    end
  end

  # Rows of the picture that hold something besides the background, in blocks of
  # consecutive rows, each with the first and last column it uses.
  def blocks(rows, background)
    found = []
    rows.each_with_index do |row, y|
      columns = row.each_index.reject { |x| row[x] == background }
      if columns.empty?
        found.last[:open] = false if found.last
      elsif found.last&.fetch(:open)
        found.last.merge!(bottom: y, left: [found.last[:left], columns.first].min, right: [found.last[:right], columns.last].max)
      else
        found << { top: y, bottom: y, left: columns.first, right: columns.last, open: true }
      end
    end
    found
  end

  # Teams keeps a picture by its address: after draft J went live on 2026-12-18
  # 22:35 under the old name, Teams still showed draft G (Sven's screenshot 22:36)
  # while iMessage showed J. A new design gets a new file name, so every app
  # fetches it afresh.
  # Card 257: the same holds for draft N, which gets v3; v2 stays for previews
  # already sent.
  it "names the picture of draft N by an address no app has kept an older draft under", story: "257" do
    visit "/"
    image = first("meta[property='og:image']", visible: :all, minimum: 0)&.[](:content)
    aggregate_failures do
      expect(image).to eq("https://loopandship.com/link-preview-v3.png")
      expect(File.exist?(File.join(SITE, "link-preview.png"))).to be(false),
                                                                  "site/link-preview.png (draft G's address) is still there"
      expect(File.exist?(File.join(SITE, "link-preview-v2.png"))).to be(true),
                                                                     "site/link-preview-v2.png (draft J v2) is gone, previews already sent lose their picture"
    end
  end

  it "is made by bin/link-preview from the design file of draft N", story: "257" do
    script = File.read(File.join(ROOT, "bin", "link-preview"))
    draft = File.join(ROOT, "design", "link-preview-n.html")
    aggregate_failures do
      expect(script).to include('"link-preview-n.html"').and include('"link-preview-v3.png"')
      expect(File.file?(draft)).to be(true), "design/link-preview-n.html is missing"
      if File.file?(draft)
        text = File.read(draft)
        expect(text).to include("Build at AI speed.<br>Stay in control<br>without the long waits.")
        expect(text).to include("background: #141B34")
      end
    end
  end

  let(:rows) do
    raise "site/link-preview-v3.png is missing" unless File.file?(picture)

    pixels(picture)
  end
  let(:content) { blocks(rows, background) }

  it "keeps everything inside the centre Teams shows, so nothing is cut at the sides" do
    outside = rows.each_with_index.flat_map do |row, y|
      row.each_index.reject { |x| teams_keeps.cover?(x) || row[x] == background }.map { |x| [x, y] }
    end
    expect(outside).to be_empty,
                       "#{outside.size} pixels outside x 202 to 997, e.g. at #{outside.first(3).inspect}"
  end

  it "shows the whole mark on top, centred and big enough to see in the small card" do
    mark = content.first
    aggregate_failures do
      expect(mark).not_to be_nil, "the picture is empty"
      next unless mark

      centre = (mark[:left] + mark[:right]) / 2.0
      expect(centre).to be_within(3).of(600), "the mark is centred at x #{centre}, not 600"
      expect(mark[:right] - mark[:left]).to be >= 300, "the mark is #{mark[:right] - mark[:left]} px wide"
      expect(mark[:top]).to be > 0, "the mark touches the top edge"
    end
  end

  it "shows the claim in three lines and the address below the mark, for the large cards", story: "257" do
    below = content.drop(1)
    aggregate_failures do
      expect(below.size).to eq(4), "below the mark: #{below.size} blocks, not three lines of the claim and the address"
      expect(below.last&.fetch(:bottom)).to be < 629, "the address touches the bottom edge"
    end
  end

  it "draws the mark and the claim in white and the address in light grey-blue on the dark ground", story: "257" do
    count = ->(block, colour) { rows[block[:top]..block[:bottom]].sum { |row| row[block[:left]..block[:right]].count(colour) } }
    aggregate_failures do
      expect([rows.first.first, rows.last.last]).to all(eq(background)), "the corners are not draft N's dark ground"
      content[0...-1].each_with_index do |block, i|
        expect(count.call(block, white)).to be > 0, "block #{i + 1} (rows #{block[:top]} to #{block[:bottom]}) has no white pixel"
      end
      if (address = content.last)
        expect(count.call(address, address_grey)).to be > 0, "the address (rows #{address[:top]} to #{address[:bottom]}) is not in #C9CEDD"
        expect(count.call(address, white)).to eq(0), "the address has white pixels, draft N sets it in #C9CEDD"
      end
    end
  end
end
