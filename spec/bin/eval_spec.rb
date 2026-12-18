# bin/eval (from 52, Kaizen): evals run in a worktree per card, never in the
# checkout someone works in, and a free validation run comes before any paid run.
require "fileutils"
require "open3"
require "tmpdir"

RSpec.describe "bin/eval runs evals in a worktree per card", story: "52" do
  around do |example|
    Dir.mktmpdir do |tmp|
      @tmp = tmp
      example.run
    end
  end

  def sh(*cmd, chdir:)
    out, status = Open3.capture2e(*cmd, chdir: chdir)
    raise "#{cmd.join(' ')} failed: #{out}" unless status.success?

    out.strip
  end

  def git(*args, chdir: @checkout) = sh("git", "-c", "user.name=t", "-c", "user.email=t@t", *args, chdir: chdir)

  # A bare origin, a checkout on main (the shared working copy) and a pushed
  # card branch whose plugin.json says 9.9.9.
  before do
    origin = File.join(@tmp, "origin.git")
    sh("git", "init", "-q", "--bare", "-b", "main", origin, chdir: @tmp)
    @checkout = File.join(@tmp, "shared", "repo")
    FileUtils.mkdir_p(File.dirname(@checkout))
    sh("git", "clone", "-q", origin, @checkout, chdir: @tmp)
    FileUtils.mkdir_p(File.join(@checkout, "bin"))
    FileUtils.cp(File.join(ROOT, "bin", "eval"), File.join(@checkout, "bin", "eval"))
    plugin = File.join(@checkout, "plugins/loop-and-ship/.claude-plugin") # card 138: the plugin's new name
    FileUtils.mkdir_p(plugin)
    File.write(File.join(plugin, "plugin.json"), %({ "version": "1.0.0" }\n))
    git("add", ".")
    git("commit", "-q", "-m", "main")
    git("push", "-q", "origin", "HEAD:main")
    git("checkout", "-q", "-b", "feature/7-card")
    File.write(File.join(plugin, "plugin.json"), %({ "version": "9.9.9" }\n))
    git("commit", "-q", "-am", "card 7")
    @card_sha = git("rev-parse", "HEAD")
    git("push", "-q", "origin", "feature/7-card")
    git("checkout", "-q", "main")

    # A fake `claude` that logs where and how it ran, and reports an invalid
    # case when FAKE_INVALID is set.
    @bin = File.join(@tmp, "fakebin")
    FileUtils.mkdir_p(@bin)
    @log = File.join(@tmp, "claude.log")
    File.write(File.join(@bin, "claude"), <<~SH)
      #!/usr/bin/env bash
      echo "$(pwd -P) | $(git rev-parse HEAD) | $*" >> "#{@log}"
      if [ -n "$FAKE_INVALID" ]; then echo "✗ invalid case.yaml: to-card/broken"; fi
      exit 0
    SH
    FileUtils.chmod(0o755, File.join(@bin, "claude"))
  end

  def run_eval(*args, env: {})
    Open3.capture2e({ "PATH" => "#{@bin}:#{ENV.fetch('PATH')}" }.merge(env),
                    File.join(@checkout, "bin", "eval"), *args, chdir: @checkout)
  end

  def calls = File.exist?(@log) ? File.readlines(@log, chomp: true) : []

  context "when Sven asks for the evals of card 7" do
    it "runs them at the pushed commit in worktrees/7 next to the repo, and leaves the checkout alone" do
      out, status = run_eval("7", "feature/7-card", "--runs", "1")
      worktree = File.realpath(File.join(@tmp, "shared", "worktrees", "7"))
      aggregate_failures do
        expect(status).to be_success, out
        expect(out).to include(@card_sha[0, 7]).and include("9.9.9")
        expect(calls.size).to eq(2)
        expect(calls).to all(start_with("#{worktree} | #{@card_sha} | "))
        expect(git("branch", "--show-current")).to eq("main")
      end
    end

    it "validates every case for free first, then makes the paid run with the flags given" do
      run_eval("7", "feature/7-card", "--runs", "1")
      aggregate_failures do
        expect(calls.first).to include("--max-cost-usd 0").and include("--case *")
        expect(calls.last).to include("--scaffold --allow-tools Write --runs 1")
      end
    end

    it "moves an existing worktree to the newest push" do
      run_eval("7", "feature/7-card")
      git("checkout", "-q", "feature/7-card")
      git("commit", "-q", "--allow-empty", "-m", "fix")
      newer = git("rev-parse", "HEAD")
      git("push", "-q", "origin", "feature/7-card")
      git("checkout", "-q", "main")
      File.delete(@log)
      out, status = run_eval("7", "feature/7-card")
      expect(status).to be_success, out
      expect(calls).to all(include("| #{newer} |"))
    end
  end

  context "when a case is invalid" do
    it "stops before the paid run and says which case" do
      out, status = run_eval("7", "feature/7-card", env: { "FAKE_INVALID" => "1" })
      aggregate_failures do
        expect(status).not_to be_success
        expect(out).to include("to-card/broken")
        expect(calls.size).to eq(1)
      end
    end
  end

  context "when someone keeps worktrees elsewhere" do
    it "uses LOOP_AND_SHIP_WORKTREES", story: "161" do
      elsewhere = File.join(@tmp, "elsewhere")
      _, status = run_eval("7", "feature/7-card", env: { "LOOP_AND_SHIP_WORKTREES" => elsewhere })
      expect(status).to be_success
      expect(calls.first).to start_with(File.realpath(File.join(elsewhere, "7")))
    end

    it "still reads the old DPF_WORKTREES, with a note to rename it", story: "161" do
      elsewhere = File.join(@tmp, "elsewhere")
      out, status = run_eval("7", "feature/7-card", env: { "DPF_WORKTREES" => elsewhere })
      aggregate_failures do
        expect(status).to be_success
        expect(calls.first).to start_with(File.realpath(File.join(elsewhere, "7")))
        expect(out).to include("DPF_WORKTREES").and include("LOOP_AND_SHIP_WORKTREES")
      end
    end
  end

  context "without a card and a branch" do
    it "explains how to call it and runs nothing" do
      out, status = run_eval
      expect(status).not_to be_success
      expect(out).to include("bin/eval <card> <branch>")
      expect(calls).to be_empty
    end
  end
end
