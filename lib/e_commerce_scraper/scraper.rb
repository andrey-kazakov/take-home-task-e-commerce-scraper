# frozen_string_literal: true

module ECommerceScraper
  class Scraper
    def initialize(config:, http_client: nil, crawler: nil, parser: nil)
      @config = config
      @http_client = http_client || HttpClient.new(config: config)
      @crawler = crawler || Crawler.new(config: config, http_client: @http_client)
      @parser = parser || ProductParser.new
    end

    def scrape
      products = []

      @crawler.discover_product_urls.each do |product_url|
        html = @http_client.get(product_url)
        parsed = @parser.parse(html, url: product_url)
        products.concat(@parser.expand(parsed))
      rescue Error => e
        raise Error, "Failed to process #{product_url}: #{e.message}"
      end

      total = products.reduce(BigDecimal("0")) { |sum, product| sum + product.price }

      {
        "results" => products.map { |product| to_result_hash(product) },
        "total" => decimal_to_number(total)
      }
    end

    private

    def to_result_hash(product)
      result = {
        "name" => product.name,
        "description" => product.description,
        "price" => decimal_to_number(product.price)
      }

      result["colors"] = product.colors if product.colors && product.colors.size > 1
      result
    end

    def decimal_to_number(decimal)
      decimal.round(2).to_f
    end
  end
end
