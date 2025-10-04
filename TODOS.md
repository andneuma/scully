
- [ ] Connector to berlin.de calendar, cyclic scraping
    * Query Oberschulen: https://www.berlin.de/ba-mitte/politik-und-verwaltung/aemter/schul-und-sportamt/schule/artikel.1496241.php
    * Query OSZ (tricky): https://www.berlin.de/land/kalender/index.php?c=343
- [ ] Sort by most commented
- [ ] Maybe use OpenData capabilities?
    * Overview: https://www.berlin.de/sen/bildung/service/daten/#az__0-s
    * Schüler:innen und Lehrer:innen-Stats:  https://daten.berlin.de/datensaetze/c3f96c4b-e891-41a7-aa13-39db8bc97008
- [ ] Highlight updates if changes are there since last login
    
### Big school data import

- [ ] Build importer scraping basic info following the berlin.de links
    * Address
    * Contact data
    * Description
- [ ] Make public GET endpoint reflecting the info on berlin.de in JSON format
- [ ] Stammdaten also available via https://www.bildungsstatistik.berlin.de/statistik/ListGen/Schuldaten.aspx
- [ ] Stats also available via https://www.bildungsstatistik.berlin.de/statistik/ListGen/Schuldaten_SDB.aspx