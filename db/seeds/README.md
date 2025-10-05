# Seeds Documentation

## Overview

This directory contains seed data for the School Tracker application. Seeds are used to populate the database with canonical reference data that should exist before importing schools.

## Running Seeds

```bash
# Run all seeds
rails db:seed

# Run specific seed file
rails runner "load 'db/seeds/school_types.rb'; create_school_types"
```

## Seed Files

### `school_types.rb`

Creates the consolidated school types based on the Berlin school system. These are the canonical types that the importer will map scraped data to.

**12 School Types:**

#### General Education Schools (6)
- **Grundschule** - Primary school (grades 1-6)
- **Gymnasium** - Academic secondary school → Abitur (12 years)
- **Integrierte Sekundarschule (ISS)** - Integrated secondary school → Abitur (13 years)
- **Gemeinschaftsschule** - Community school → Abitur (13 years)
- **Förderschule** - Special needs school (consolidated from 3 types)
- **Freie Waldorfschule** - Waldorf school

#### Vocational Schools (6)
- **Berufliches Gymnasium** - Vocational upper secondary → Abitur
- **Berufsoberschule** - Vocational upper secondary (for those with completed training)
- **Fachoberschule** - Technical upper secondary → Fachhochschulreife
- **Berufsschule** - Vocational school (dual education)
- **Berufsfachschule** - Full-time vocational school
- **Fachschule** - Advanced vocational school

### School Type Mapping

The importer uses `lib/importers/berlin_schools/school_type_mapper.rb` to map scraped school types to these consolidated types:

**Consolidations:**
- `Gymnasien` → `Gymnasium`
- `Integrierte Sekundarschule` → `Integrierte Sekundarschule (ISS)`
- `Förderschwerp. -Lernen`, `Förderschwerp. - Geistige Entwicklung`, `Förderschwerp. - Übrige` → `Förderschule`
- `Berufsschule mit sonderpäd. Aufgaben` → `Berufsschule`
- `Wirtschafts- u. Verwaltungsschule` → `Berufsfachschule`

**Excluded Types** (not imported):
- Kosmetikschule
- Sonstige Ergänzungsschule
- Schulpraktisches Seminar
- Zweiter Bildungsweg
- Heilpraktikerschule
- Künstlerische Schule
- Ausländische Schule
- Sprachenschule

### `degrees.rb` (Planned - Not Yet Implemented)

Will create degrees/qualifications (Abschlüsse) and map them to school types.

**Planned Degrees:**
- **Abitur** - Allgemeine Hochschulreife (university entrance)
- **MSA** - Mittlerer Schulabschluss (intermediate certificate)
- **EBBR** - Erweiterte Berufsbildungsreife (extended vocational readiness)
- **BBR** - Berufsbildungsreife (vocational readiness)
- **BOA** - Berufsorientierender Abschluss (career-orienting certificate)
- **Fachhochschulreife** - University of applied sciences entrance

**Next Steps:**
1. Create `Degree` model
2. Create `SchoolTypeDegree` join table (many-to-many)
3. Uncomment and run `degrees.rb` seed
4. Add degree filtering to schools index

## Other Seed Files

### `users.rb`
Creates test users for development.

### `schools.rb`
Creates sample schools for development (optional).

### `school_tags.rb`
Creates tags for categorizing schools.

### `comments.rb`
Creates sample comments for development.

### `matches.rb`
Creates sample matches for development.

## Import Workflow

1. **First**: Run `rails db:seed` to create school types
2. **Then**: Run the Berlin schools importer to populate schools
   ```bash
   rails runner "importer = Importers::BerlinSchools::Importer.new(use_capybara: false); importer.import"
   ```

The importer will automatically map scraped school types to the seeded canonical types.
