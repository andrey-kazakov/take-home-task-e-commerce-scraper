# frozen_string_literal: true

require "spec_helper"

RSpec.describe ECommerceScraper::UrlTools do
  let(:base_url) { "https://webscraper.io/test-sites/e-commerce/static" }

  describe ".canonicalize" do
    it "resolves relative links and strips fragments" do
      current_url = "https://webscraper.io/test-sites/e-commerce/static/computers"
      href = "/test-sites/e-commerce/static/phones#top"

      result = described_class.canonicalize(current_url, href)

      expect(result).to eq("https://webscraper.io/test-sites/e-commerce/static/phones")
    end

    it "returns nil for invalid URLs" do
      result = described_class.canonicalize(base_url, "http://[invalid")
      expect(result).to be_nil
    end
  end

  describe ".in_scope?" do
    it "returns true only for links under the base path and host" do
      in_scope_url = "https://webscraper.io/test-sites/e-commerce/static/computers/laptops?page=2"
      out_of_scope_url = "https://webscraper.io/test-sites/e-commerce/ajax"

      expect(described_class.in_scope?(in_scope_url, base_url)).to be(true)
      expect(described_class.in_scope?(out_of_scope_url, base_url)).to be(false)
    end
  end

  describe ".product_url?" do
    it "detects product pages by path" do
      expect(described_class.product_url?("https://webscraper.io/test-sites/e-commerce/static/product/10")).to be(true)
      expect(described_class.product_url?("https://webscraper.io/test-sites/e-commerce/static/phones")).to be(false)
    end
  end
end
