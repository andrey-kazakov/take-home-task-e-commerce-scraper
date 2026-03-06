# E-Commerce Scraper

This is a test take-home task for Natter. It implements a simple web scraper as a CLI Ruby application. It scrapes e-commerce products listed on this target URL: https://webscraper.io/test-sites/e-commerce/static

Usage:
```
./web_scraper.rb
```

If it fails, try:
```
bundle exec ./web_scraper.rb
```

CLI options:

- `--help`: Print help
- `--debug`: Enable debug logging to STDERR
- `--timeout-sec N`: HTTP open/read timeout in seconds (default: 10)
- `--max-retries N`: Retry attempts for retriable errors (default: 4)
- `--request-delay-ms N`: Delay between request starts in ms (default: 250)
- `--max-backoff-sec N`: Maximum exponential backoff in seconds (default: 20)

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

It completes with exit code 0 if successfuly parsed all the products.

# Limitations

* It doesn't stream output JSON.
* It doesn't scrape concurrently.
* As there are time constraints, the app is mostly vibe-coded with critical manual fixes, but it corresponds to my personal standards of code quality: components are well-scoped and covered by tests.
* Retry/limit logic is implemented and covered by tests, but isn't tested "in the wild", as I didn't encounter any errors or rate-limiting from the target website during development.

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
