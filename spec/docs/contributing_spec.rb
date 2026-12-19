# Card 169: CONTRIBUTING.md says how to propose a change and under which license
# a contribution stands. Answers by Sven, control room, 2026-12-19 17:02 to 17:07.
module Card169
  FILE = File.join(ROOT, "CONTRIBUTING.md")
  README = File.join(ROOT, "README.md")
  NEW_ISSUE = "https://github.com/5v3n/loop-and-ship/issues/new"

  module_function

  def text = File.exist?(FILE) ? File.read(FILE, encoding: "UTF-8") : ""

  # The file's sections by heading ("## Heading" => body), "" for a missing one.
  def section(heading) = text[/^## #{Regexp.escape(heading)}\n(.*?)(?=^## |\z)/m, 1].to_s
end

RSpec.describe "169 - CONTRIBUTING.md: how to contribute", story: "169" do
  context "when someone looks for how to contribute" do
    it "finds CONTRIBUTING.md at the repo root, linked from the README's section Contributing and its contents" do
      readme = File.read(Card169::README, encoding: "UTF-8")
      contributing = readme[/^## Contributing\n(.*?)(?=^## |\z)/m, 1].to_s

      aggregate_failures do
        expect(File).to exist(Card169::FILE)
        expect(readme).to include("[Contributing](#contributing)")
        expect(contributing).to include("](CONTRIBUTING.md)")
        expect(readme.index("## Contributing").to_i).to be < readme.index("## License").to_i,
                                                       "the section Contributing comes before License, which stays last"
      end
    end

    it "reads first: Ideas are welcome, pull requests are better." do
      first_paragraph = Card169.text.split(/\n{2,}/).find { |p| !p.start_with?("#") }.to_s
      expect(first_paragraph).to include("Ideas are welcome, pull requests are better.")
    end
  end

  context "when someone wants to propose a change, however small" do
    it "opens an issue first, a single line is enough, Sven turns it into a card, and the pull request names it" do
      issue_first = Card169.section("An issue first")

      aggregate_failures do
        expect(issue_first).to include(Card169::NEW_ISSUE)
        expect(issue_first).to match(/small/i)
        expect(issue_first).to match(/one line/i)
        expect(issue_first).to match(/Sven turns it into a card/)
        expect(issue_first).to include("Refs #")
        expect(issue_first).to match(/no pull request without its card/i)
      end
    end
  end

  context "when someone opens a pull request" do
    it "keeps it to one problem, with a complete description: what changes, the card, red and green" do
      one_problem = Card169.section("One problem per pull request")

      aggregate_failures do
        expect(one_problem).not_to be_empty, "CONTRIBUTING.md has no section \"## One problem per pull request\""
        expect(one_problem).to match(/what changes/i)
        expect(one_problem).to match(/\bcard\b/i)
        expect(one_problem).to match(/\bred\b/i).and(match(/\bgreen\b/i))
      end
    end

    it "writes the specs or eval cases first, and for a skill runs the evals and reports with and without the change" do
      first = Card169.section("Specs and eval cases first")

      aggregate_failures do
        expect(first).not_to be_empty, "CONTRIBUTING.md has no section \"## Specs and eval cases first\""
        expect(first).to match(/fail/i)
        expect(first).to include("bundle exec rspec")
        expect(first).to include("claude plugin eval") # Sven, 19:20: says what runs
        expect(first).to include("bin/eval") # Sven, 19:16: the repo's own runner, one case per call
        expect(first).to match(/with and without/i)
      end
    end
  end

  context "when someone asks under which license a contribution stands" do
    it "learns: the MIT License like the repo, no separate agreement, no sign-off line" do
      license = Card169.section("License")

      aggregate_failures do
        expect(license).to include("[MIT License](LICENSE)")
        expect(license).to match(/no (separate )?Contributor License Agreement/i)
        expect(license).to match(/no `?Signed-off-by`? line/i)
      end
    end
  end

  context "when someone has a question" do
    it "asks in a GitHub issue, not by e-mail, and learns that Sven reviews and merges" do
      questions = Card169.section("Questions")

      aggregate_failures do
        expect(questions).to include(Card169::NEW_ISSUE)
        expect(questions).to match(/not by e-mail/i)
        expect(questions).to match(/Sven reviews and merges/)
        expect(Card169.text).not_to match(/[\w.+-]+@[\w-]+\.[\w.-]+/), "CONTRIBUTING.md names an e-mail address"
      end
    end
  end
end
