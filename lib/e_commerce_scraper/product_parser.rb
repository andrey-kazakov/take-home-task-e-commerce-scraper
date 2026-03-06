# frozen_string_literal: true

module ECommerceScraper
  class ProductParser
    ParsedProduct = Struct.new(
      :name,
      :description,
      :price,
      :hdd_options,
      :colors,
      keyword_init: true
    )

    ExpandedProduct = Struct.new(
      :name,
      :description,
      :price,
      :colors,
      keyword_init: true
    )

    def parse(html, url:)
      doc = Nokogiri::HTML(html)

      name = normalize_text(doc.at_css("h4[itemprop='name']")&.text)
      description = normalize_text(doc.at_css("[itemprop='description']")&.text)
      price = parse_price(doc.at_css("[itemprop='price']")&.text)

      raise ParseError, "Missing name on #{url}" if name.empty?
      raise ParseError, "Missing description on #{url}" if description.empty?
      raise ParseError, "Missing price on #{url}" if price.nil?

      ParsedProduct.new(
        name: name,
        description: description,
        price: price,
        hdd_options: extract_hdd_options(doc),
        colors: extract_colors(doc)
      )
    end

    def expand(parsed_product)
      names = expanded_names(parsed_product.name, parsed_product.hdd_options)

      names.map do |name|
        ExpandedProduct.new(
          name: name,
          description: parsed_product.description,
          price: parsed_product.price,
          colors: parsed_product.colors.size > 1 ? parsed_product.colors : nil
        )
      end
    end

    private

    def expanded_names(base_name, hdd_options)
      return [base_name] unless hdd_options.size > 1

      hdd_options.map do |option|
        normalized_option = option.gsub(/\s*gb\z/i, "").strip
        "#{base_name} #{normalized_option} GB"
      end
    end

    def extract_hdd_options(doc)
      labels = doc.css("label.memory").map { |label| normalize_text(label.text).downcase }
      return [] unless labels.any? { |text| text.include?("hdd") }

      values = []
      doc.css(".swatches .swatch[value]:not([disabled])").each do |node|
        value = normalize_text(node["value"])
        next if value.empty? || values.include?(value)

        values << value
      end
      values
    end

    def extract_colors(doc)
      values = []

      doc.css("select[aria-label='color'] option[value]").each do |option|
        value = normalize_text(option["value"]).downcase
        next if value.empty? || values.include?(value)

        values << value
      end

      values
    end

    def parse_price(text)
      normalized = normalize_text(text).delete("$")
      return nil if normalized.empty?

      BigDecimal(normalized)
    rescue ArgumentError
      nil
    end

    def normalize_text(text)
      text.to_s.gsub(/\s+/, " ").strip
    end
  end
end
