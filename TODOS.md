### Feature description via README.md
* Need a feature overview here

### Admin area
* We need an admin area + user model (or flag)
* There we need forms for...
    * School types
    * Degrees
* Possibility to CRUD users

### Cyclic scraping
- [ ] Connector to berlin.de calendar, cyclic scraping
    * Query Oberschulen: https://www.berlin.de/ba-mitte/politik-und-verwaltung/aemter/schul-und-sportamt/schule/artikel.1496241.php
    * Query OSZ (tricky): https://www.berlin.de/land/kalender/index.php?c=343
- [ ] Sort by most commented
- [ ] Maybe use OpenData capabilities?
    * Overview: https://www.berlin.de/sen/bildung/service/daten/#az__0-s
    * Schüler:innen und Lehrer:innen-Stats:  https://daten.berlin.de/datensaetze/c3f96c4b-e891-41a7-aa13-39db8bc97008
- [ ] Highlight updates if changes are there since last login
    

### Add further stats
- [ ] Nachfrage: https://www.sekundarschulen-berlin.de/nachfrage
- [ ] Gym Stats in Berlin: https://www.gymnasium-berlin.net/statistikberlin
- [ ] Stammdaten also available via https://www.bildungsstatistik.berlin.de/statistik/ListGen/Schuldaten.aspx
- [ ] Stats also available via https://www.bildungsstatistik.berlin.de/statistik/ListGen/Schuldaten_SDB.aspx

### Make data public
- [ ] Make public GET endpoint reflecting the info on berlin.de in JSON format

### Add personal / public notes to school
* Maybe will replace comments?
* Comments = public notes?

### Add teachers stats
- [x] model
- [x] display in index
- [x] display in details
- [x] remove self portrait (or now)

### Session features
- [ ] Store filtering information in session cookie

### Scraping date information in views
- [ ] Should inform users when last updates happened
- [ ] Should inform users about last scaper update (detail view)

### Reduce school types
- [x] Aggregate Schultypen
  => Rename: Gymnasien = Gymnasium
  => Rename: Integrierte Sekundarschule => Integrierte Sekundarschule (ISS)
  => Förderschulen zusammenführen (Lernen, geistige Entwicklung, Übrige): Förderschulen
  => Wirtschafts- u. Verwaltungsschule => include in Berufsfachschule
  => Remove Kosmetikschule
  => Remove Sonstige Ergänzungsschule
  => Remove Schulpraktisches Seminar
  => Remove Zweiter Bildungsweg
  => Remove Heilpraktikerschule
  => Remove Künstlerische Schule
  => Remove Ausländische Schule
  => Remove Sprachenschule
  => How to deal with Berufsschule mit sonderpäd. Aufgaben? => Include in Berufsschule


### Add degrees
- [x] Add Abschlüsse!
    * Need model
    * Might be tricky, some are implicit, others might have to be crowdsourced

### School type <-> degree mapping
- [x] Map degrees to school types

BERLIN_SCHOOLS = {
  "Grundschule" => [
    # Primary school (grades 1-6), no final qualification
  ],
  
  "Gymnasium" => [
    "Abitur", # After 12 years (grades 7-12 or 5-12 for grundständiges Gymnasium)
    "MSA",    # Mittlerer Schulabschluss (after grade 10)
    "EBBR"    # Erweiterte Berufsbildungsreife (can be obtained)
  ],
  
  "Integrierte Sekundarschule" => [
    "Abitur", # After 13 years (with gymnasiale Oberstufe)
    "MSA",    # Mittlerer Schulabschluss
    "EBBR",   # Erweiterte Berufsbildungsreife
    "BBR"     # Berufsbildungsreife
  ],
  
  "Gemeinschaftsschule" => [
    "Abitur", # After 13 years
    "MSA",    # Mittlerer Schulabschluss
    "EBBR",   # Erweiterte Berufsbildungsreife
    "BBR"     # Berufsbildungsreife
  ],
  
  "Berufliches Gymnasium / OSZ" => [
    "Abitur"  # Hochschulreife with vocational focus
  ],
  
  "Schulen mit sonderpädagogischem Förderschwerpunkt" => [
    "MSA",    # Mittlerer Schulabschluss
    "EBBR",   # Erweiterte Berufsbildungsreife
    "BBR",    # Berufsbildungsreife
    "BOA"     # Berufsorientierender Abschluss (for students with learning support needs)
  ]
}

# Abschlüsse Definitions:
ABSCHLUESSE = {
  "Abitur" => "Allgemeine Hochschulreife (university entrance qualification)",
  "MSA" => "Mittlerer Schulabschluss (intermediate school leaving certificate)",
  "EBBR" => "Erweiterte Berufsbildungsreife (extended vocational training readiness)",
  "BBR" => "Berufsbildungsreife (vocational training readiness)",
  "BOA" => "Berufsorientierender Abschluss (career-orienting certificate)"
}

# Example usage:
puts "School types and their possible qualifications:"
BERLIN_SCHOOLS.each do |school_type, abschluesse|
  puts "\n#{school_type}:"
  if abschluesse.empty?
    puts "  No final qualification (transition school)"
  else
    abschluesse.each do |abschluss|
      puts "  - #{abschluss}: #{ABSCHLUESSE[abschluss]}"
    end
  end
end