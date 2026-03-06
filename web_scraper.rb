#!/usr/bin/env ruby
# frozen_string_literal: true

$LOAD_PATH.unshift(File.expand_path("lib", __dir__))

require "e_commerce_scraper"

exit(ECommerceScraper::CLI.start(ARGV))
