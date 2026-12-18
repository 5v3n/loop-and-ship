# Card 83: Loop and Ship's own settings for `/flow-dashboard` live in docs/loop-and-ship.md.
# The section must have every row the setup template has, with the
# values agreed for its own dashboard.
FLOW_SETTINGS_MD = File.join(ROOT, "docs/loop-and-ship.md")
SETUP_TEMPLATE = File.join(ROOT, "plugins/loop-and-ship/skills/commands/setup/factory-template.md")

# Rows of the two-column table in the section "## <heading>", as { label => value }.
def settings_rows(file, heading)
  section = File.read(file, encoding: "UTF-8")[/^## #{Regexp.escape(heading)}\n(.*?)(?=^## |\z)/m, 1]
  return {} unless section

  section.lines.grep(/\A\|/).map { |line| line.split("|").map(&:strip)[1, 2] }
         .reject { |label, _| label.nil? || label.empty? || label.start_with?("---") }
         .to_h
end

RSpec.describe "83 - Flow dashboard: settings section in docs/loop-and-ship.md", story: "83" do
  let(:settings) { settings_rows(FLOW_SETTINGS_MD, "Flow dashboard") }

  context "when /flow-dashboard reads Loop and Ship's own settings" do
    it "finds the section with every row the setup template has" do
      expected = settings_rows(SETUP_TEMPLATE, "Flow dashboard").keys
      expect(expected).not_to be_empty
      expect(settings.keys).to match_array(expected)
    end

    it "finds the values agreed for its own dashboard" do
      aggregate_failures do
        expect(settings["Dashboard"]).to include("https://claude.ai/artifact/7F8EB4fk4ZysRCG69e2Ne2")
        expect(settings["Cumulative flow interval"]).to start_with("15 minutes")
        expect(settings["Unit"]).to eq("minutes")
        expect(settings["Bands first"]).to start_with("Public launch, then Team adoption, then Later")
        expect(settings["History reliable since"]).to match(/\A(\d{4}-\d{2}-\d{2}( \d{2}:\d{2})?|start)\b/)
      end
    end

    it "takes statuses, commitment point and active statuses from the status table, not from this section" do
      expect(settings["Commitment point changes"]).to include("status table")
    end
  end
end
