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

  # Card 250: the cases live in evals/ at the top of the repository, outside the plugin
  # people install. The CLI takes them only from inside the plugin, so the runner puts
  # both together in the card's worktree. The messages are the CLI's own (2.1.357).
  context "when the cases live outside the plugin", story: "250" do
    let(:worktree) { File.join(@tmp, "shared", "worktrees", "7") }

    def case_file(path, text = "name: x\n", mode: 0o644)
      full = File.join(@checkout, path)
      FileUtils.mkdir_p(File.dirname(full))
      File.write(full, text)
      FileUtils.chmod(mode, full)
    end

    # Commits what the block changes to the card's branch and pushes it.
    def push_card
      git("checkout", "-q", "feature/7-card")
      yield
      git("add", "-A", "-f")
      git("commit", "-q", "-m", "cases")
      git("push", "-q", "origin", "feature/7-card")
      git("checkout", "-q", "main")
    end

    # A fake `claude` that lists the cases it finds inside the plugin, leaves a result
    # there as the real one does, and prints FAKE_SAYS.
    before do
      File.write(File.join(@bin, "claude"), <<~SH)
        #!/usr/bin/env bash
        cd plugins/loop-and-ship
        echo "$(find evals -type f -not -path 'evals/results/*' 2>/dev/null | LC_ALL=C sort | tr '\\n' ' ')| $*" >> "#{@log}"
        mkdir -p evals/results && touch "evals/results/run-$(ls evals/results | wc -l | tr -d ' ')"
        [ -z "$FAKE_SAYS" ] || echo "$FAKE_SAYS" >&2
        exit 0
      SH
      FileUtils.rm_rf(File.join(@tmp, "claude.log"))
      push_card do
        case_file(".gitignore", "plugins/loop-and-ship/evals/\n")
        case_file("evals/setup/one/case.yaml")
        case_file("evals/setup/one/place-files.sh", "#!/bin/sh\n", mode: 0o755)
      end
    end

    def seen = calls.map { |c| c.split("|").first.split }

    it "puts plugin and cases together in the worktree, for the free and for the paid run, and leaves the checkout alone" do
      out, status = run_eval("7", "feature/7-card", "--runs", "1")
      aggregate_failures do
        expect(status).to be_success, out
        expect(seen).to eq([%w[evals/setup/one/case.yaml evals/setup/one/place-files.sh]] * 2)
        expect(File).to be_executable(File.join(worktree, "plugins/loop-and-ship/evals/setup/one/place-files.sh"))
        expect(File).not_to exist(File.join(@checkout, "plugins/loop-and-ship/evals"))
      end
    end

    it "takes the cases of the newest push the next time, without the ones that are gone, and keeps the results of earlier runs" do
      run_eval("7", "feature/7-card")
      push_card do
        FileUtils.rm_rf(File.join(@checkout, "evals/setup/one"))
        case_file("evals/setup/two/case.yaml")
      end
      run_eval("7", "feature/7-card")
      aggregate_failures do
        expect(seen.last(2)).to eq([%w[evals/setup/two/case.yaml]] * 2)
        expect(Dir.children(File.join(worktree, "plugins/loop-and-ship/evals/results")).size).to eq(4)
      end
    end

    it "still runs a branch from before the move, which has its cases inside the plugin, and a new one after it" do
      run_eval("7", "feature/7-card")
      push_card do
        FileUtils.rm_rf(File.join(@checkout, "evals"))
        case_file("plugins/loop-and-ship/evals/setup/old/case.yaml")
      end
      run_eval("7", "feature/7-card")
      push_card do
        FileUtils.rm_rf(File.join(@checkout, "plugins/loop-and-ship/evals"))
        case_file("evals/setup/new/case.yaml")
      end
      out, status = run_eval("7", "feature/7-card")
      aggregate_failures do
        expect(status).to be_success, out
        expect(seen.each_slice(2).map(&:first)).to eq([%w[evals/setup/one/case.yaml evals/setup/one/place-files.sh],
                                                       %w[evals/setup/old/case.yaml], %w[evals/setup/new/case.yaml]])
      end
    end

    {
      "cannot be read as YAML" => "✗ /repo/evals/setup/one: YAML parse failed: SyntaxError: YAML Parse error: Multiline implicit key",
      "has a field of the wrong kind" => "✗ /repo/evals/setup/one/case.yaml: invalid case.yaml:   name: Expected string, received number",
      "fails in words the runner has never seen" => "✗ /repo/evals/setup/one: something new"
    }.each do |what, message|
      it "stops before the paid run when a case #{what}, and shows the message" do
        out, status = run_eval("7", "feature/7-card", env: { "FAKE_SAYS" => message })
        aggregate_failures do
          expect(status).not_to be_success
          expect(out.dup.force_encoding("UTF-8")).to include(message) # whatever locale the session has
          expect(calls.size).to eq(1)
        end
      end
    end

    it "stops before the paid run when no case is found at all" do
      out, status = run_eval("7", "feature/7-card", env: { "FAKE_SAYS" => 'No eval cases found matching --case "*" under /repo.' })
      aggregate_failures do
        expect(status).not_to be_success
        expect(out).to include("No eval cases found")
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
