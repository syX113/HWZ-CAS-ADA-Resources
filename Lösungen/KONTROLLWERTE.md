# Kursstand: Kontrollwerte

**CAS Applied Data Analytics · HWZ**
Geschäftsjahr **1. Januar bis 31. Dezember 2025** (365 Tage) · Ladeschnitt **1. Januar 2026, 00.00 Uhr**

> Kontrollwerte für den ganzen Datenbestand unter `daten/`. Erst nachsehen, wenn die
> eigene Rechnung steht. Alle Werte sind aus den ausgelieferten Dateien berechnet, nicht gesetzt.

---

## 1 Rohschicht: Zeilenzahlen je Quelle

| Quelle | Datei oder Dateimenge | Zeilen |
|---|---|---|
| Shop | `shop/bestellung/` (365 Tagesdateien, eine leer) | 58'110 |
| Shop | `shop/bestellposition/` (365 Tagesdateien) | 84'310 |
| CRM | `crm/kunde_*.csv.gz` (3 Vollabzüge) | 262'878 |
| PIM | `pim/artikel.csv` | 29'120 |
| PIM | `pim/preishistorie.csv` | 49'429 |
| Lagerverwaltung | `lager/bestand_*.csv.gz` (12 Monatsdateien) | 1'782'501 |
| Retourenportal | `retoure/retoure.csv` | 8'581 |
| Altsystem | `altsystem/rechnungszeile.csv.gz` | 516'384 |
| Altsystem | `altsystem/artikelcode.csv` (Latin-1) | 3'955 |
| Web-Tracking | `web/erstlieferung/` (73 Mikro-Batches) | 818'607 |
| Web-Tracking | `web/nachlieferung_1..3.jsonl.gz` | 3'980 / 3'870 / 3'700 |
| Web-Tracking | **Summe roh** | **830'157** |

**Eingebaute und vorgefundene Besonderheiten**

- Leere Tagesdatei `bestellung_2025-02-12.csv`: **0 Byte**, nicht einmal eine Kopfzeile
- Positionen mit Komma als Dezimalzeichen: 12
- Positionen mit Menge 0: 6
- Positionen ohne gültige Bestellung: 141, davon 18 gesetzt, der Rest ist die Folge der leeren Tagesdatei
- Bestellungen ohne Status: 25
- Bestellungen mit Kundennummer ohne Stammsatz: 1'495, davon 30 gesetzt (`K9xxxxx`) und 1'465 **vorgefunden**: diese Kunden wurden nach dem letzten Vollabzug vom 15.11.2025 angelegt und stehen in keinem der drei Abzüge
- Kunden ohne Ort: 2'730 Zeilen über alle drei Vollabzüge, also 852, 900 und
  978 je Abzug; davon 75, 65 und 80 mit leerem Feld und 777, 835 und 898 mit dem
  Text `nan`. Im letzten Stand je Kunde sind es 977 (80 leer, 897 `nan`)
- Ein Vollabzug enthält **alle** bis dahin angelegten Kunden, dieselbe Kundennummer in zwei Vollabzügen ist keine Dublette, sondern der Normalfall
- Artikel ohne Kategorie: 60
- Lagertage ohne Daten: 8 von 365
- Retouren ohne gültigen Bestellbezug: 53
- `referenz/retourengrund.csv` und `altsystem/artikelcode.csv` sind **Latin-1**

---

## 2 Kernschicht

| Grösse | Wert |
|---|---|
| Bestellungen | 58'110 |
| davon storniert | 8'657 |
| davon retourniert | 5'862 |
| davon versandt / abgeschlossen / offen | 17'264 / 14'565 / 11'737 |
| davon ohne Status | 25 |
| Bestellpositionen | 84'310 |
| davon gültig (Bestellung vorhanden, nicht storniert) | 71'633 |
| Kundenzeilen aus drei Vollabzügen | 262'878 |
| Zeilen je Vollabzug | 81'232 / 87'564 / 94'082 |
| **Dubletten innerhalb eines Vollabzugs** | 37 / 38 / 39 |
| Kunden eindeutig über alle Vollabzüge | 94'043 |
| Artikel | 29'120 |
| Artikel mit mehr als einem Preissatz | 16'014 |
| Bestandszeilen | 1'782'501 |
| Artikel im Kernsortiment | 4'993 |
| Tage mit Bestandsdaten | 357 von 365 |
| Retouren | 8'581 |
| Ereignisse roh / dedupliziert / im Geschäftsjahr | 830'157 / 828'657 / **828'407** |
| davon Produktansichten | 259'295 |
| Sitzungen nach der 30-Minuten-Regel | **206'089** |
| Sitzungen laut Quellangabe `sitzung_id` | 184'061 |

**Umsatzkontrollwerte**

| Grösse | Wert |
|---|---|
| **Umsatz ohne Stornierungen** | **4'299'423.38** |
| Umsatz einschliesslich Stornierungen | 5'039'685.59 |
| Anteil der Stornierungen | 740'262.21 |
| **Fan-out bei fehlendem Gültigkeitszeitraum** | **7'348'742.74** |
| **Komma-Zeilen verworfen statt korrigiert** | 4'298'437.86 (-985.52) |
| Retourwert | 523'656.97 |

**Bestand, semi-additiv**

| Grösse | Wert |
|---|---|
| Bestand am Stichtag 2025-12-31 | **79'024** |
| Durchschnitt über die 357 Tage mit Daten | 69'543.73 |
| Summe über alle Zeilen, **fachlich bedeutungslos** | 24'827'111 |

---

## 3 Altsystem UK: echte Daten

| Grösse | Wert |
|---|---|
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

---

## 4 Der Strom im Tagesverlauf

| Stand | roh | dedupliziert | im Geschäftsjahr | Sitzungen (30 min) | Sitzungen laut Quelle |
|---|---|---|---|---|---|
| Erstlieferung | 818'607 | 818'607 | 818'607 | 205'688 | 183'753 |
| Nachlieferung 1 | 822'587 | 822'067 | 822'007 | 205'810 | 183'862 |
| Nachlieferung 2 | 826'457 | 825'447 | 825'307 | 205'957 | 183'964 |
| Nachlieferung 3 | 830'157 | 828'657 | **828'407** | **206'089** | 184'061 |

Dubletten über alle Lieferungen: 1'500 ·
Ereignisse nach dem Ladeschnitt: 250 ·
nachgetragene Ereignisse: 9'800

---

## 5 Auswertungsschicht: Zeilenzahlen der Fact Tables

| Fact Table | Grain | Zeilen | Kennzahl |
|---|---|---|---|
| `fakt_bestellung` | Tag · Kunde · Artikel · Kanal | **71'632** | umsatz 4'299'423.38 |
| `fakt_ansicht` | Tag · Besucher · Artikel · Kanal | **184'460** | ansichten 259'295 |
| `fakt_lagerbestand` | Tag · Artikel · Lager | **1'782'501** | bestand, semi-additiv |
| `fakt_retoure` | Tag · Kunde · Artikel · Grund · Lager | **8'581** | retourwert 523'656.97 |

Die Lösungen der Tage 7 und 8 laden `fakt_bestellung` je Bestellposition (71'633
Zeilen, gleicher Umsatz) und setzen Tag und Ladeschnitt in Europe/Zurich statt in
UTC. Die Abweichungen zu den Abschnitten 4 und 5 stehen mit Begründung in
[`tag08_datenplattform/README.md`](tag08_datenplattform/README.md#abweichungen-von-kontrollwertemd).

---

*Erzeugt aus dem ausgelieferten Kursstand. Bei unveränderter Zufallssaat (20250101) reproduzierbar.*
