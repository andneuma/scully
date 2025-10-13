### Feature description via README.md
* Need a feature overview here

### Admin area
* We need an admin area + user model (or flag)
* There we need forms for...
    * School types
    * Degrees
* Possibility to CRUD users
    
### Fetch berlin_school_id
- [ ] Fetch the school ID ("03P45") when scraping for schools
- [ ] Use that if no stats have been found to query berlin schulverzeichnis via capybara

### Cyclic scraping
- [ ] Connector to berlin.de calendar, cyclic scraping
    * Query Oberschulen: https://www.berlin.de/ba-mitte/politik-und-verwaltung/aemter/schul-und-sportamt/schule/artikel.1496241.php
    * Query OSZ (tricky): https://www.berlin.de/land/kalender/index.php?c=343
- [ ] Highlight updates if changes are there since last login
    

### Add further stats
- [x] Nachfrage: https://www.sekundarschulen-berlin.de/nachfrage
- [x] Gym Stats in Berlin: https://www.gymnasium-berlin.net/statistikberlin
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

### Scraping date information in views
- [ ] Should inform users when last updates happened
- [ ] Should inform users about last scaper update (detail view)

### Reduce school types
- [x] Aggregate Schultypen


### Add degrees
- [x] Add Abschlüsse!
    * Need model
    * Might be tricky, some are implicit, others might have to be crowdsourced

### School type <-> degree mapping
- [x] Map degrees to school types

### Deployment
- [ ] Gitlab CI file => check how done elsewhere (incl rspec, sec scanning, etc)
- [ ] Deploy on hetzner server
- [ ] Register with coderat DNS


### Datatable / Filter improv
- [ ] In the filter section we want to filter for schools, that provide Abitur as degree. If toggled only schools with degree "Abitur" shall be displayed

### Checkup periodics
- [ ] We also need to prepare for periodically scraping data. We should introduce a ruby gem that does the job: @https://github.com/javan/whenever 

=> Whenever gem is cool!

We want to query

* DemandStats: once a month (first of month)
* Open school dates: daily!

### Tag der offenen Tür scraper
* Add Schnuppertage to query string (May-Ayim-Schule)
* Follow links, e.g. news posts and search there!