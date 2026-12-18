# Specs for the landing page (card 69). The page is static: Capybara reads
# site/ through Rack, the way GitHub Pages serves it, without a browser.
require "capybara/rspec"
require "rack"
require "yaml"

ROOT = File.expand_path("..", __dir__)
SITE = File.join(ROOT, "site")
REPO_URL = "https://github.com/5v3n/loop-and-ship" # card 137

# GitHub Pages serves a page under its name without ".html" (/styleguide gives
# styleguide.html); the specs visit pages the way visitors type them (card 150).
class PagesWithoutExtension
  def initialize(app) = @app = app

  def call(env)
    path = env["PATH_INFO"]
    if File.extname(path).empty? && !path.end_with?("/") && File.file?(File.join(SITE, "#{path}.html"))
      env = env.merge("PATH_INFO" => "#{path}.html")
    end
    @app.call(env)
  end
end

Capybara.app = Rack::Builder.new do
  use PagesWithoutExtension
  use Rack::Static, urls: [""], root: SITE, index: "index.html"
  run ->(_env) { [404, { "content-type" => "text/plain" }, ["Not found"]] }
end
Capybara.default_driver = :rack_test

# posthog-js counts nothing from a browser that calls itself HeadlessChrome, so the
# browser specs present an ordinary Chrome (card 89). Every request to PostHog is
# blocked, so no spec ever counts in the real project.
BROWSER_USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36"
POSTHOG_HOSTS = /posthog\.com/

# Layout only a browser shows (card 166): examples tagged `browser: true` open the
# page in headless Chrome, straight from site/ as a file (the page loads everything
# by relative paths), at the window size the example sets.
require "capybara/cuprite"
Capybara.register_driver(:cuprite) do |app|
  Capybara::Cuprite::Driver.new(app, window_size: [1280, 900], headless: true, process_timeout: 30,
                                     browser_options: { "no-sandbox" => nil, "user-agent" => BROWSER_USER_AGENT })
end

# A session of its own, without Capybara.app, so Capybara starts no server for it;
# one Chrome for all browser examples.
module BrowserPage
  def self.session
    @session ||= Capybara::Session.new(:cuprite).tap { |s| s.driver.browser.network.blocklist = [POSTHOG_HOSTS] }
  end

  def browser = BrowserPage.session

  def open_page_at(width, height)
    browser.current_window.resize_to(width, height)
    browser.driver.visit("file://#{File.join(SITE, "index.html")}")
    browser.driver.evaluate_async_script("document.fonts.ready.then(() => arguments[0](true))")
  end
end

RSpec.configure do |config|
  config.include Capybara::DSL
  config.include BrowserPage, browser: true
  config.disable_monkey_patching!
  config.order = :defined
end
