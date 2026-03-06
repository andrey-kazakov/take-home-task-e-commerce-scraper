# frozen_string_literal: true

require "uri"

module ECommerceScraper
  module UrlTools
    PRODUCT_PATH_REGEX = %r{\A/test-sites/e-commerce/static/product/\d+\z}.freeze

    module_function

    def canonicalize(current_url, href)
      return nil if href.nil? || href.strip.empty?

      absolute_uri = URI.join(current_url, href.strip)
      return nil unless %w[http https].include?(absolute_uri.scheme)

      absolute_uri.fragment = nil
      absolute_uri.path = "/" if absolute_uri.path.nil? || absolute_uri.path.empty?
      absolute_uri.normalize.to_s
    rescue URI::InvalidURIError
      nil
    end

    def in_scope?(url, base_url)
      uri = URI(url)
      base_uri = URI(base_url)
      return false unless uri.scheme == base_uri.scheme && uri.host == base_uri.host

      uri.path.start_with?(base_uri.path)
    rescue URI::InvalidURIError
      false
    end

    def product_url?(url)
      uri = URI(url)
      PRODUCT_PATH_REGEX.match?(uri.path)
    rescue URI::InvalidURIError
      false
    end
  end
end
