# Card 250: who installs Loop and Ship through a marketplace gets the plugin's whole
# folder. It holds only what people use: the manifest with its icon, and the skills.
# The eval cases live in evals/ at the top of the repository; bin/eval puts both
# together when they run (spec/bin/eval_spec.rb). No file is executable, so no version
# carries a warning about changed executable files.
#
# What it does not check: what claude.ai says on the plugin's page and when someone
# adds it. A person looks at that after the release (point 7 of the card).
require "json"
require "open3"
require "tmpdir"
require "fileutils"

module Card250
  PLUGIN = "plugins/loop-and-ship"
  OLD_EVALS = "#{PLUGIN}/evals"
  RENDER = "#{PLUGIN}/skills/practices/rails-render-hosting"

  # Where the path of the folder that bin/eval puts together may be named: the runner
  # itself, git's ignore list, the zips (older tags still hold the cases) and history.
  MAY_NAME_IT = %w[.gitignore CHANGELOG.md bin/eval bin/build-zips].freeze

  module_function

  def text(name) = File.read(File.join(ROOT, name), encoding: "UTF-8")

  # What git holds under a path, as { path => mode }: exactly what a marketplace copies.
  def tracked(path)
    out, status = Open3.capture2("git", "ls-files", "-s", "-z", "--", path, chdir: ROOT)
    raise "git ls-files failed" unless status.success?

    out.split("\0").to_h { |line| [line.split("\t", 2).last, line[0, 6]] }
  end

  def skills = JSON.parse(text("#{PLUGIN}/.claude-plugin/plugin.json"))["skills"].map { |s| "#{PLUGIN}/#{s.delete_prefix('./')}/" }
end

RSpec.describe "250 - Installed plugin without the eval cases", story: "250" do
  context "when someone installs the plugin from a marketplace" do
    let(:files) { Card250.tracked(Card250::PLUGIN) }

    it "gets the manifest, the icon and the skills it lists, and nothing else" do
      belongs = ->(f) { f.start_with?("#{Card250::PLUGIN}/.claude-plugin/", *Card250.skills) }
      aggregate_failures do
        expect(files.keys).to include("#{Card250::PLUGIN}/.claude-plugin/plugin.json", "#{Card250::PLUGIN}/.claude-plugin/icon.png")
        expect(files.keys.reject(&belongs).size).to eq(0), "#{files.keys.reject(&belongs).size} other files, e.g. #{files.keys.reject(&belongs).first}"
      end
    end

    it "gets no executable file" do
      executable = files.select { |_, mode| mode == "100755" }.keys
      expect(executable.size).to eq(0), "#{executable.size} executable files, e.g. #{executable.last}"
    end
  end

  # The one script a product copies: its Build Command must not lean on a file mode
  # that a copy out of the plugin no longer brings along.
  context "when a product on Render takes the build script from the skill" do
    let(:command) { "bash bin/render-build.sh" }

    it "is told a Build Command that runs the script without it being executable" do
      aggregate_failures do
        expect(Card250.text("#{Card250::RENDER}/SKILL.md")).to include("Build Command: `#{command}`")
        expect(Card250.text("#{Card250::RENDER}/scripts/render-build.sh")).to include("Build Command to: #{command}")
      end
    end

    it "builds with that command: gems, assets, database" do
      Dir.mktmpdir do |app|
        log = File.join(app, "log")
        FileUtils.mkdir_p(File.join(app, "bin"))
        FileUtils.cp(File.join(ROOT, Card250::RENDER, "scripts/render-build.sh"), File.join(app, "bin/render-build.sh"))
        FileUtils.chmod(0o644, File.join(app, "bin/render-build.sh"))
        %w[bundle rails].each do |tool|
          File.write(File.join(app, "bin", tool), "#!/bin/sh\necho \"#{tool} $*\" >> '#{log}'\n")
          FileUtils.chmod(0o755, File.join(app, "bin", tool))
        end
        out, status = Open3.capture2e({ "PATH" => "#{app}/bin:#{ENV.fetch('PATH')}" }, *command.split, chdir: app)
        expect(status).to be_success, out
        expect(File.readlines(log, chomp: true)).to eq(["bundle install", "rails assets:precompile", "rails assets:clean", "rails db:migrate"])
      end
    end
  end

  context "when someone looks for the eval cases" do
    it "finds them in evals/ at the top of the repository, one folder per skill" do
      folders = Card250.tracked("evals").keys.map { |f| f.split("/")[1] }.uniq
      aggregate_failures do
        expect(folders).to include("setup", "ground-rules", "to-spec")
        expect(folders - Card250.skills.map { |s| File.basename(s) }).to eq([])
      end
    end

    it "finds the scripts that place a case's input files still executable" do
      scripts = Card250.tracked("evals").select { |f, _| f.end_with?("/place-files.sh") }
      aggregate_failures do
        expect(scripts).not_to be_empty
        expect(scripts.values.uniq).to eq(["100755"])
      end
    end

    it "is never asked by git to commit the copy bin/eval makes in the plugin, or its results" do
      _, status = Open3.capture2("git", "check-ignore", "-q", "#{Card250::OLD_EVALS}/setup/some-case/case.yaml", chdir: ROOT)
      expect(status).to be_success
    end
  end

  context "when someone reads where the cases are and how to run them" do
    let(:readme) { Card250.text("README.md")[/^## Evals\n.*?(?=^## )/m] }
    let(:contributing) { Card250.text("CONTRIBUTING.md")[/^## Specs and eval cases first\n.*?(?=^## )/m] }
    let(:settings) { Card250.text("docs/loop-and-ship.md") }

    it "reads the new place in README, CONTRIBUTING and the settings" do
      aggregate_failures do
        expect(readme).to include("[`evals/`](evals)").and include("not part of the plugin people install")
        expect(contributing).to include("`evals/<skill>/`")
        expect(settings).to include("`evals/<skill>/<case-name>/`")
      end
    end

    it "reads one way to run them, bin/eval, also for a free check without a paid run" do
      aggregate_failures do
        [readme, contributing, settings].each do |text|
          expect(text).to include("bin/eval")
          expect(text).not_to include("claude plugin eval ./plugins")
        end
        expect(contributing).to include("--max-cost-usd 0")
        expect(settings).to include("--max-cost-usd 0")
      end
    end

    it "finds the old place named nowhere else" do
      names = Card250.tracked(".").keys.reject { |f| f.start_with?("spec/", Card250::OLD_EVALS) || Card250::MAY_NAME_IT.include?(f) }
      naming = names.select { |f| File.file?(File.join(ROOT, f)) && File.binread(File.join(ROOT, f)).include?(Card250::OLD_EVALS) }
      # The README may say where the reports of a run land.
      naming.delete("README.md") if Card250.text("README.md").scan(Card250::OLD_EVALS).size == Card250.text("README.md").scan("#{Card250::OLD_EVALS}/results/").size
      expect(naming).to eq([])
    end
  end
end
