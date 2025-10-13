source "https://rubygems.org"

ruby "3.4.6"

# Bundle edge Rails instead: gem "rails", github: "rails/rails", branch: "main"
gem "rails", "~> 8.0.0"
# The original asset pipeline for Rails [https://github.com/rails/sprockets-rails]
gem "sprockets-rails"
# Use PostgreSQL as the database for Active Record
gem "pg", "~> 1.1"

# Security updates for vulnerable gems
gem "rack", ">= 3.2.3"
gem "uri", ">= 1.0.4"
# PostGIS support for spatial queries
gem "activerecord-postgis-adapter"
# Use the Puma web server [https://github.com/puma/puma]
gem "puma", ">= 5.0"
# Use JavaScript with ESM import maps [https://github.com/rails/importmap-rails]
gem "importmap-rails"
# Hotwire's SPA-like page accelerator [https://turbo.hotwired.dev]
gem "turbo-rails"
# Hotwire's modest JavaScript framework [https://stimulus.hotwired.dev]
gem "stimulus-rails"
# Build JSON APIs with ease [https://github.com/rails/jbuilder]
gem "jbuilder"

# Windows does not include zoneinfo files, so bundle the tzinfo-data gem
gem "tzinfo-data", platforms: %i[ windows jruby ]

# Reduces boot times through caching; required in config/boot.rb
gem "bootsnap", require: false

# Web scraping gems
gem "nokogiri"
gem "httparty"
gem "capybara"
gem "selenium-webdriver"

# User authentication (simplified without devise for now)
gem "bcrypt", "~> 3.1.7"

# HAML for cleaner templates
gem "haml-rails"

# Bootstrap 5 for styling
gem "bootstrap", "~> 5.3"
gem "dartsass-rails", "~> 0.5"
gem "sassc-rails", "~> 2.1"

# Font Awesome for icons
gem "font-awesome-sass", "~> 6.0"

# Web scraping and parsing (nokogiri already included above)

# AI integration for intelligent parsing
gem "openai", "~> 0.28"

# Environment variable management
gem "dotenv-rails"

group :development, :test do
  # Static analysis for security vulnerabilities [https://brakemanscanner.org/]
  gem "brakeman", require: false
  # Security audit for Ruby gems [https://github.com/rubysec/bundler-audit]
  gem "bundler-audit", require: false

  # Use pry for debugging instead of debug gem
  gem "pry-rails"

  # Testing framework
  gem "rspec-rails", "~> 6.0"
  gem "factory_bot_rails"
  gem "faker"
  gem "rails-controller-testing"
end

group :test do
  gem "shoulda-matchers", "~> 6.0"
  gem "webmock"
  gem "vcr"
  gem "i18n-tasks"
  gem "database_cleaner-active_record"
end

group :development do
  # Use console on exceptions pages [https://github.com/rails/web-console]
  gem "web-console"

  # Highlight the fine-grained location where an error occurred [https://github.com/ruby/error_highlight]
  gem "error_highlight", ">= 0.4.0", platforms: [ :ruby ]
end


gem "image_processing", "~> 1.14"
