# E-Commerce Scraper

This is a test take-home task for Natter. It implements a simple web scraper as a CLI Ruby application. It scra pes e-commerce products listed on this target URL: https://webscraper.io/test-sites/e-commerce/static

Usage: ./web_scraper.rb
Debug usage (enables logging to STDERR): ./web_scraper.rb --debug

CLI options:

- `--timeout-sec N` (default `10`)
- `--max-retries N` (default `4`)
- `--request-delay-ms N` (default `250`)
- `--max-backoff-sec N` (default `20`)

The command writes a single JSON object to STDOUT:

```json
{
  "results": [
    {
      "name": "Dell Latitude 5580 128 GB",
      "description": "15.6\" FHD, Core i5-7300U, 16GB, 256GB SSD",
      "price": 1178.19
    },
    {
      "name": "Samsung Galaxy",
      "description": "5 mpx. Android 5.0",
      "price": 93.99,
      "colors": ["gold", "white", "black"]
    }
  ],
  "total": 1272.18
}
```

# Dependencies

The app requires Ruby to be installed. I've tested it on the latest Ruby 4.0.1.

Instructions on installing Ruby for your operating system can be found here: https://www.ruby-lang.org/en/documentation/installation/. You can also install Ruby using a version manager tool if you wish to, such as `rvm`, `rbenv` or `asdf`. I use `rbenv`.

Install dependencies:

```bash
bundle install
```

Run tests:

```bash
bundle exec rspec
```
