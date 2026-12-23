# Card 161: the old name Digital Product Factory (DPF) is gone from settings,
# scripts and links. What may keep it: history, the move instructions and the
# specs and evals that check the old name is gone.
SETTINGS_MD = File.join(ROOT, "docs/loop-and-ship.md")
OLD_NAMES_161 = /DPF|Digital Product Factory|digital-product-factory/i

# Rows of the two-column table in the section "## <heading>", as { label => value }.
def settings_table_161(heading)
  section = File.read(SETTINGS_MD, encoding: "UTF-8")[/^## #{Regexp.escape(heading)}\n(.*?)(?=^## |\z)/m, 1].to_s
  section.lines.grep(/\A\|/).to_h { |line| line.split("|").map(&:strip)[1, 2] }
end

# Line numbers inside the section "## <heading>" of a Markdown file.
def section_lines_161(lines, heading_pattern)
  inside = false
  lines.each_index.select do |i|
    inside = lines[i].match?(heading_pattern) if lines[i].start_with?("## ")
    inside
  end
end

# Where the old name may stay, and which text in that place is allowed.
# :all allows the whole file; a regexp allows only that text in a line.
ALLOWED_161 = {
  "CHANGELOG.md" => :all, # history
  "spec/site/loop_and_ship_spec.rb" => :all, # checks the old name is gone (OLD_NAME)
  "spec/plugin/loop_and_ship_plugin_spec.rb" => :all, # checks the old plugin is gone (OLD_PLUGIN)
  "spec/docs/no_dpf_leftovers_spec.rb" => :all, # this spec
  "spec/plugin/release_1_0_0_spec.rb" => :all, # checks the old name left the description and the redirect stays (222)
  ".claude-plugin/marketplace.json" => /"digital-product-factory": "loop-and-ship"/, # the redirect from the old name
  "bin/eval" => /\bDPF_WORKTREES\b/, # the old variable, still read once with a note
  "spec/bin/eval_spec.rb" => /\bDPF_WORKTREES\b/,
  "docs/loop-and-ship.md" => %r{Dropbox/Claude/Digital Product Factory} # the folder's real name on Sven's Mac
}.freeze
ALLOWED_DIRS_161 = [
  "plugins/loop-and-ship/skills/commands/setup/", # the move instructions
  "evals/setup/" # since 250 outside the plugin: the move's evals: old-name inputs and graders
].freeze

def old_name_leftovers_161
  files = Dir.chdir(ROOT) { `git ls-files -z`.split("\0") }
  files.flat_map do |path|
    next [] if ALLOWED_DIRS_161.any? { |dir| path.start_with?(dir) } || ALLOWED_161[path] == :all

    full = File.join(ROOT, path)
    next [] unless File.file?(full)

    text = File.binread(full)
    next [] if text.include?("\0") # binary

    lines = text.force_encoding("UTF-8").scrub.lines
    # README: the guide "Switch from the old plugin"; skills: their "Versions" history
    keep = if path == "README.md" then section_lines_161(lines, /\A## Switch from the old plugin/)
           elsif path.end_with?("SKILL.md") then section_lines_161(lines, /\A## Versions/)
           else []
           end
    lines.each_with_index.filter_map do |line, i|
      next if keep.include?(i)

      rest = ALLOWED_161[path] ? line.gsub(ALLOWED_161[path], "") : line
      "#{path}:#{i + 1}: #{line.strip[0, 120]}" if rest.match?(OLD_NAMES_161)
    end
  end
end

RSpec.describe "161 - No DPF leftovers in settings and code", story: "161" do
  context "when someone reads the story map settings in docs/loop-and-ship.md" do
    let(:map) { settings_table_161("Story map") }

    it "finds board and frame under the name they have now" do
      aggregate_failures do
        expect(map["Board"]).to include("https://miro.com/app/board/uXjVEFBXO_k=/").and include("Loop and Ship Story Map")
        expect(map["Frame"]).to eq("Loop and Ship Story Map (3458764692744707965)")
        expect("#{map['Board']} #{map['Frame']}").not_to match(OLD_NAMES_161)
      end
    end

    it "finds layout notes that match the board: frame size and band positions" do
      aggregate_failures do
        # Positions change whenever the map grows (182): check that they are named, not their numbers.
        expect(map["Layout notes"]).to match(/frame 3184 x \d+/)
        expect(map["Layout notes"]).to match(/Public launch y \d+-\d+, Team adoption y \d+-\d+, Later y \d+-\d+/)
        expect(map["Layout notes"]).to include("Live")
        expect(map["Layout notes"]).not_to include("3184 x 2048")
      end
    end
  end

  context "when someone opens the design canvas from the settings" do
    it "lands on the current canvas, not the old DPF landing page draft" do
      canvas = settings_table_161("Design")["Canvas"]
      aggregate_failures do
        expect(canvas).to include("https://claude.ai/artifact/3sDkU6A8m7ppRmuHvqBwW6")
        expect(canvas).not_to include("5XyEifVM3Za4LPA7RHJAKs")
      end
    end
  end

  context "when someone reads the README on where bin/eval keeps its worktrees" do
    it "finds the variable LOOP_AND_SHIP_WORKTREES" do
      evals = File.read(File.join(ROOT, "README.md"), encoding: "UTF-8")[/^## Evals\n.*?(?=^## )/m]
      expect(evals).to include("$LOOP_AND_SHIP_WORKTREES")
    end
  end

  context "when someone reads the specs" do
    it "their titles follow the cards' current titles" do
      titles = Dir[File.join(ROOT, "spec/**/*_spec.rb")].flat_map { |f| File.read(f, encoding: "UTF-8").scan(/RSpec\.describe "([^"]*)"/).flatten }
      aggregate_failures do
        expect(titles).to include("69 - Landing page on GitHub Pages", "69 - Landing page on GitHub Pages: publishing")
        expect(titles.grep(/\A69 - /)).to all(start_with("69 - Landing page on GitHub Pages"))
      end
    end

    it "no spec file or constant is named after the factory" do
      aggregate_failures do
        expect(Dir.chdir(ROOT) { Dir["{bin,spec}/**/*factory*"] }).to be_empty
        # this file itself names the pattern, so it is left out
        expect((Dir[File.join(ROOT, "spec/**/*.rb")] - [__FILE__]).flat_map { |f| File.read(f, encoding: "UTF-8").scan(/\b[A-Z_]*FACTORY[A-Z_]*\b/) }).to be_empty
      end
    end
  end

  context "when someone searches the repo for DPF, Digital Product Factory and digital-product-factory" do
    it "finds them only in history, the move instructions and the specs that check the old name is gone" do
      expect(old_name_leftovers_161).to be_empty, "leftovers:\n#{old_name_leftovers_161.join("\n")}"
    end
  end
end
