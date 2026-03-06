# frozen_string_literal: true

module ECommerceScraper
  Config = Struct.new(
    :base_url,
    :timeout_sec,
    :max_retries,
    :request_delay_ms,
    :max_backoff_sec,
    :debug,
    :user_agent,
    keyword_init: true
  ) do
    def self.default
      new(
        base_url: "https://webscraper.io/test-sites/e-commerce/static",
        timeout_sec: 10,
        max_retries: 4,
        request_delay_ms: 250,
        max_backoff_sec: 20,
        debug: false,
        user_agent: "NatterECommerceScraper/1.0"
      )
    end
  end
end
