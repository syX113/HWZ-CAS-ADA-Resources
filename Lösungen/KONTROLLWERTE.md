# Kontrollwerte Datenbestand 2025

Kontrollwerte zum Datenbestand unter `daten/` für das Geschäftsjahr 1. Januar bis
31. Dezember 2025 (365 Tage). Der Ladeschnitt liegt beim 1. Januar 2026, 00.00 Uhr
UTC. Die Werte sind aus den Dateien im Repository berechnet, zuletzt am
22. Dezember 2026. Sehen Sie erst nach, wenn Ihre eigene Rechnung steht.

## 1 Raw Layer: Zeilenzahlen je Quelle

| Quelle | Datei oder Dateimenge | Zeilen |
|---|---|---:|
| Shop | `shop/bestellung/` (365 Tagesdateien, eine leer) | 58'110 |
| Shop | `shop/bestellposition/` (365 Tagesdateien) | 84'310 |
| CRM | `crm/kunde_*.csv.gz` (3 Vollabzüge) | 262'878 |
| PIM | `pim/artikel.csv` | 29'120 |
| PIM | `pim/preishistorie.csv` | 49'429 |
| Lagerverwaltung | `lager/bestand_*.csv.gz` (12 Monatsdateien) | 1'782'501 |
| Retourenportal | `retoure/retoure.csv` | 8'581 |
| Altsystem | `altsystem/rechnungszeile.csv.gz` | 516'384 |
| Altsystem | `altsystem/artikelcode.csv` (Latin-1) | 3'955 |
| Web-Tracking | `web/erstlieferung/` (73 Micro-Batches) | 818'607 |
| Web-Tracking | `web/nachlieferung_1..3.jsonl.gz` | 3'980 / 3'870 / 3'700 |
| Web-Tracking | Summe roh | 830'157 |

### Eingebaute und vorgefundene Besonderheiten

| Quelle | Besonderheit | Umfang |
|---|---|---:|
| Shop | Tagesdatei mit 0 Byte, auch ohne Kopfzeile: `bestellung_2025-02-12.csv` | 1 |
| Shop | Bestellungen ohne Status | 25 |
| Shop | Bestellungen mit Kundennummer ohne Stammsatz | 1'495 |
| Shop | Bestellungen mit Lücken in `position_nr` | 10 |
| Shop | Positionen ohne gültige Bestellung | 141 |
| Shop | Positionen mit Komma als Dezimalzeichen | 12 |
| Shop | Positionen mit Menge 0 | 6 |
| CRM | Kundenzeilen ohne Ort, über alle drei Vollabzüge | 2'730 |
| CRM | Schreibweisen für 14 Länder | 16 |
| PIM | Artikel ohne Kategorie | 60 |
| PIM | Artikel mit dem Text `nan` als Marke | 24 |
| PIM | Artikel mit dem Text `nan` als Bezeichnung | 2 |
| Lagerverwaltung | Tage ohne Daten, von 365 | 8 |
| Retourenportal | Retouren ohne gültigen Bestellbezug | 53 |
| Retourenportal | Retouren ohne Kundennummer | 2 |
| Retourenportal | Retouren mit Kundennummer ohne Stammsatz | 218 |
| Retourenportal | Retouren am Bestelltag | 14 |
| Retourenportal | Retouren nach dem Ladeschnitt, 1. bis 10.1.2026 | 224 |
| Retourenportal | Retoure mit Menge 0 und Retourwert 0.00: `R002835` | 1 |
| Web-Tracking | Events im Geschäftsjahr mit Kundennummer ohne Stammsatz | 15'240 |
| Web-Tracking | Events nach dem Ladeschnitt, `event_id` mit zehn statt neun Stellen | 250 |
| Altsystem | Zeilen, die eine Kombination aus Invoice und StockCode wiederholen | 10'026 |
| Altsystem | davon exakte Dubletten | 4'989 |
| Altsystem | StockCodes, die in `artikelcode.csv` fehlen | 112 |

Ergänzungen zu einzelnen Zeilen:

- Von den 141 Positionen ohne gültige Bestellung sind 18 eingebaut
  (Bestellnummern ab `B99`). Die anderen 123 gehören zu den Bestellungen vom
  12. Februar, deren Tagesdatei leer ist.
- Von den 1'495 Bestellungen ohne Stammsatz sind 30 eingebaut (`K9xxxxx`). Bei
  1'465 wurde der Kunde nach dem letzten Vollabzug vom 15. November angelegt und
  steht deshalb in keinem der drei Abzüge.
- Ohne Ort sind je Vollabzug 852, 900 und 978 Zeilen, davon 75, 65 und 80 mit
  leerem Feld und 777, 835 und 898 mit dem Text `nan`. Im letzten Stand je Kunde
  sind es 977 (80 leer, 897 `nan`).
- Ein Vollabzug enthält alle bis dahin angelegten Kunden. Als Dublette zählt eine
  Kundennummer nur, wenn sie im selben Abzug zweimal steht.
- Die 224 Retouren nach dem Ladeschnitt haben einen Retourwert von 14'402.72. Bis
  31. Dezember 2025 bleiben 8'357 Retouren mit 509'254.25.
- Im Altsystem bilden Invoice und StockCode keinen Key.
- `referenz/feiertage_ch_2025.json` enthält 33 Einträge an 23 Tagen. An 10 Tagen
  stehen zwei Einträge mit verschiedenem `types`, etwa am 6. Januar Public und
  Observance; ein Key braucht daher `date` und `types`. Die Näfelser Fahrt (GL)
  führt die Datei am 4. April 2025, gefeiert wurde sie am Donnerstag, 3. April.
  Der Fehler stammt von Nager.Date und bleibt in der Datei stehen.
- `tag05_python/daten/feiertage_ch_2025_v4.json`, die Response der Version v4 der
  API, enthält dieselben 33 Einträge mit demselben Fehler. Nach `explode` über
  `subdivisionCodes` sind es 182 Zeilen.
- `referenz/retourengrund.csv` und `altsystem/artikelcode.csv` sind in Latin-1
  gespeichert.

## 2 Core Layer

### Bestellungen, Kunden, Artikel und Events

| Grösse | Wert |
|---|---:|
| Bestellungen | 58'110 |
| davon storniert | 8'657 |
| davon retourniert | 5'862 |
| davon versandt / abgeschlossen / offen | 17'264 / 14'565 / 11'737 |
| davon ohne Status | 25 |
| Bestellpositionen | 84'310 |
| davon gültig (Bestellung vorhanden, nicht storniert) | 71'633 |
| Kundenzeilen aus drei Vollabzügen | 262'878 |
| Zeilen je Vollabzug | 81'232 / 87'564 / 94'082 |
| Dubletten innerhalb eines Vollabzugs | 37 / 38 / 39 |
| Kunden eindeutig über alle Vollabzüge | 94'043 |
| Artikel | 29'120 |
| Artikel mit mehr als einem Preissatz | 16'014 |
| Bestandszeilen | 1'782'501 |
| Artikel im Kernsortiment (mit Bestandsdaten) | 4'993 |
| Tage mit Bestandsdaten | 357 von 365 |
| Retouren | 8'581 |
| davon nach dem Ladeschnitt (1. bis 10.1.2026) | 224 |
| Events roh / dedupliziert / im Geschäftsjahr | 830'157 / 828'657 / 828'407 |
| davon Produktansichten (Typ `ansicht`) | 259'295 |
| Sessions nach der 30-Minuten-Regel | 206'089 |
| Sessions laut Quellangabe `sitzung_id` | 184'061 |

### Umsatz

| Grösse | Wert |
|---|---:|
| Umsatz ohne Stornierungen | 4'299'423.38 |
| Umsatz einschliesslich Stornierungen | 5'039'685.59 |
| Wert der stornierten Positionen | 740'262.21 |
| Umsatz ohne Stornierungen mit Fan-out (Preishistorie nur über `artikel_id` verbunden) | 7'348'742.74 |
| Umsatz ohne Stornierungen, wenn die Komma-Zeilen verworfen werden | 4'298'437.86 (985.52 weniger) |
| Retourwert aller 8'581 Retouren | 523'656.97 |
| Retourwert bis zum Ladeschnitt, 8'357 Retouren | 509'254.25 |

### Bestand, semi-additiv

| Grösse | Wert |
|---|---:|
| Bestand am 31. Dezember 2025 | 79'024 |
| Durchschnitt über die 357 Tage mit Daten | 69'543.73 |
| Summe über alle Zeilen (ohne fachliche Bedeutung) | 24'827'111 |

## 3 Altsystem UK: echte Daten

| Grösse | Wert |
|---|---:|
| Rechnungszeilen | 516'384 |
| davon Stornozeilen (`C`-Rechnungen) | 8'928 |
| Rechnungen | 24'885 |
| Artikelnummern | 4'067 |
| Zeilen ohne Kundennummer | 127'216 |
| Kunden | 4'331 |
| Länder | 38 |
| Zeilen mit Preis ≤ 0 | 2'467 |
| Artikelnummern mit mehr als einem Preis | 3'585 |
| Artikelnummern mit mehr als einer Bezeichnung | 629 |
| Umsatz GBP ohne Stornozeilen | 10'005'767.74 |
| Umsatz GBP einschliesslich Stornozeilen | 9'314'079.92 |

## 4 Der Event Stream nach Lieferungen

Stand nach jeder Lieferung, kumuliert. Tag und Ladeschnitt in UTC; eine neue
Session beginnt nach mehr als 30 Minuten ohne Event desselben Besuchers.

| Stand | roh | dedupliziert | im Geschäftsjahr | Sessions (30 min) | Sessions laut `sitzung_id` |
|---|---:|---:|---:|---:|---:|
| Erstlieferung | 818'607 | 818'607 | 818'607 | 205'688 | 183'753 |
| Nachlieferung 1 | 822'587 | 822'067 | 822'007 | 205'810 | 183'862 |
| Nachlieferung 2 | 826'457 | 825'447 | 825'307 | 205'957 | 183'964 |
| Nachlieferung 3 | 830'157 | 828'657 | 828'407 | 206'089 | 184'061 |

- Dubletten über alle Lieferungen: 1'500
- Events nach dem Ladeschnitt: 250
- Late Events, also nachgelieferte Events im Geschäftsjahr: 9'800

## 5 Mart: Zeilenzahlen der Fact Tables

| Fact Table | Grain | Zeilen | Kennzahl |
|---|---|---:|---|
| `fakt_bestellung` | Tag, Kunde, Artikel, Kanal | 71'632 | umsatz 4'299'423.38 |
| `fakt_ansicht` | Tag (UTC), Besucher, Artikel, Kanal | 184'460 | ansichten 259'295 |
| `fakt_lagerbestand` | Tag, Artikel, Lager | 1'782'501 | bestand, semi-additiv |
| `fakt_retoure` | Tag, Kunde, Artikel, Grund, Lager | 8'357 | retourwert 509'254.25 |

`fakt_retoure` und `fakt_ansicht` enthalten nur, was vor dem Ladeschnitt liegt.
Mit den 224 Retouren aus dem Januar 2026 hätte `fakt_retoure` 8'581 Zeilen und
einen Retourwert von 523'656.97.

Die Lösungen der Tage 7 und 8 laden `fakt_bestellung` je Bestellposition
(71'633 Zeilen, gleicher Umsatz) und setzen Tag und Ladeschnitt in
Europe/Zurich statt in UTC. Die Abweichungen zu den Abschnitten 4 und 5 stehen
mit Begründung in
[`tag08_datenplattform/README.md`](tag08_datenplattform/README.md#abweichungen-von-kontrollwertemd).
