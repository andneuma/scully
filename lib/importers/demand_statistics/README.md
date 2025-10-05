# Demand Statistics Importer

## Overview
The `Importers::DemandStatistics::Scraper` service imports demand statistics (Nachfrage) from school listing websites. It extracts data about:
- **Available spots** (Plätze) - number of seats available
- **First choices** (Erstwünsche) - number of first-choice applications
- **School year** - which academic year the data applies to

## Usage

### Import all configured sources
```bash
rails import:demand_statistics:all
# or use aliases
rails scrape:demand_statistics
rails scrape_demand
```

### Import a specific source
```bash
rails import:demand_statistics:source["Sekundarschulen Berlin"]
```

### Programmatic usage
```ruby
scraper = Importers::DemandStatistics::Scraper.new
stats = scraper.scrape_all

# Access statistics
puts "Matched: #{stats[:schools_matched]}"
puts "Not found: #{stats[:schools_not_found]}"
puts "Created: #{stats[:records_created]}"
puts "Updated: #{stats[:records_updated]}"
```

## Configuration

Sources are configured in `SOURCES` constant:

```ruby
SOURCES = [
  {
    name: 'Sekundarschulen Berlin',
    url: 'https://www.sekundarschulen-berlin.de/nachfrage',
    view_header_selector: '.view-header p',
    view_content_selector: '.view-content table tbody tr',
    school_name_selector: 'td.views-field-title a',
    available_spots_selector: 'td.views-field-field-pl-tze2025',
    first_choices_selector: 'td.views-field-field-erstw-nsche2025'
  },
  {
    name: 'Gymnasium Berlin',
    url: 'https://www.gymnasium-berlin.net/nachfrage',
    view_header_selector: '.view-header p',
    view_content_selector: '.view-content table tbody tr',
    school_name_selector: 'td.views-field-title a',
    available_spots_selector: 'td.views-field-field-pl-tze2025',
    first_choices_selector: 'td.views-field-field-erstw-nsche2025'
  }
]
```

**Current Sources:**
- **Sekundarschulen Berlin** (~140 schools) - Integrated secondary schools
- **Gymnasium Berlin** (~90 schools) - Gymnasiums

### Adding a new source

To add another source (e.g., Grundschulen Berlin):

```ruby
{
  name: 'Grundschulen Berlin',
  url: 'https://www.grundschulen-berlin.de/nachfrage',
  view_header_selector: '.view-header p',
  view_content_selector: '.view-content table tbody tr',
  school_name_selector: 'td.views-field-title a',
  available_spots_selector: 'td.views-field-field-pl-tze2025',
  first_choices_selector: 'td.views-field-field-erstw-nsche2025'
}
```

## School Name Matching

The scraper uses a fuzzy matching algorithm to find schools:

1. **Exact match** - tries exact name match (case-insensitive)
2. **Normalized match** - removes common suffixes (Oberschule, Gemeinschaftsschule, etc.)
3. **Partial match** - uses SQL LIKE for partial matches

### Handling unmatched schools

If schools aren't found, check:
- School name in database vs. scraped name
- Common name variations (e.g., "ISS Mahlsdorf" vs. "Integrierte Sekundarschule Mahlsdorf")
- Missing schools in database

You can add name aliases or improve the `normalize_school_name` method.

## Data Flow

```
1. Fetch HTML from source URL
2. Extract school year from header
3. Parse table rows
4. For each row:
   - Extract school name, spots, choices
   - Find matching school in database
   - Create/update DemandStatistic record
5. Print summary statistics
```

## Output Example

```
📊 Scraping: Sekundarschulen Berlin
URL: https://www.sekundarschulen-berlin.de/nachfrage
------------------------------------------------------------
School year: 2025/26
Found 127 schools in table
  [1] ✓ Created: Friedensburg-Schule (130 spots, 449 choices)
  [2] ↻ Updated: Clay-Schule (208 spots, 441 choices)
  [3] ⚠️  School not found: Max-Beckmann-Schule
  ...

============================================================
📈 SCRAPING SUMMARY
============================================================
Total schools processed: 127
Schools matched: 120
  - New records created: 85
  - Existing records updated: 35
Schools not found: 7
Errors: 0
```

## Error Handling

The scraper handles:
- Network errors (timeout, connection refused)
- Missing HTML elements
- Invalid data formats
- Database save errors

Errors are collected in `@errors` array and printed in summary.

## Future Enhancements

### Historical Data via Internet Archive
```ruby
# Scrape past years from Wayback Machine
years = ['2024/25', '2023/24', '2022/23']
years.each do |year|
  wayback_url = "https://web.archive.org/web/#{year}/..."
  scraper.scrape_source(wayback_url, year)
end
```

### Scheduled Updates
```ruby
# config/schedule.rb (using whenever gem)
every 1.month do
  rake "scrape:demand_statistics"
end
```

### Notifications
```ruby
# Send email if demand ratio exceeds threshold
if demand_stat.demand_ratio > 300
  NotificationService.notify_high_demand(school, demand_stat)
end
```

## Testing

Test the scraper without hitting live URLs:

```ruby
# spec/services/demand_statistics_scraper_spec.rb
RSpec.describe DemandStatisticsScraper do
  let(:mock_html) { File.read('spec/fixtures/nachfrage.html') }
  
  before do
    allow(URI).to receive(:open).and_return(StringIO.new(mock_html))
  end
  
  it 'extracts school year' do
    scraper = DemandStatisticsScraper.new
    # ... test logic
  end
end
```

## Dependencies

- `nokogiri` - HTML parsing
- `open-uri` - HTTP requests (consider switching to `httparty` for better control)

## Related Files

- `app/models/demand_statistic.rb` - Model
- `lib/tasks/scrape_demand_statistics.rake` - Rake tasks
- `spec/models/demand_statistic_spec.rb` - Model specs
