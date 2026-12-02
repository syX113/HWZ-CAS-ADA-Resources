# Team A: Bestellungen, Positionen und Kundenabzüge typisieren

Aufgabe: [tag08_datenplattform/sql/20_core/team-a_bestellung_kunde.sql](../../../../tag08_datenplattform/sql/20_core/team-a_bestellung_kunde.sql) (Aufgaben 3.1 und 3.2)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Drei Lücken sind Regeln, die später jede Zahl bestimmen: welcher Tag gilt,
welche Position zählt, welche Kundenzeile bleibt. Formulieren Sie jede Regel
zuerst als Satz, dann als Ausdruck.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

- `TO_DATE(...)` schneidet von einem Timestamp die Uhrzeit ab.
- `REPLACE(text, ',', '.')` ersetzt das Komma durch einen Punkt.
- In `ORDER BY` sortiert `IFF(bedingung, 1, 0)` die Zeilen, für die die
  Bedingung nicht zutrifft, nach vorn.
- Für `classification`: Aus welchen Objekten entsteht `core.bestellposition`?

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

| Lücke | Lösung | Begründung |
|---|---|---|
| 1 | `TO_DATE(TO_TIMESTAMP_NTZ(bestelldatum))` | `bestelldatum` ist schon Lokalzeit Europe/Zurich. Aus `bestellzeit_utc` fielen 4'760 Bestellungen auf den Vortag (Aufgabe 1.3). |
| 2 | `REPLACE(p.einzelpreis, ',', '.')` an beiden Stellen | korrigiert die zwölf Preise; `hatte_komma` hält fest, welche es waren |
| 3 | `b.bestell_id IS NOT NULL AND NOT b.ist_storniert` | Gültig ist eine Position mit Bestellung, die nicht storniert ist. Bestellungen ohne Status zählen als nicht storniert. |
| 4 | `IFF(name = UPPER(name), 1, 0), name` | Die Dublette mit dem Namen in Grossbuchstaben kommt nach hinten; `ROW_NUMBER() = 1` behält die normale Schreibweise. |
| 5 | vertraulich | `core.bestellposition` entsteht aus `raw_shop.bestellposition` (intern) und `core.bestellung` (vertraulich). Es gilt die strengste Stufe. |

### Kontrollwerte

| Prüfung | Wert |
|---|---|
| `core.bestellung` | 58'110, davon 8'657 storniert und 25 ohne Status |
| `core.bestellposition` | 84'310, davon 141 ohne Bestellung, 71'633 gültig |
| Umsatz gültiger Positionen | 4'299'423.38 CHF; mit verworfenen Komma-Preisen 4'298'437.86 |
| `core.kunde_abzug` | 262'764 Zeilen (262'878 in RAW, 114 Dubletten), 94'043 Kunden, 2'727 Zeilen ohne Ort: 220 leer (75, 65, 80 je Abzug), 2'507 mit 'nan' |
| Bestellungen, die in UTC auf den Vortag fielen | 4'760 |
| Bestellungen mit Kundennummer ohne Stammsatz | 1'495 mit 1'164 Kundennummern |
| Assertions | dreimal 0 |

Die 1'495 Bestellungen sind ein Fall für den Platzhalter `-1` «unbekannt»:
Die Kundennummer ist bekannt, der Stammsatz fehlt.

### Typische Denkfehler

- Manche leiten `ist_gueltig` aus dem Status der Position ab. Entscheidend
  ist wie an Tag 7 aber der Status der Bestellung. Sonst gälten auch die 141
  Positionen ohne Bestellung als gültig, obwohl ihnen Tag, Kunde und Kanal
  fehlen.
- Manche schreiben `status <> 'storniert'` statt `NOT ist_storniert`. Für die
  25 Bestellungen ohne Status ist der Vergleich UNKNOWN, und ihre Positionen
  fallen ohne Meldung heraus (Tag 7).

Lösungs-SQL: [team-a_bestellung_kunde_loesung.sql](team-a_bestellung_kunde_loesung.sql)

</details>
