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

**Note:** School type mapping is now handled by the `SchoolType` model (`app/models/school_type.rb`) with the `SCHOOL_TYPE_MAPPING` constant and helper methods.

## Usage

### Command Line Interface

```bash
# Quick mode (fast HTTP, no stats)
bin/import_schools --quick --count 5

# Production mode (full Capybara with stats)
bin/import_schools --count 10
bin/import_schools --all

# Update stats for existing schools (requires Capybara)
bin/import_schools --update-stats --count 5
bin/import_schools --update-stats --all

# Environment variables for seeds
IMPORT_COUNT=10 rails db:seed
QUICK_MODE=true IMPORT_COUNT=5 rails db:seed
UPDATE_STATS=true IMPORT_COUNT=5 rails db:seed
```

### Rake Tasks

```bash
# Test mode (Heinrich-Hertz-Gymnasium only, HTTP mode)
rails import:berlin_schools_test

# All schools, HTTP mode (fast)
rails import:berlin_schools_all

# All schools, Capybara mode (browser automation)
rails import:berlin_schools_capybara

# Random schools with Capybara (default: 5 schools)
rails import:berlin_schools_random

# Random schools with Capybara (custom count)
# Note: In zsh, you need to escape brackets or quote the task name
rails import:berlin_schools_random\[10\]
rails "import:berlin_schools_random[25]"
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

# Random schools with Capybara
importer = Importers::BerlinSchools::Importer.new(
  use_capybara: true,
  random_mode: true,
  random_count: 15
)
importer.import

# Force re-import (overwrite existing schools) - skip_existing defaults to true
importer = Importers::BerlinSchools::Importer.new(
  use_capybara: false,
  skip_existing: false  # Set to false to update existing schools
)
importer.import
```

## Modes

### Quick Mode (--quick)
- **Fast** - Direct HTTP requests
- **Reliable** - Works for most school data
- **Limited** - Cannot access student/teacher statistics
- **No Stats** - Only basic school information

### Capybara Mode (Default)
- **Slower** - Real browser automation
- **Powerful** - Handles JavaScript and complex interactions
- **Complete** - Can access student statistics and other dynamic content
- **Full Stats** - Includes all statistics and demand data

### Random Mode
- **Testing** - Import a random subset of schools for testing
- **Variable size** - Specify how many schools to import (default: 5)
- **Capybara-enabled** - Uses browser automation for complete data
- **Preview first** - Shows selected schools before processing

### Update Stats Mode
- **Statistics Update** - Updates `students_count`, `students_stats_data`, `teachers_count`, `teachers_stats_data` for existing schools
- **Demand Data** - Also updates all demand statistics for existing schools
- **Selective Update** - Only updates stats, not basic school information
- **Existing Schools** - Processes existing schools instead of skipping them
- **Requires Capybara** - Cannot be used with `--quick` mode (needs browser automation for stats)

## Features

- ✅ **Modular design** - Easy to extend and maintain
- ✅ **Dual scraping modes** - HTTP for speed, Capybara for complexity
- ✅ **Clean interface** - Simple command line and environment variable options
- ✅ **Rate limiting** - Built-in delays to be respectful
- ✅ **Error handling** - Comprehensive error tracking
- ✅ **Progress tracking** - Real-time import progress
- ✅ **Test mode** - Import single schools for testing
- ✅ **Geocoding integration** - Automatic address geocoding
- ✅ **Rich text formatting** - Structured HTML output
- ✅ **School type mapping** - Centralized in SchoolType model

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
