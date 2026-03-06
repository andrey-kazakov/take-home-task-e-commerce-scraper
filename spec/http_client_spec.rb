# frozen_string_literal: true

require "spec_helper"

RSpec.describe ECommerceScraper::HttpClient do
  def build_config(**overrides)
    config = ECommerceScraper::Config.default
    overrides.each { |key, value| config.public_send("#{key}=", value) }
    config
  end

  let(:url) { "https://example.test/resource" }

  it "retries on timeout and succeeds" do
    stub_request(:get, url).to_timeout.then.to_return(status: 200, body: "ok")

    client = described_class.new(config: build_config(request_delay_ms: 0, max_backoff_sec: 0))
    allow(client).to receive(:sleep)

    expect(client.get(url)).to eq("ok")
    expect(a_request(:get, url)).to have_been_made.times(2)
  end

  it "retries on 503 and succeeds" do
    stub_request(:get, url).to_return(status: 503, body: "busy").then.to_return(status: 200, body: "ok")

    client = described_class.new(config: build_config(request_delay_ms: 0, max_backoff_sec: 0))
    allow(client).to receive(:sleep)

    expect(client.get(url)).to eq("ok")
    expect(a_request(:get, url)).to have_been_made.times(2)
  end

  it "honors Retry-After for 429 responses" do
    stub_request(:get, url)
      .to_return(status: 429, headers: { "Retry-After" => "1" }, body: "rate limited")
      .then.to_return(status: 200, body: "ok")

    client = described_class.new(config: build_config(request_delay_ms: 0, max_backoff_sec: 0))
    expect(client).to receive(:sleep).with(a_value >= 1.0).at_least(:once)

    expect(client.get(url)).to eq("ok")
    expect(a_request(:get, url)).to have_been_made.times(2)
  end

  it "fails immediately on non-retriable statuses" do
    stub_request(:get, url).to_return(status: 404, body: "missing")

    client = described_class.new(config: build_config(request_delay_ms: 0, max_backoff_sec: 0))

    expect { client.get(url) }.to raise_error(ECommerceScraper::Error, /non-retriable status 404/)
    expect(a_request(:get, url)).to have_been_made.once
  end
end
