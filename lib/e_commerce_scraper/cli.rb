# frozen_string_literal: true

require "optparse"

module ECommerceScraper
  class CLI
    def self.start(argv = ARGV, stdout: $stdout, stderr: $stderr)
      new(argv, stdout: stdout, stderr: stderr).run
    end

    def initialize(argv, stdout:, stderr:)
      @argv = argv
      @stdout = stdout
      @stderr = stderr
    end

    def run
      config = parse_options(@argv)
      scraper = Scraper.new(config: config)
      result = scraper.scrape
      @stdout.puts(JSON.pretty_generate(result))
      0
    rescue OptionParser::ParseError => e
      @stderr.puts("Argument error: #{e.message}")
      2
    rescue Error => e
      @stderr.puts("Scrape failed: #{e.message}")
      1
    end

    private

    def parse_options(argv)
      config = Config.default

      parser = OptionParser.new do |opts|
        opts.banner = "Usage: ./web_scraper.rb [options]"

        opts.on("--debug", "Enable debug logging to STDERR") { config.debug = true }
        opts.on("--timeout-sec N", Integer, "HTTP open/read timeout in seconds (default: 10)") do |value|
          raise OptionParser::InvalidArgument, "timeout must be > 0" unless value.positive?

          config.timeout_sec = value
        end

        opts.on("--max-retries N", Integer, "Retry attempts for retriable errors (default: 4)") do |value|
          raise OptionParser::InvalidArgument, "max-retries must be >= 0" if value.negative?

          config.max_retries = value
        end

        opts.on("--request-delay-ms N", Integer, "Delay between request starts in ms (default: 250)") do |value|
          raise OptionParser::InvalidArgument, "request-delay-ms must be >= 0" if value.negative?

          config.request_delay_ms = value
        end

        opts.on("--max-backoff-sec N", Integer, "Maximum exponential backoff in seconds (default: 20)") do |value|
          raise OptionParser::InvalidArgument, "max-backoff-sec must be >= 0" if value.negative?

          config.max_backoff_sec = value
        end

        opts.on("-h", "--help", "Show help") do
          @stdout.puts(opts)
          exit(0)
        end
      end

      parser.parse!(argv)
      config
    end
  end
end
