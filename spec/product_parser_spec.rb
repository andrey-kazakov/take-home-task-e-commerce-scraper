# frozen_string_literal: true

require "spec_helper"

RSpec.describe ECommerceScraper::ProductParser do
  let(:parser) { described_class.new }

  def fixture(name)
    File.read(File.expand_path("fixtures/#{name}", __dir__))
  end

  it "parses and expands HDD-only products" do
    parsed = parser.parse(fixture("product_hdd_only.html"), url: "https://example.test/product/100")

    expect(parsed.name).to eq("Dell Latitude 5480")
    expect(parsed.description).to eq('14" FHD, Core i5')
    expect(parsed.price).to eq(BigDecimal("1143.4"))
    expect(parsed.hdd_options).to eq(%w[128 256 512 1024])
    expect(parsed.colors).to eq([])

    expanded = parser.expand(parsed)
    expect(expanded.map(&:name)).to eq([
      "Dell Latitude 5480 128 GB",
      "Dell Latitude 5480 256 GB",
      "Dell Latitude 5480 512 GB",
      "Dell Latitude 5480 1024 GB"
    ])
    expect(expanded.map(&:colors).compact).to be_empty
  end

  it "parses and expands color-only products" do
    parsed = parser.parse(fixture("product_color_only.html"), url: "https://example.test/product/1")
    expanded = parser.expand(parsed)

    expect(parsed.hdd_options).to eq([])
    expect(parsed.colors).to eq(%w[gold white black])
    expect(expanded.length).to eq(1)
    expect(expanded.first.name).to eq("Sony Xperia")
    expect(expanded.first.colors).to eq(%w[gold white black])
  end

  it "keeps colors on all expanded rows when both variants are present" do
    parsed = parser.parse(fixture("product_both.html"), url: "https://example.test/product/11")
    expanded = parser.expand(parsed)

    expect(expanded.length).to eq(4)
    expect(expanded.map(&:colors).uniq).to eq([%w[gold white black]])
  end
end
