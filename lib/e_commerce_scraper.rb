# frozen_string_literal: true

require "bigdecimal"
require "json"
require "nokogiri"

require_relative "e_commerce_scraper/config"
require_relative "e_commerce_scraper/errors"
require_relative "e_commerce_scraper/url_tools"
require_relative "e_commerce_scraper/http_client"
require_relative "e_commerce_scraper/crawler"
require_relative "e_commerce_scraper/product_parser"
require_relative "e_commerce_scraper/scraper"
require_relative "e_commerce_scraper/cli"
