# Card 24: every GitHub release carries Loop and Ship as .zip files, built by a
# GitHub Action from the tagged commit, for people who cannot use the marketplace,
# plugin settings or npx. bin/build-zips <ref> <out-dir> builds them from the
# commit <ref> names (git, not the working copy), so the zips never drift from the
# release; the workflow runs it when a release is published and attaches the zips.
require "fileutils"
require "json"
require "open3"
require "tmpdir"
require "yaml"

module Card24
  PLUGIN = "loop-and-ship"
  RELEASES = "#{REPO_URL}/releases/latest".freeze
  TAG = "${{ github.event.release.tag_name }}"

  module_function

  def sh(*cmd, chdir:)
    out, status = Open3.capture2e(*cmd, chdir: chdir)
    raise "#{cmd.join(' ')} failed: #{out}" unless status.success?

    out
  end

  # Runs bin/build-zips in the repo at `repo`, the way the workflow runs it.
  # Returns the output and whether it succeeded.
  def build_zips(repo, ref, out)
    script = File.join(repo, "bin", "build-zips")
    return ["#{script} is missing", false] unless File.exist?(script)

    output, status = Open3.capture2e(script, ref, out, chdir: repo)
    [output, status.success?]
  end

  # The files in a zip, without directory entries.
  def files_in(zip) = !File.exist?(zip) ? [] : sh("zipinfo", "-1", zip, chdir: File.dirname(zip)).lines(chomp: true).reject { |e| e.end_with?("/") }.sort

  # A file's text from a zip; empty when the zip or the file is missing.
  def file_from(zip, entry)
    return "" unless File.exist?(zip)

    out, status = Open3.capture2e("unzip", "-p", zip, entry, chdir: File.dirname(zip))
    status.success? ? out : ""
  end

  def zips_in(dir) = !Dir.exist?(dir) ? [] : Dir.children(dir).select { |f| f.end_with?(".zip") }.sort

  # The "## Install" section of the README.
  def install_section
    File.read(File.join(ROOT, "README.md"), encoding: "UTF-8")[/^## Install\b.*?(?=^## )/m].to_s
  end
end

RSpec.describe "24 - Download as .zip", story: "24" do
  around do |example|
    Dir.mktmpdir do |tmp|
      @tmp = tmp
      example.run
    end
  end

  def git(*args) = Card24.sh("git", "-c", "user.name=t", "-c", "user.email=t@t", *args, chdir: @repo)

  def write(path, text)
    full = File.join(@repo, path)
    FileUtils.mkdir_p(File.dirname(full))
    File.write(full, text)
  end

  # A small product repo shaped like this one: a marketplace, the plugin with two
  # skills (one in commands/, one in practices/ with a references folder) and its
  # evals, tagged v1.0.0. After the tag: one more commit and two files never committed.
  before do
    @repo = File.join(@tmp, "repo")
    FileUtils.mkdir_p(File.join(@repo, "bin"))
    script = File.join(ROOT, "bin", "build-zips")
    FileUtils.cp(script, File.join(@repo, "bin", "build-zips")) if File.exist?(script)
    git("init", "-q", "-b", "main")
    write("LICENSE", "MIT License\n")
    write("README.md", "# Repo\n")
    write(".claude-plugin/marketplace.json", %({ "name": "loop-and-ship", "plugins": [{ "name": "loop-and-ship", "source": "./plugins/loop-and-ship" }] }\n))
    write("plugins/loop-and-ship/.claude-plugin/plugin.json",
          %({ "name": "loop-and-ship", "version": "1.0.0", "skills": ["./skills/commands/alpha", "./skills/practices/beta"] }\n))
    write("plugins/loop-and-ship/skills/commands/alpha/SKILL.md", "---\nname: alpha\n---\nAlpha as released.\n")
    write("plugins/loop-and-ship/skills/practices/beta/SKILL.md", "---\nname: beta\n---\nBeta.\n")
    write("plugins/loop-and-ship/skills/practices/beta/references/table.md", "A table.\n")
    write("plugins/loop-and-ship/evals/alpha/some-case/case.yaml", "name: some-case\n")
    git("add", ".")
    git("commit", "-q", "-m", "release 1.0.0")
    git("tag", "v1.0.0")
    write("plugins/loop-and-ship/skills/commands/alpha/SKILL.md", "---\nname: alpha\n---\nAlpha after the release.\n")
    git("commit", "-q", "-am", "after the release")
    write("plugins/loop-and-ship/skills/practices/beta/scratch.md", "never committed\n")
    write("plugins/loop-and-ship/evals/results/run.json", "{}\n")
    @out = File.join(@tmp, "zips")
  end

  context "when the release v1.0.0 is published and its zips are built" do
    before do
      @output, @status = Card24.build_zips(@repo, "v1.0.0", @out)
    end

    it "builds loop-and-ship.zip and one <skill>.zip per skill, and nothing else" do
      expect(@status).to be(true), @output
      expect(Card24.zips_in(@out)).to eq(%w[alpha.zip beta.zip loop-and-ship.zip])
    end

    # Changed in the acceptance (2026-12-18): claude.ai takes a plugin zip only with
    # .claude-plugin/plugin.json at its root or inside a single top-level folder, so the
    # plugin sits at the top of loop-and-ship/, and the marketplace next to it lists that
    # same folder ("source": "./") for Claude Code.
    it "puts the plugin in loop-and-ship.zip with plugin.json in its top folder, as claude.ai takes it for an upload, with its license and without evals" do
      expect(Card24.files_in(File.join(@out, "loop-and-ship.zip"))).to eq(%w[
        loop-and-ship/.claude-plugin/marketplace.json
        loop-and-ship/.claude-plugin/plugin.json
        loop-and-ship/LICENSE
        loop-and-ship/skills/commands/alpha/SKILL.md
        loop-and-ship/skills/practices/beta/SKILL.md
        loop-and-ship/skills/practices/beta/references/table.md
      ])
    end

    it "lets Claude Code add the same folder as a marketplace whose one plugin is the folder itself" do
      marketplace = Card24.file_from(File.join(@out, "loop-and-ship.zip"), "loop-and-ship/.claude-plugin/marketplace.json")
      plugins = marketplace.empty? ? [] : JSON.parse(marketplace).fetch("plugins")
      expect(plugins.map { |p| p.slice("name", "source") }).to eq([{ "name" => "loop-and-ship", "source" => "./" }])
    end

    it "puts each skill's folder with SKILL.md on top and the license in its <skill>.zip, the layout claude.ai takes for an upload" do
      aggregate_failures do
        expect(Card24.files_in(File.join(@out, "alpha.zip"))).to eq(%w[alpha/LICENSE alpha/SKILL.md])
        expect(Card24.files_in(File.join(@out, "beta.zip"))).to eq(%w[beta/LICENSE beta/SKILL.md beta/references/table.md])
      end
    end

    it "builds from the tagged commit: a later commit and uncommitted files stay out" do
      aggregate_failures do
        expect(Card24.file_from(File.join(@out, "alpha.zip"), "alpha/SKILL.md")).to include("Alpha as released.")
        expect(Card24.file_from(File.join(@out, "loop-and-ship.zip"),
                                "loop-and-ship/skills/commands/alpha/SKILL.md")).to include("Alpha as released.")
        expect(Card24.files_in(File.join(@out, "beta.zip"))).not_to include(a_string_ending_with("scratch.md"))
      end
    end
  end

  context "when the zips of this repo are built" do
    it "builds one zip per skill the plugin lists, named after the skill" do
      skills = JSON.parse(File.read(File.join(ROOT, "plugins", Card24::PLUGIN, ".claude-plugin/plugin.json")))["skills"]
      output, status = Card24.build_zips(ROOT, "HEAD", @out)
      aggregate_failures do
        expect(status).to be(true), output
        expect(Card24.zips_in(@out)).to eq((skills.map { |s| "#{File.basename(s)}.zip" } + ["loop-and-ship.zip"]).sort)
      end
    end
  end

  context "when Sven publishes a GitHub release" do
    let(:flow) do
      flows = Dir[File.join(ROOT, ".github/workflows/*.yml")].map { |f| YAML.load_file(f) }
      flows.find { |f| (f["on"] || f[true]).is_a?(Hash) && (f["on"] || f[true]).key?("release") }
    end
    let(:runs) { flow.fetch("jobs").values.flat_map { |job| job.fetch("steps", []) }.map { |s| s["run"].to_s } }

    it "a workflow starts by itself, with no one running anything" do
      expect(flow).not_to be_nil, "no workflow in .github/workflows starts on a release"
      expect((flow["on"] || flow[true]).dig("release", "types")).to eq(["published"])
    end

    it "builds the zips from the release's tag and attaches them to that release" do
      expect(flow).not_to be_nil, "no workflow in .github/workflows starts on a release"
      aggregate_failures do
        expect(runs).to include(a_string_including("bin/build-zips #{Card24::TAG}"))
        expect(runs).to include(a_string_including("gh release upload #{Card24::TAG}"))
        expect(flow.dig("permissions", "contents")).to eq("write")
      end
    end
  end

  context "when someone who cannot use the marketplace reads the README's install section" do
    let(:install) { Card24.install_section }

    # The part of the README after its first mention of claude.ai in the zip way.
    let(:on_claude_ai) do
      zip_way = install.lines.find { |line| line.include?(Card24::RELEASES) }.to_s
      zip_way[/claude\.ai.*/m].to_s
    end

    it "finds where to download the zips, how to add the plugin in Claude Code and how to upload it on claude.ai, the whole plugin first" do
      aggregate_failures do
        expect(install).to include(Card24::RELEASES)
        expect(install).to include("loop-and-ship.zip")
        expect(install).to include("/plugin marketplace add ./loop-and-ship")
        expect(on_claude_ai).to match(/upload/i)
        expect(on_claude_ai[/`[a-z<>-]+\.zip`/]).to eq("`loop-and-ship.zip`")
        expect(on_claude_ai).to match(/`(<skill>|(?!loop-and-ship)[a-z-]+)\.zip`/)
      end
    end
  end
end
