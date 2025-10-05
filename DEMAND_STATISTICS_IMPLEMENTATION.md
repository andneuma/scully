# DemandStatistic Model Implementation

## Overview
Implemented a `DemandStatistic` model to track school demand data (Nachfrage) - the ratio of first-choice applications to available spots per school year.

## Implementation Summary

### Database Schema
```ruby
create_table :demand_statistics do |t|
  t.references :school, null: false, foreign_key: true
  t.string :school_year, null: false  # Format: "YYYY/YY" (e.g., "2025/26")
  t.integer :available_spots          # Plätze (nullable)
  t.integer :first_choices            # Erstwünsche (nullable)
  t.date :data_updated_at            # When data was last scraped

  t.timestamps
end

add_index :demand_statistics, [:school_id, :school_year], unique: true
```

### Model Features

**Validations:**
- `school_id`: required
- `school_year`: required, format `YYYY/YY`
- `available_spots`: integer >= 0, nullable
- `first_choices`: integer >= 0, nullable
- Unique constraint: one record per school per year

**Methods:**
- `#demand_ratio` - Calculates percentage (first_choices / available_spots * 100), rounded
- `#oversubscribed?` - Returns true if demand_ratio > 100
- `.current_school_year` - Returns current school year string (considers Aug as start)

**Scopes:**
- `.for_year(year)` - Filter by specific school year
- `.recent` - Returns statistics for current school year
- `.oversubscribed` - Returns only oversubscribed schools

### School Model Integration

Added to `School` model:
```ruby
has_many :demand_statistics, dependent: :destroy

def current_demand
  demand_statistics.recent.first
end

def has_demand_data?
  demand_statistics.exists?
end
```

### Test Coverage
✅ **41 comprehensive tests** covering:
- Associations and validations
- School year format validation
- Numeric validations (spots, choices)
- Uniqueness constraints
- Demand ratio calculations
- Edge cases (nil values, zero division)
- Scopes and class methods
- Time-based logic (school year calculation)
- School integration

## Usage Examples

### Creating Demand Statistics
```ruby
# Create from scraper
DemandStatistic.create!(
  school: school,
  school_year: "2025/26",
  available_spots: 130,
  first_choices: 449,
  data_updated_at: Date.today
)

# Update existing
stat = DemandStatistic.find_or_initialize_by(
  school: school,
  school_year: "2025/26"
)
stat.update!(
  available_spots: 130,
  first_choices: 449,
  data_updated_at: Date.today
)
```

### Querying
```ruby
# Get current demand for a school
school.current_demand
# => #<DemandStatistic school_year: "2025/26", demand_ratio: 345%>

# Find oversubscribed schools
DemandStatistic.recent.oversubscribed
# => [#<DemandStatistic...>, ...]

# Get demand for specific year
school.demand_statistics.for_year("2024/25")
```

### Display Logic
```ruby
if school.has_demand_data?
  demand = school.current_demand
  ratio = demand.demand_ratio
  
  badge_class = case ratio
  when 0..100 then 'success'
  when 101..150 then 'warning'
  else 'danger'
  end
  
  # Display: <span class="badge bg-success">345%</span>
end
```

## Future Enhancements

### Planned Features
1. **Historical Data via Internet Archive**
   - Scrape past years' data from Wayback Machine
   - Build time-series visualizations
   - Track demand trends over time

2. **Scraper Implementation**
   - Parse `/nachfrage` page from sekundarschulen-berlin.de
   - Extract table data (school name, spots, first choices)
   - Match schools by name
   - Update/create DemandStatistic records

3. **UI Integration**
   - Add demand ratio column to school index table
   - Color-coded badges (green/yellow/red)
   - Filter by oversubscribed schools
   - Show historical trends on school show page

4. **Analytics**
   - Most/least demanded schools
   - District-level demand analysis
   - School type demand patterns
   - Year-over-year changes

## Data Source
Primary source: https://www.sekundarschulen-berlin.de/nachfrage

**Data Format:**
```html
<table>
  <tr>
    <td>Friedensburg-Schule<br>Charlottenburg</td>
    <td>130</td>  <!-- available_spots -->
    <td>449</td>  <!-- first_choices -->
    <td>345</td>  <!-- demand_ratio % -->
  </tr>
</table>
```

**Note:** Not all school types have demand data (e.g., Grundschulen, OSZ typically don't).

## Testing
Run tests:
```bash
bundle exec rspec spec/models/demand_statistic_spec.rb
bundle exec rspec spec/models/school_spec.rb:28
```

All 179 model specs passing ✅

## Files Created/Modified

**New Files:**
- `app/models/demand_statistic.rb`
- `db/migrate/20251005154318_create_demand_statistics.rb`
- `spec/models/demand_statistic_spec.rb`
- `spec/factories/demand_statistics.rb`

**Modified Files:**
- `app/models/school.rb` (added association and helper methods)
- `spec/models/school_spec.rb` (added integration tests)

---

**Implementation Date:** October 5, 2025  
**TDD Approach:** ✅ Tests written first, then implementation (Red-Green-Refactor)  
**Test Coverage:** 41 specs, 100% passing
