# Schools DataTable + Map Shared Filtering System

## CRITICAL REQUIREMENT
DataTable and Leaflet map must show EXACTLY the same filtered schools. This requires a shared filtering system.

## 1. Update View Layout
**File**: `app/views/schools/index.html.haml`

Restructure layout for shared filtering:
- Change to Bootstrap grid: `col-md-3` (sidebar), `col-md-9` (table + map area)
- Create filter sidebar with:
  - Federal/Private status filter
  - School Type filter  
  - District filter
  - Clear Filters button
- Add map container div for future Leaflet integration
- Use `data-controller="schools-datatable"` on main container
- Add `data-action` for all filter inputs

## 2. Update Controller Endpoint
**File**: `app/controllers/schools_controller.rb`

Enhance JSON endpoint for shared filtering:
- Include all school data with coordinates for map
- Add filter options (districts, school_types)
- Structure: `{ schools: [...], filter_options: {...} }`
- Include latitude/longitude for each school for map markers

## 3. Create Shared Filtering System
**File**: `app/javascript/controllers/schools_datatable_controller.js`

**SHARED FILTERING ARCHITECTURE**:
- Store raw schools data in `this.allSchools`
- Store filtered data in `this.filteredSchools`
- Store filter state in `this.filterState`
- Create centralized `applyFilters()` method that:
  - Filters `this.allSchools` based on `this.filterState`
  - Updates `this.filteredSchools`
  - Updates DataTable with filtered data
  - Dispatches custom event for map: `this.dispatch('schoolsFiltered', { detail: { schools: this.filteredSchools } })`

**Filter Methods**:
- `filterByFederal(event)` - update federal filter state
- `filterBySchoolType(event)` - update school type filter state
- `filterByDistrict(event)` - update district filter state
- `applyFilters()` - apply all filters and update both table and map
- `clearFilters()` - reset all filters

**Data Flow**:
1. Load all schools data
2. User changes filter → update `this.filterState`
3. Call `this.applyFilters()`
4. Filter `this.allSchools` → `this.filteredSchools`
5. Update DataTable with `this.filteredSchools`
6. Dispatch event with `this.filteredSchools` for map

## 4. Add Filter Translations
**File**: `config/locales/de.yml` and `config/locales/en.yml`

Add comprehensive filter translations:
- `schools.filters.title` → "Filter" / "Filter"
- `schools.filters.clear` → "Filter zurücksetzen" / "Clear Filters"
- `schools.filters.federal` → "Trägerschaft" / "Ownership"
- `schools.filters.school_type` → "Schultyp" / "School Type"
- `schools.filters.district` → "Bezirk" / "District"
- `schools.filters.all` → "Alle" / "All"

## 5. Write Feature Specs
**File**: `spec/features/schools/schools_filtering_spec.rb`

Test shared filtering system:
- Filter sidebar exists with all controls
- Federal filter works and updates both table and map data
- School type filter works
- District filter works
- Multiple filters work together (AND logic)
- Clear filters resets everything
- Custom events are dispatched for map integration

## Implementation Notes

### Shared Data Architecture
```javascript
// Controller properties
this.allSchools = []           // Raw data from server
this.filteredSchools = []      // Filtered data for display
this.filterState = {           // Current filter values
  federal: '',
  schoolType: '',
  district: ''
}
```

### Filter Application
```javascript
applyFilters() {
  this.filteredSchools = this.allSchools.filter(school => {
    if (this.filterState.federal && school.federal_text !== this.filterState.federal) return false
    if (this.filterState.schoolType && !school.school_types.includes(this.filterState.schoolType)) return false
    if (this.filterState.district && school.district !== this.filterState.district) return false
    return true
  })
  
  // Update DataTable
  this.table.clear().rows.add(this.filteredSchools).draw()
  
  // Notify map
  this.dispatch('schoolsFiltered', { detail: { schools: this.filteredSchools } })
}
```

### Future Map Integration
- Map controller will listen for `schoolsFiltered` event
- Map will update markers based on `event.detail.schools`
- Both table and map always show identical data

### Column Indices (for reference)
- 0: name
- 1: district  
- 2: school_types
- 3: address
- 4: federal_text
