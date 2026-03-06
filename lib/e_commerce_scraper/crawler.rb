# frozen_string_literal: true

require "set"

module ECommerceScraper
  class Crawler
    def initialize(config:, http_client:, logger: nil)
      @config = config
      @http_client = http_client
      @logger = logger
    end

    def discover_product_urls
      queue = [@config.base_url]
      visited_listing_pages = Set.new
      product_urls = Set.new

      until queue.empty?
        listing_url = queue.shift
        next if visited_listing_pages.include?(listing_url)

        visited_listing_pages << listing_url
        log_debug("Crawling listing page #{listing_url}")

        html = @http_client.get(listing_url)
        links = extract_links(html, listing_url)

        links.each do |link|
          next unless UrlTools.in_scope?(link, @config.base_url)

          if UrlTools.product_url?(link)
            product_urls << link
          elsif !visited_listing_pages.include?(link)
            queue << link
          end
        end
      end

      product_urls.to_a.sort
    end

    private

    def extract_links(html, page_url)
      doc = Nokogiri::HTML(html)
      links = []

      doc.css("a[href]").each do |anchor|
        href = anchor["href"]
        canonical_url = UrlTools.canonicalize(page_url, href)
        links << canonical_url if canonical_url
      end

      links.uniq
    end

    def log_debug(message)
      return unless @config.debug

      destination = @logger || $stderr
      destination.puts("[DEBUG] #{message}")
    end
  end
end
