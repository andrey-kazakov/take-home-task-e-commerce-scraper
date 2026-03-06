# frozen_string_literal: true

require "net/http"
require "openssl"
require "set"
require "time"
require "uri"

module ECommerceScraper
  class HttpClient
    RETRIABLE_STATUSES = Set.new([408, 425, 429, 500, 502, 503, 504]).freeze
    RETRIABLE_ERRORS = [
      Timeout::Error,
      EOFError,
      Errno::ECONNRESET,
      Errno::ECONNREFUSED,
      Errno::EHOSTUNREACH,
      Net::ReadTimeout,
      Net::OpenTimeout,
      OpenSSL::SSL::SSLError,
      SocketError
    ].freeze

    def initialize(config:, logger: nil, random: Random.new)
      @config = config
      @logger = logger
      @random = random
      @last_request_started_at = nil
    end

    def get(url)
      attempt = 0

      begin
        attempt += 1
        throttle_requests
        log_debug("GET #{url} attempt=#{attempt}")

        response = perform_get(url)
        status = response.code.to_i
        return response.body if success_status?(status)

        raise_http_error(url, status, response)
      rescue NonRetriableHttpResponseError => e
        raise Error, "GET #{url} failed with non-retriable status #{e.status}"
      rescue *RETRIABLE_ERRORS, RetriableHttpResponseError => e
        if attempt <= @config.max_retries
          delay = retry_delay_seconds(e, attempt)
          log_debug("Retrying #{url} after #{format('%.3f', delay)}s due to #{error_label(e)}")
          sleep(delay) if delay.positive?
          retry
        end

        raise Error, "GET #{url} failed after #{attempt} attempts: #{error_label(e)}"
      end
    end

    private

    def perform_get(url)
      uri = URI(url)
      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = (uri.scheme == "https")
      http.open_timeout = @config.timeout_sec
      http.read_timeout = @config.timeout_sec

      request = Net::HTTP::Get.new(uri.request_uri)
      request["User-Agent"] = @config.user_agent
      request["Accept"] = "text/html,application/xhtml+xml"

      http.request(request)
    end

    def success_status?(status)
      status >= 200 && status < 300
    end

    def raise_http_error(url, status, response)
      if RETRIABLE_STATUSES.include?(status)
        raise RetriableHttpResponseError.new(
          "HTTP #{status}",
          url: url,
          status: status,
          response: response
        )
      end

      raise NonRetriableHttpResponseError.new(
        "HTTP #{status}",
        url: url,
        status: status,
        response: response
      )
    end

    def retry_delay_seconds(error, attempt)
      retry_after = retry_after_seconds(error)
      return retry_after + jitter_seconds if retry_after

      base_delay = 0.5 * (2**(attempt - 1))
      [base_delay, @config.max_backoff_sec].min + jitter_seconds
    end

    def retry_after_seconds(error)
      return nil unless error.is_a?(RetriableHttpResponseError)
      return nil unless error.status == 429

      value = error.response&.[]("Retry-After")
      return nil if value.nil? || value.strip.empty?

      parse_retry_after(value)
    end

    def parse_retry_after(value)
      stripped = value.strip
      return stripped.to_f if stripped.match?(/\A\d+(\.\d+)?\z/)

      retry_time = Time.httpdate(stripped)
      [retry_time - Time.now, 0].max
    rescue ArgumentError
      nil
    end

    def throttle_requests
      delay_seconds = @config.request_delay_ms.to_f / 1000.0
      return if delay_seconds <= 0

      now = monotonic_now
      if @last_request_started_at
        elapsed = now - @last_request_started_at
        sleep(delay_seconds - elapsed) if elapsed < delay_seconds
      end

      @last_request_started_at = monotonic_now
    end

    def jitter_seconds
      @random.rand * 0.25
    end

    def monotonic_now
      Process.clock_gettime(Process::CLOCK_MONOTONIC)
    end

    def log_debug(message)
      return unless @config.debug

      destination = @logger || $stderr
      destination.puts("[DEBUG] #{message}")
    end

    def error_label(error)
      if error.is_a?(HttpResponseError)
        "HTTP #{error.status}"
      else
        error.class.name
      end
    end
  end
end
