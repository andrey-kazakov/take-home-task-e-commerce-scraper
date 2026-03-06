# frozen_string_literal: true

module ECommerceScraper
  class Error < StandardError; end

  class HttpResponseError < Error
    attr_reader :url, :status, :response

    def initialize(message, url:, status:, response: nil)
      super(message)
      @url = url
      @status = status
      @response = response
    end
  end

  class RetriableHttpResponseError < HttpResponseError; end

  class NonRetriableHttpResponseError < HttpResponseError; end

  class ParseError < Error; end
end
