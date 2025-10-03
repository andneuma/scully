# Berlin Schools Importer

A modular, organized importer for Berlin school data from the official berlin.de education portal.

## Structure

```
lib/importers/berlin_schools/
├── importer.rb           # Main orchestrator
├── fallback_scraper.rb   # HTTP-based scraper (fast)
├── capybara_scraper.rb   # Browser-based scraper (complex pages)
├── data_processor.rb     # Data parsing + School model creation
└── README.md            # This file
```

## Usage

### Rake Tasks

```bash
# Test mode (Heinrich-Hertz-Gymnasium only, HTTP mode)
rails import:berlin_schools_test

# All schools, HTTP mode (fast)
rails import:berlin_schools_all

# All schools, Capybara mode (browser automation)
rails import:berlin_schools_capybara
```

### Direct Usage

```ruby
# Test mode
importer = Importers::BerlinSchools::Importer.new(
  use_capybara: false,
  test_mode: true,
  test_school: 'Heinrich-Hertz-Gymnasium'
)
importer.import

# Full import with Capybara
importer = Importers::BerlinSchools::Importer.new(
  use_capybara: true,
  test_mode: false
)
importer.import
```

## Modes

### HTTP Mode (Default)
- **Fast** - Direct HTTP requests
- **Reliable** - Works for most school data
- **Limited** - Cannot handle complex ASP.NET postbacks

### Capybara Mode
- **Slower** - Real browser automation
- **Powerful** - Handles JavaScript and complex interactions
- **Complete** - Can access student statistics and other dynamic content

## Features

- ✅ **Modular design** - Easy to extend and maintain
- ✅ **Dual scraping modes** - HTTP for speed, Capybara for complexity
- ✅ **Rate limiting** - Built-in delays to be respectful
- ✅ **Error handling** - Comprehensive error tracking
- ✅ **Progress tracking** - Real-time import progress
- ✅ **Test mode** - Import single schools for testing
- ✅ **Geocoding integration** - Automatic address geocoding
- ✅ **Rich text formatting** - Structured HTML output

## Dependencies

- `nokogiri` - HTML parsing
- `httparty` - HTTP requests
- `capybara` - Browser automation (optional)
- `selenium-webdriver` - Browser driver (optional)

## CSV Format

Expected CSV format (`berlin_schools.csv`):
```csv
district;subdistrict;name_of_school;link
Friedrichshain-Kreuzberg;Friedrichshain;Heinrich-Hertz-Gymnasium;https://www.bildung.berlin.de/...
```
