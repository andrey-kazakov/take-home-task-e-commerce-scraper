# frozen_string_literal: true

require "spec_helper"

RSpec.describe ECommerceScraper::Scraper do
  def build_config(base_url)
    config = ECommerceScraper::Config.default
    config.base_url = base_url
    config.request_delay_ms = 0
    config.max_backoff_sec = 0
    config
  end

  def product_page(name:, description:, price:, hdds: [], colors: [])
    hdd_markup = if hdds.empty?
                   ""
                 else
                   [
                     '<label class="memory">HDD:</label>',
                     '<div class="swatches">',
                     hdds.map { |value| "<button class=\"btn swatch\" value=\"#{value}\">#{value}</button>" }.join,
                     "</div>"
                   ].join
                 end

    color_markup = if colors.empty?
                     ""
                   else
                     [
                       '<select aria-label="color">',
                       '<option value="">Select color</option>',
                       colors.map { |value| "<option value=\"#{value}\">#{value}</option>" }.join,
                       "</select>"
                     ].join
                   end

    <<~HTML
      <html>
        <body>
          <h4 class="title card-title" itemprop="name">#{name}</h4>
          <p class="description card-text" itemprop="description">#{description}</p>
          <span itemprop="price">$#{price}</span>
          #{hdd_markup}
          #{color_markup}
        </body>
      </html>
    HTML
  end

  it "crawls listing pages, deduplicates product links, expands variants, and aggregates totals" do
    base = "https://example.test/test-sites/e-commerce/static"

    stub_request(:get, base).to_return(
      status: 200,
      body: <<~HTML
        <a href="/test-sites/e-commerce/static/computers">Computers</a>
        <a href="/test-sites/e-commerce/static/phones">Phones</a>
        <a href="/test-sites/e-commerce/static/product/1">Featured phone</a>
      HTML
    )

    stub_request(:get, "#{base}/computers").to_return(
      status: 200,
      body: <<~HTML
        <a href="/test-sites/e-commerce/static/computers/laptops?page=1">Laptops</a>
        <a href="/test-sites/e-commerce/static/product/10">Laptop A</a>
      HTML
    )

    stub_request(:get, "#{base}/computers/laptops?page=1").to_return(
      status: 200,
      body: <<~HTML
        <a href="/test-sites/e-commerce/static/product/10">Laptop A duplicate</a>
        <a href="/test-sites/e-commerce/static/product/11">Laptop B</a>
      HTML
    )

    stub_request(:get, "#{base}/phones").to_return(
      status: 200,
      body: <<~HTML
        <a href="/test-sites/e-commerce/static/product/1">Phone duplicate</a>
        <a href="/test-sites/e-commerce/static/product/12">Phone + storage</a>
      HTML
    )

    stub_request(:get, "#{base}/product/1").to_return(
      status: 200,
      body: product_page(
        name: "Phone One",
        description: "Color only",
        price: "100.00",
        colors: %w[Gold White Black]
      )
    )

    stub_request(:get, "#{base}/product/10").to_return(
      status: 200,
      body: product_page(
        name: "Laptop A",
        description: "HDD only",
        price: "10.00",
        hdds: %w[128 256 512 1024]
      )
    )

    stub_request(:get, "#{base}/product/11").to_return(
      status: 200,
      body: product_page(
        name: "Laptop B",
        description: "HDD and colors",
        price: "20.00",
        hdds: %w[128 256 512 1024],
        colors: %w[Gold White Black]
      )
    )

    stub_request(:get, "#{base}/product/12").to_return(
      status: 200,
      body: product_page(
        name: "Phone Two",
        description: "HDD only",
        price: "1.50",
        hdds: %w[128 256 512 1024]
      )
    )

    scraper = described_class.new(config: build_config(base))
    output = scraper.scrape

    expect(output.fetch("results").size).to eq(13)
    expect(output.fetch("total")).to eq(226.0)

    first_result = output.fetch("results").first
    expect(first_result).to include(
      "name" => "Phone One",
      "description" => "Color only",
      "price" => 100.0,
      "colors" => %w[gold white black]
    )

    names = output.fetch("results").map { |row| row.fetch("name") }
    expect(names).to include("Laptop B 1024 GB")

    expect(a_request(:get, "#{base}/product/10")).to have_been_made.once
    expect(a_request(:get, "#{base}/product/1")).to have_been_made.once
  end
end
