# Card 196: after Sven's go to release, the control room fast-forwards
# `production` itself (fast-forward only), checks the deploy and closes the
# cards; for a plugin release it also creates the tag and the GitHub release.
# The go stays with Sven: no standing go for `production`. Where the session
# cannot push or create a release, it gives the commands, as before.
module Card196
  SETTINGS = File.join(ROOT, "docs/loop-and-ship.md")
  CLAUDE_MD = File.join(ROOT, "CLAUDE.md")

  module_function

  def text(path) = File.read(path, encoding: "UTF-8")

  # Rows of the two-column tables in the section "## <heading>", as { label => value };
  # an escaped pipe (\|) inside a cell stays in the cell.
  def rows(heading)
    section = text(SETTINGS)[/^## #{Regexp.escape(heading)}\n(.*?)(?=^## |\z)/m, 1].to_s
    section.lines.grep(/\A\|/).map { |line| line.split(/(?<!\\)\|/).map(&:strip)[1, 2] }
           .reject { |label, _| label.nil? || label.empty? || label.start_with?("---") }
           .to_h
  end

  # The bullets of the section "## <heading>" in a file, joined.
  def section(path, heading) = text(path)[/^## #{Regexp.escape(heading)}\n(.*?)(?=^## |\z)/m, 1].to_s
end

RSpec.describe "196 - Control room fast-forwards production after the release go", story: "196" do
  let(:code) { Card196.rows("Code and environments") }
  let(:people) { Card196.rows("People") }

  context "when Sven gives the go to release" do
    it "finds that the control room fast-forwards production itself, fast-forward only, and checks the deploy" do
      aggregate_failures do
        expect(code["Production"]).to include("after Sven's go to release, the control room fast-forwards it")
        expect(code["Production"]).to include("never a force-push", "never a commit of its own")
        expect(code["Release"]).to include("the control room fast-forwards `production`", "checks the deploy", "closes the released issues")
      end
    end

    it "finds no rule left that only Sven moves production" do
      aggregate_failures do
        [Card196::SETTINGS, Card196::CLAUDE_MD].each do |file|
          expect(Card196.text(file)).not_to match(/only Sven (fast-forwards|moves)|Sven fast-forwards/)
        end
      end
    end
  end

  context "when the release is a plugin release" do
    it "finds that the control room creates the tag and the GitHub release with the CHANGELOG section as notes" do
      aggregate_failures do
        expect(people["Sets release tags"]).to include("the control room, after Sven's go to release")
        expect(people["Sets release tags"]).not_to include("agents may not create tags")
        expect(code["Release"]).to include("creates the tag and the GitHub release `vX.Y.Z`", "the CHANGELOG section as notes")
      end
    end
  end

  context "when a chat looks for who decides a release" do
    it "finds the go with Sven and no standing go for production" do
      aggregate_failures do
        expect(people["Gives the go to merge and release"]).to eq("Sven Kräuter")
        expect(people.keys.grep(/standing go: (release|production)/i)).to be_empty
        expect(code["Production"]).to include("no standing go")
        expect(Card196.section(Card196::CLAUDE_MD, "Branches")).to include("after Sven's go to release", "no standing go")
      end
    end
  end

  context "when the session cannot push to production or create a release" do
    it "finds that it says so and gives the commands, as before" do
      aggregate_failures do
        expect(code["Release extras"]).to include("where the session cannot push or create a release, it says so and gives")
        expect(code["Release extras"]).to include("git push origin <full 40-character merge sha>:production", "gh release create vX.Y.Z --target <sha>")
      end
    end
  end
end
