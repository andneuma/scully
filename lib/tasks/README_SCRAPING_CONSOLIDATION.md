# Scraping Tasks Consolidation

## Overview

This document outlines the consolidation of scattered scraping tasks into a centralized CLI tool.

## Problem

Previously, scraping operations were scattered across multiple rake tasks:

- `lib/tasks/scrape_schools.rake` - 3 tasks for open house date scraping
- `lib/tasks/scraping.rake` - 2 tasks for general scraping
- `lib/tasks/scrape_demand_statistics.rake` - 2 tasks for demand statistics
- `lib/tasks/notifications.rake` - 2 tasks for notifications

## Solution

**New centralized tool: `bin/scrape_school_open_house_dates`**

This provides a single entry point for all scraping operations, similar to `bin/import_schools`.

## Usage

```bash
# Scrape open house dates (default: schools with no upcoming date)
bin/scrape_school_open_house_dates open_house

# Scrape all schools
bin/scrape_school_open_house_dates open_house --all

# Scrape only 5 schools
bin/scrape_school_open_house_dates open_house --count 5

# Test scraping for a specific school
bin/scrape_school_open_house_dates test --school-id 123

# Scrape demand statistics
bin/scrape_school_open_house_dates demand_stats

# Send notifications
bin/scrape_school_open_house_dates notifications
```

## Migration Plan

### Phase 1: Create centralized tool ✅
- [x] Create `bin/scrape_school_open_house_dates` CLI
- [x] Implement all scraping operations
- [x] Add comprehensive help and examples

### Phase 2: Deprecate old tasks
- [ ] Mark old rake tasks as deprecated
- [ ] Add deprecation warnings to old tasks
- [ ] Update documentation

### Phase 3: Remove old tasks (future)
- [ ] Remove deprecated rake tasks
- [ ] Clean up unused code

## Benefits

1. **Single entry point** - All scraping operations in one place
2. **Consistent interface** - Similar to `bin/import_schools`
3. **Better organization** - Clear separation of concerns
4. **Easier maintenance** - One place to update scraping logic
5. **Better help** - Comprehensive documentation and examples

## Old Task Mapping

| Old Task | New Command |
|----------|-------------|
| `rails schools:scrape_no_upcoming` | `bin/scrape_school_open_house_dates open_house` |
| `rails schools:scrape_all` | `bin/scrape_school_open_house_dates open_house --all` |
| `rails scraping:check_schools` | `bin/scrape_school_open_house_dates open_house --all` |
| `rails scraping:test_school[ID]` | `bin/scrape_school_open_house_dates test --school-id ID` |
| `rails import:demand_statistics:all` | `bin/scrape_school_open_house_dates demand_stats` |
| `rails notifications:send_new_matches` | `bin/scrape_school_open_house_dates notifications` |

## Environment Variables

- `SCRAPE_COUNT` - Number of schools to scrape (overrides --count)
- `SCRAPE_ALL` - Set to 'true' to scrape all schools
