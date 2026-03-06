# E-Commerce Scraper

This is a test take-home task for Natter. It implements a simple web scraper as a CLI Ruby application. It scrapes e-commerce products listed on this target URL: https://webscraper.io/test-sites/e-commerce/static

Usage: ./web_scraper.rb

Debug usage (enables logging to STDERR): ./web_scraper.rb --debug

It outputs scraped products to STDOUT when done. Example:
```
{
  "results": [
    {
      "name": "Dell Latitude 5580 128 GB",
      "description": "15.6\" FHD, Core 15-7300U, 16GB, 256GB SSD",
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

# Dependencies

The app requires Ruby to be installed. I've tested it on the latest Ruby 4.0.1.

Instructions on installing Ruby for your operating system can be found here: https://www.ruby-lang.org/en/documentation/installation/. You can also install Ruby using a version manager tool if you wish to, such as `rvm`, `rbenv` or `asdf`. I use `rbenv`.
