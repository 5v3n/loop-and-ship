# Specs for the landing page (card 69). The page is static: Capybara reads
# site/ through Rack, the way GitHub Pages serves it, without a browser.
require "capybara/rspec"
require "rack"
require "yaml"

ROOT = File.expand_path("..", __dir__)
SITE = File.join(ROOT, "site")
REPO_URL = "https://github.com/5v3n/loop-and-ship" # card 137; was digital-product-factory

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

RSpec.configure do |config|
  config.include Capybara::DSL
  config.disable_monkey_patching!
  config.order = :defined
end
