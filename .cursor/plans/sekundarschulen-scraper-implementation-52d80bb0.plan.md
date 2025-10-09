<!-- 52d80bb0-a4ba-40a9-8ed8-1c6c0f57c7fa f1975cf3-f668-4645-9c78-436bca0d2464 -->
# Open House Date Scraper Implementation

## Overview

Implement a two-phase approach to populate open house dates: (1) Scrape structured data from district pages, (2) Use AI extraction for remaining schools via existing fetch_open_house_date method.

## Implementation Steps

### 1. Create District Open House Scraper Service

**File**: `lib/importers/berlin_schools_low_effort/scrapers/open_house_scraper.rb`

Create a new scraper in the scrapers directory that:

- Fetches the main open house page (e.g., `https://www.gymnasium-berlin.net/tag-der-offenen-tuer`)
- Extracts district links from the first table (12 districts)
- For each district page:
  - Scrapes the table with class `views-table cols-0`
  - Extracts school name and date from each row
  - Parses German date format: "Samstag, 11. Oktober 2025 - 9:00 bis 13:00"
  - Converts to YYYY-MM-DD format for database storage

**Key parsing logic**:

```ruby
# Extract from: <span class="date-display-single">Samstag, 11. Oktober 2025 - ...</span>
# Parse German month names: Januar, Februar, März, April, Mai, Juni, Juli, August, September, Oktober, November, Dezember
# Convert to: "2025-10-11"
```

### 2. Add Date Parsing Utility

**File**: `lib/importers/berlin_schools_low_effort/scrapers/open_house_scraper.rb`

Create helper methods:

- `parse_german_date(date_string)` - Converts German date to YYYY-MM-DD
- `match_school_by_name(school_name, school_type)` - Finds school in database by name and type
- `extract_district_links(doc)` - Gets all 12 district URLs from main page
- `scrape_district_page(district_url)` - Extracts school/date pairs from district table

### 3. Create Runner Task (Similar to Demand Stats)

**File**: `lib/tasks/open_house_dates.rake`

Create a rake task that follows the two-phase approach:

```ruby
namespace :open_house do
  desc "Import open house dates - Phase 1: Structured data, Phase 2: AI extraction"
  task import: :environment do
    # Phase 1: Scrape structured data from district pages
    puts "PHASE 1: Scraping structured data from district pages"
    
    # Import Gymnasium dates
    gym_scraper = Importers::BerlinSchoolsLowEffort::Scrapers::OpenHouseScraper.new(
      base_url: 'https://www.gymnasium-berlin.net',
      school_type: 'Gymnasium'
    )
    gym_count = gym_scraper.scrape_and_update
    
    # Import Sekundarschulen dates
    sek_scraper = Importers::BerlinSchoolsLowEffort::Scrapers::OpenHouseScraper.new(
      base_url: 'https://www.sekundarschulen-berlin.de',
      school_type: ['Integrierte Sekundarschule (ISS)', 'Gemeinschaftsschule']
    )
    sek_count = sek_scraper.scrape_and_update
    
    puts "Phase 1 complete: #{gym_count + sek_count} schools updated"
    
    # Phase 2: AI extraction for remaining schools using existing method
    puts "PHASE 2: AI extraction for schools without dates"
    
    schools_without_dates = School.where(open_school_date: nil)
                                  .where.not(school_website: nil)
    
    puts "Found #{schools_without_dates.count} schools without open house dates"
    
    ai_success_count = 0
    schools_without_dates.each_with_index do |school, index|
      puts "[#{index + 1}/#{schools_without_dates.count}] Processing: #{school.name}..."
      
      # Use existing fetch_open_house_date method (lines 241-274 in school.rb)
      result = school.fetch_open_house_date
      
      if result.present?
        ai_success_count += 1
        puts "  ✓ Successfully extracted date: #{school.open_school_date}"
      else
        puts "  ⚠ No date found"
      end
    end
    
    puts "Phase 2 complete: #{ai_success_count} schools updated via AI"
    puts "Total schools with open house dates: #{School.where.not(open_school_date: nil).count}"
  end
end
```

### 4. Integration with Existing Importers

**File**: `lib/importers/berlin_schools_low_effort/importer.rb`

Add optional method to run open house import:

```ruby
def import_open_house_dates
  puts "📅 Importing Open House Dates (Structured Data Only)..."
  
  # Scrape Gymnasium dates
  gym_scraper = Scrapers::OpenHouseScraper.new(
    base_url: 'https://www.gymnasium-berlin.net',
    school_type: 'Gymnasium'
  )
  gym_scraper.scrape_and_update
  
  # Scrape Sekundarschulen dates  
  sek_scraper = Scrapers::OpenHouseScraper.new(
    base_url: 'https://www.sekundarschulen-berlin.de',
    school_type: ['Integrierte Sekundarschule (ISS)', 'Gemeinschaftsschule']
  )
  sek_scraper.scrape_and_update
end
```

### 5. Update School Records

**Logic**: In the scraper, after extracting dates:

```ruby
school = School.find_by(name: school_name, school_type: school_type)
if school
  school.update(open_school_date: parsed_date)
  puts "  ✓ Updated #{school.name}: #{parsed_date}"
else
  puts "  ⚠ School not found: #{school_name}"
end
```

### 6. Handle Edge Cases

- School name variations (e.g., "Immanuel-Kant-Gymnasium" vs "Immanuel-Kant-Schule")
- Multiple school types (Sekundarschulen can be ISS or Gemeinschaftsschule)
- Missing dates (some schools may not have open house dates listed)
- Invalid date formats
- AI extraction fallback for schools not in district pages

## File Structure

```
lib/
├── importers/berlin_schools_low_effort/
│   ├── scrapers/
│   │   ├── open_house_scraper.rb          # New: Open house date scraper
│   │   ├── federal_gymnasium_scraper.rb   # Existing
│   │   ├── federal_sekundarschulen_scraper.rb  # Existing
│   │   └── contact_data_scraper.rb        # Existing
│   └── importer.rb                         # Modified: Add open house import step
└── tasks/
    └── open_house_dates.rake               # New: Runner task for two-phase import

app/models/
└── school.rb                               # Already has fetch_open_house_date (lines 241-274)
```

## Testing

After implementation, test with:

```ruby
# Test Phase 1: Structured scraping
rails open_house:import

# Or test individually
scraper = Importers::BerlinSchoolsLowEffort::Scrapers::OpenHouseScraper.new(
  base_url: 'https://www.gymnasium-berlin.net',
  school_type: 'Gymnasium'
)
scraper.scrape_and_update

# Test Phase 2: AI extraction for one school (uses existing method)
school = School.where(open_school_date: nil).first
school.fetch_open_house_date

# Verify updates
School.where.not(open_school_date: nil).count
```

## Notes

- The `open_school_date` field already exists in the schema as a string
- Date format in DB: YYYY-MM-DD (e.g., "2025-10-11")
- German date format from website: "Samstag, 11. Oktober 2025 - 9:00 bis 13:00"
- Validation already exists in School model for YYYY-MM-DD format
- Phase 1 (structured scraping) is fast and reliable
- Phase 2 (AI extraction) uses existing `fetch_open_house_date` method (lines 241-274 in school.rb)
- Open house scraper is placed in scrapers/ directory alongside other scrapers for consistency
- The existing `fetch_open_house_date` method already handles AI extraction via OpenHouseDateExtractor

### To-dos

- [ ] Create federal_sekundarschulen_scraper.rb with school link extraction and detail page scraping
- [ ] Add Sekundarschulen import section to importer.rb
- [ ] Delete temporary sekundarschulen_berlin directory
- [ ] Test the scraper with a few schools to verify functionality