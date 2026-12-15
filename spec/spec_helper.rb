# Specs for the landing page (card 69). The page is static: Capybara reads
# site/ through Rack, the way GitHub Pages serves it, without a browser.
require "capybara/rspec"
require "rack"
require "yaml"

ROOT = File.expand_path("..", __dir__)
SITE = File.join(ROOT, "site")
REPO_URL = "https://github.com/5v3n/loop-and-ship" # card 137; was digital-product-factory

Capybara.app = Rack::Builder.new do
  use Rack::Static, urls: [""], root: SITE, index: "index.html"
  run ->(_env) { [404, { "content-type" => "text/plain" }, ["Not found"]] }
end
Capybara.default_driver = :rack_test

RSpec.configure do |config|
  config.include Capybara::DSL
  config.disable_monkey_patching!
  config.order = :defined
end
