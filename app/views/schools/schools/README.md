# Schools Views Structure

This directory contains the refactored partials for the schools index view, organized by functionality with a balanced approach between modularity and maintainability.

## Structure

```
schools/
├── _filter_form.html.haml            # Complete filter form with toggle (70+ lines)
├── _table_view.html.haml             # Desktop table view with details (80+ lines)
├── _mobile_view.html.haml            # Mobile card view with no results (15 lines)
└── README.md                         # This documentation
```

## Design Philosophy

**Balanced Modularity**: We've found the sweet spot between:
- **Too granular**: 4-line files like `_filter_actions.html.haml` (excessive)
- **Too monolithic**: 200+ line files (unmaintainable)
- **Just right**: 15-80 line files with clear, single responsibilities

## File Responsibilities

### `_filter_form.html.haml` (70+ lines)
- Complete filter sidebar with all filter sections
- Search, favorites, federal, school types, districts
- Filter actions (apply/clear buttons)
- Logical grouping of related functionality

### `_table_view.html.haml` (80+ lines)
- Desktop table view with expandable rows
- School details with size and demand information
- No results handling
- Complete table functionality in one place

### `_mobile_view.html.haml` (15 lines)
- Mobile card view container
- No results handling for mobile
- Simple, focused responsibility

## Usage

The main `index.html.haml` file now uses these consolidated partials:

```haml
= render 'schools/schools/filter_form'
= render 'schools/schools/table_view'
= render 'schools/schools/mobile_view'
```

## Benefits

- **✅ Balanced Size**: Files are 15-80 lines (sweet spot)
- **✅ Clear Responsibilities**: Each file has a single, clear purpose
- **✅ Maintainable**: Easy to find and modify specific functionality
- **✅ Readable**: Main index file is clean and shows page structure
- **✅ Not Over-Engineered**: Avoids excessive fragmentation

## Lessons Learned

- **Don't over-partialize**: 4-line files are excessive
- **Group related functionality**: Filter form contains all filter logic
- **Keep related code together**: Table view includes all table functionality
- **Balance is key**: Find the middle ground between monolithic and fragmented