require "net/http"
require "shellwords"
require "socket"
require "tmpdir"

# Card 297: whoever accepts a change copies the preview commands from the card's
# thread. They have to work on every computer, in everybody's clone.
#
# What Claude writes into the thread with these skills is in the eval case
# github-pages-hosting/ready-for-review-carries-preview-commands.
module Card297
  HOSTING = "plugins/loop-and-ship/skills/practices/github-pages-hosting/SKILL.md"
  IMPLEMENT = "plugins/loop-and-ship/skills/commands/implement/SKILL.md"
  SETTINGS = "docs/loop-and-ship.md"

  module_function

  def file(name) = File.read(File.join(ROOT, name), encoding: "UTF-8")
  def commands = file(HOSTING).scan(/^```\w*\n(.*?)^```/m).flatten.find { |block| block.include?("git switch") }.lines(chomp: true)
  def serve = commands.find { |line| line.include?("<site folder>") }
  def preview_in_implement = file(IMPLEMENT).lines.find { |line| line.include?("No staging and no preview link") }
  def preview_in_settings = file(SETTINGS).lines.find { |line| line.start_with?("| Preview |") }

  def free_port = TCPServer.open("127.0.0.1", 0) { |server| server.addr[1] }

  # Runs the skill's serve command as written, only on a free port, and returns the
  # page it serves, or what the command said when it stopped.
  def page_served_from(folder)
    port = free_port
    log = File.join(folder, "..", "serve.log")
    command = serve.sub("<site folder>", folder.shellescape).sub("3000", port.to_s)
    pid = Process.spawn(command, out: log, err: log, pgroup: true)
    100.times do
      return Net::HTTP.get(URI("http://127.0.0.1:#{port}/")).strip
    rescue SystemCallError
      return File.read(log) if Process.wait(pid, Process::WNOHANG).tap { |ended| pid = nil if ended }
      sleep 0.1
    end
    "no answer after 10 seconds"
  ensure
    if pid
      Process.kill("TERM", -pid)
      Process.wait(pid)
    end
  end
end

RSpec.describe "297 - Preview commands work on every computer", story: "297" do
  context "when a person copies the commands from the hosting skill" do
    it "serves the page of the site's folder" do
      Dir.mktmpdir do |dir|
        site = File.join(dir, "site")
        Dir.mkdir(site)
        File.write(File.join(site, "index.html"), "the page")
        expect(Card297.page_served_from(site)).to eq("the page")
      end
    end

    it "needs no Ruby" do
      expect(Card297.file(Card297::HOSTING).lines.grep(/httpd|webrick/i)).to be_empty
    end
  end

  context "when the reply goes into the card's thread, where everybody has a clone of their own" do
    it "starts in the reader's clone, not in a folder on one person's computer" do
      aggregate_failures do
        expect(Card297.commands.grep(/^cd /)).to be_empty
        expect(Card297.file(Card297::HOSTING)).to include("in your clone of the repository")
      end
    end

    it "says the same in implement and in this repository's own settings" do
      aggregate_failures do
        expect(Card297.preview_in_implement).to include("in your clone of the repository")
        expect(Card297.preview_in_settings).to include("in your clone of the repository")
      end
    end
  end
end
