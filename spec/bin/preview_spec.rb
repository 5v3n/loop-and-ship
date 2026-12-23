# Card 274: one command shows the site of any branch at http://localhost:3000, and the
# checkout someone works in stays as it is.
#
# What it does not check: the page in a phone on the same network.
require "fileutils"
require "net/http"
require "open3"
require "socket"
require "timeout"
require "tmpdir"

RSpec.describe "bin/preview shows the site of a branch at localhost:3000", story: "274" do
  around do |example|
    Dir.mktmpdir do |tmp|
      @tmp = tmp
      example.run
    end
  end

  def git(*args)
    out, status = Open3.capture2e("git", "-c", "user.name=t", "-c", "user.email=t@t", *args, chdir: @checkout)
    raise "git #{args.join(' ')} failed: #{out}" unless status.success?

    out.strip
  end

  def write_page(text) = File.write(File.join(@checkout, "site", "index.html"), text)

  # A checkout on main with a pushed card branch whose page says something else.
  before do
    origin = File.join(@tmp, "origin.git")
    @checkout = File.join(@tmp, "repo")
    system("git", "init", "-q", "--bare", "-b", "main", origin, exception: true)
    system("git", "clone", "-q", origin, @checkout, exception: true, err: File::NULL)
    FileUtils.mkdir_p([File.join(@checkout, "bin"), File.join(@checkout, "site")])
    FileUtils.cp(File.join(ROOT, "bin", "preview"), File.join(@checkout, "bin", "preview"))
    write_page("page on main")
    git("add", ".")
    git("commit", "-q", "-m", "main")
    git("push", "-q", "origin", "HEAD:main")
    git("checkout", "-q", "-b", "feature/7-card")
    write_page("page of card 7")
    git("commit", "-q", "-am", "card 7")
    @card_sha = git("rev-parse", "--short=7", "HEAD")
    git("push", "-q", "origin", "feature/7-card")
    git("checkout", "-q", "main")
    git("branch", "-q", "-D", "feature/7-card")
  end

  def free_port = TCPServer.open("127.0.0.1", 0) { |server| server.addr[1] }

  # Starts the preview, yields what it says and the page's answer, and ends it as Ctrl-C does.
  def preview(*args)
    port = free_port
    env = { "PREVIEW_PORT" => port.to_s, "TMPDIR" => FileUtils.mkdir_p(File.join(@tmp, "copies")).first }
    Open3.popen2e(env, File.join(@checkout, "bin", "preview"), *args, chdir: @tmp) do |_in, out, process|
      said = +""
      Timeout.timeout(15) { said << (out.gets || raise("ended early: #{said}")) until said.include?("http://localhost:#{port}") }
      yield said, Net::HTTP.get_response(URI("http://localhost:#{port}/"))
    ensure
      Process.kill("INT", process.pid) if process.alive?
      process.value
    end
  end

  context "when Sven looks at a pushed branch" do
    it "shows that branch's page and leaves the checkout on its branch, with its changes" do
      write_page("half a sentence")
      preview("feature/7-card") do |said, page|
        aggregate_failures do
          expect(page.body).to eq("page of card 7")
          expect(said).to include("feature/7-card").and include(@card_sha)
          expect(git("branch", "--show-current")).to eq("main")
          expect(File.read(File.join(@checkout, "site", "index.html"))).to eq("half a sentence")
        end
      end
      expect(Dir.children(File.join(@tmp, "copies"))).to eq([]), "the copy of the branch is left behind"
    end

    it "tells the browser to keep nothing, so the next branch never shows the old page" do
      preview("feature/7-card") { |_said, page| expect(page["Cache-Control"]).to eq("no-store") }
    end
  end

  context "when Sven names no branch" do
    it "shows the checkout as it is, with changes not yet committed" do
      write_page("half a sentence")
      preview { |_said, page| expect(page.body).to eq("half a sentence") }
    end
  end

  context "when it can not start" do
    # What it says and how it ended. A preview that starts after all is ended, so the example fails and does not wait.
    def refused(*args, env: {})
      Open3.popen2e(env, File.join(@checkout, "bin", "preview"), *args, chdir: @checkout) do |_in, out, process|
        Process.kill("KILL", process.pid) unless process.join(15)
        [out.read, process.value]
      end
    end

    # Without PREVIEW_PORT it is 3000; where a preview already runs there, that one occupies it.
    it "says in one sentence that something else uses port 3000" do
      other = begin
        TCPServer.new("127.0.0.1", 3000)
      rescue Errno::EADDRINUSE
        nil
      end
      out, status = refused
      aggregate_failures do
        expect(status).not_to be_success
        expect(out.lines.size).to eq(1), out
        expect(out).to include("port 3000")
      end
    ensure
      other&.close
    end

    it "says in one sentence that the branch does not exist" do
      out, status = refused("feature/8-typo", env: { "PREVIEW_PORT" => free_port.to_s })
      aggregate_failures do
        expect(status).not_to be_success
        expect(out.lines.size).to eq(1), out
        expect(out).to include("feature/8-typo")
      end
    end
  end

  it "is the preview command the settings name" do
    expect(File.read(File.join(ROOT, "docs", "loop-and-ship.md"), encoding: "UTF-8")).to match(/^\| Preview \| .*`bin\/preview <branch>`.*http:\/\/localhost:3000/)
  end
end
