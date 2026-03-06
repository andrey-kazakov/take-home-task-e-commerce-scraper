# frozen_string_literal: true

require "bundler/setup"
require "rspec"
require "webmock/rspec"

require_relative "../lib/e_commerce_scraper"

WebMock.disable_net_connect!(allow_localhost: true)

RSpec.configure do |config|
  config.disable_monkey_patching!
  config.order = :random
  Kernel.srand config.seed
end
