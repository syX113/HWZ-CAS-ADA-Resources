# Tag 8: Building a Data Platform, Lösungen

Lösungen zu den Aufgaben in [tag08_datenplattform](../../tag08_datenplattform/README.md).
Jede Aufgabendatei hat hier eine Markdown-Datei mit demselben Namen: gestufte
Tipps, Lösung mit Begründung, typische Denkfehler. Zu jedem SQL-Gerüst gehört
eine vollständige Lösungsdatei `*_loesung.sql` in Snowflake-Syntax.

## Inhalt

| Datei | Inhalt |
|---|---|
| [teil-1_auftrag-und-abstimmung.md](teil-1_auftrag-und-abstimmung.md) | Aufgaben 1.1 bis 1.6: Bus Matrix, Beschlüsse, Zeitzone, Kanal, Data Contract, Event Stream |
| [sprint-1_raw-layer.md](sprint-1_raw-layer.md) | Aufgaben 2.1 bis 2.4 |
| [sprint-2a_core-layer.md](sprint-2a_core-layer.md) | Aufgaben 3.1 bis 3.3 |
| [reflexion-1_grain-beurteilen.md](reflexion-1_grain-beurteilen.md) | Reflexion 1: Grain von `fakt_ansicht` beurteilen, mehrere vertretbare Lösungen mit Kriterien |
| [sprint-2b_dimensionen.md](sprint-2b_dimensionen.md) | Aufgaben 4.1 bis 4.4 |
| [reflexion-2_laden-und-historie.md](reflexion-2_laden-und-historie.md) | Reflexion 2: fünf Aussagen zu Laden und Historisierung |
| [sprint-3_fact-tables.md](sprint-3_fact-tables.md) | Aufgaben 5.1 bis 5.4 |
| [sprint-4_galaxy-schema.md](sprint-4_galaxy-schema.md) | Aufgaben 6.1 bis 6.4 |
| [reflexion-3_betrieb-in-drei-saetzen.md](reflexion-3_betrieb-in-drei-saetzen.md) | Reflexion 3: vier Störungen im Betrieb, Musterantworten mit Kriterien |
| [uebergabe-und-rueckschau.md](uebergabe-und-rueckschau.md) | Aufgaben 7.1 bis 7.3 |
| `sql/<layer>/<datei>.md` | Tipps und Lösung je SQL-Gerüst, daneben `<datei>_loesung.sql` |
| `vertraege/` | Data Contracts der vier Team-Dimensionen (Aufgabe 1.5): [dim_kunde](vertraege/dim_kunde.yml), [dim_artikel](vertraege/dim_artikel.yml), [dim_lager](vertraege/dim_lager.yml), [dim_grund](vertraege/dim_grund.yml) |
| [pruefung_duckdb.py](pruefung_duckdb.py) | rechnet jede genannte Zahl mit DuckDB über `daten/` nach |

Die Reihenfolge aller Lösungsdateien steht in
[90_setup_wiederherstellen.sql](../../tag08_datenplattform/sql/00_setup/90_setup_wiederherstellen.sql);
die Datei stellt die Plattform in Snowflake aus diesem Ordner wieder her.

## Prüfung mit DuckDB

```bash
.venv/bin/python "Lösungen/tag08_datenplattform/pruefung_duckdb.py"
```

Das Skript baut RAW, CORE und MART lokal nach, in derselben Logik und mit
denselben Namen wie die Lösungsdateien, spielt die drei Nachlieferungen in
der Reihenfolge des Tages ein, führt die Dimensionen zweimal aus und vergleicht
rund 200 Zahlen mit ihrem Kontrollwert, auch die Zahlen der drei Reflexionen.
Es läuft weniger als eine Minute. Nicht nachgebildet sind Stage, File Format,
`COPY INTO`, Stream und Task.

## Kontrollwerte des Tages

Ladeschnitt 1.1.2026, 00.00 Uhr Europe/Zurich; Tag in Europe/Zurich.

| Objekt | Wert |
|---|---|
| `raw_shop.bestellung`, `raw_shop.bestellposition`, `raw_crm.kunde` | 58'110 (364 von 365 Dateien), 84'310, 262'878 |
| `raw_pim.artikel`, `raw_pim.preishistorie` | 29'120, 49'429 |
| `raw_web.event` nach Erstlieferung und Nachlieferung 1, 2, 3 | 818'607, 822'587, 826'457, 830'157 |
| `raw_lager.bestand`, `raw_retoure.retoure`, `raw_retoure.retourengrund` | 1'782'501 (357 Tage), 8'581, 6 |
| `core.bestellposition` gültig, Umsatz | 71'633, 4'299'423.38 |
| `core.kunde_abzug` | 262'764 Zeilen, 94'043 Kunden |
| `core.event` je Lieferstufe, davon im Geschäftsjahr | 818'607 / 818'515; 822'067 / 821'915; 825'447 / 825'215; 828'657 / 828'315 |
| Sessions 30 Minuten, laut Quelle (nach Nachlieferung 3) | 206'073, 184'048 |
| `core.retoure` ohne Bestellbezug, nach dem Ladeschnitt | 53, 224 |
| `mart.dim_kunde` | 116'684 Sätze, 94'045 aktuell (zwei Platzhalter) |
| `mart.dim_artikel` nach Sprint 2b, nach Sprint 3 | 49'430 / 29'121, 49'432 / 29'123 |
| `mart.dim_lager`, `mart.dim_grund`, `mart.dim_kanal` | 11, 7, 8 |
| `mart.fakt_bestellung` | 71'633 Zeilen, 4'299'423.38 CHF, 1'902 Zeilen mit `kunde_sid -1` |
| `mart.fakt_ansicht` vor und nach 14.30 Uhr | 183'753 / 258'302, 184'342 / 259'269 |
| `mart.fakt_lagerbestand` | 1'782'501 Zeilen; Stichtag 79'024; Durchschnitt 69'543.73 |
| `mart.fakt_retoure` | 8'357 Zeilen, 509'254.25 CHF |
| Auswertung Umsatz je Ansicht | 336 Zeilen; Höchstwert Dezember, Outerwear & Coats, 47.99 CHF |

## Abweichungen von KONTROLLWERTE.md

| Wert | KONTROLLWERTE.md | Tag 8 | Grund |
|---|---:|---:|---|
| Events im Geschäftsjahr | 828'407 | 828'315 | Der Ladeschnitt gilt in Europe/Zurich, 00.00 Uhr ist 23.00 Uhr UTC. 92 Events aus der letzten Stunde des 31.12.2025 in UTC liegen danach. |
| Events nach dem Ladeschnitt | 250 | 342 | dieselben 92 Events |
| Sessions 30 Minuten, laut Quelle | 206'089, 184'061 | 206'073, 184'048 | Ladeschnitt in Europe/Zurich |
| Stufen des Event Streams, im Geschäftsjahr | 818'607, 822'007, 825'307 | 818'515, 821'915, 825'215 | Ladeschnitt in Europe/Zurich |
| `fakt_ansicht`, Ansichten | 184'460, 259'295 | 184'342, 259'269 | Ladeschnitt und Tag in Europe/Zurich; mit UTC reproduziert das Skript 184'460 und 259'295 genau |
| `fakt_bestellung`, Zeilen | 71'632 | 71'633 | KONTROLLWERTE.md zählt den Grain Tag, Kunde, Artikel, Kanal; Tag 8 übernimmt den Grain Bestellposition von Tag 7. Eine Kombination kommt in zwei Positionen vor; die Summe ist gleich. |

Die Zahl der nachgetragenen Events im Geschäftsjahr ist in beiden
Zählweisen 9'800. KONTROLLWERTE.md enthält keine Werte für die Dimensionen;
`dim_kunde` hat an Tag 7 einen Platzhalter (116'683 Sätze), an Tag 8 zwei.

Abweichungen von den bisherigen Folien: 116'918 Versionen von `dim_kunde`
entstehen nur mit Type 2 auch auf dem Ort (116'917 Versionen und ein
Platzhalter; 235 davon sind Lücken, kein Umzug). Tag 6 zählt mit Type 2 auf
Ort und Segment 116'922 Versionen: Dort bleibt der Text 'nan' im Ort ein Wert,
und fünf Wechsel zwischen leerem Ort und 'nan' gelten als Änderung; Tag 8 macht
wie Tag 7 aus 'nan' ein `NULL`. Ohne Ort sind nach dem Entfernen der 114 Dubletten
2'727 Abzugszeilen, 220 davon leer (75, 65 und 80 je Abzug) und 2'507 mit
'nan'; KONTROLLWERTE.md zählt in RAW 2'730, darunter 2'510 mit 'nan'.
143'698 Besucher sind 143'693; 27 % nicht angemeldet sind 27.1 %; 256'092
Fact-Zeilen der Auswertung sind 255'975. Die Folienwerte 183'872 und +588/379
entsprechen der Zählung in UTC; in Europe/Zurich gelten 183'753 und +589/378.
Die «16 Länder» sind 16 Schreibweisen von 14 Ländern.

## Snowflake und DuckDB

| Snowflake (Lösungsdateien) | DuckDB (`pruefung_duckdb.py`) |
|---|---|
| `COPY INTO ... FROM (SELECT $1, METADATA$FILENAME ...)` | `read_csv(..., filename = true)`, `read_json_objects(...)` |
| Stream und Task | Lieferstufen nacheinander laden; der Stream ist ein Filter auf `geladen_am` |
| `satz:event_id::VARCHAR` | `satz->>'event_id'` |
| `TO_TIMESTAMP_NTZ(s, 'YYYY-MM-DD"T"HH24:MI:SS"Z"')` | `strptime(s, '%Y-%m-%dT%H:%M:%SZ')` |
| `CONVERT_TIMEZONE('UTC', 'Europe/Zurich', ts)` | Makro mit `timezone()`, Session in UTC |
| `IFF(c, a, b)` | Makro `iff` mit `CASE` |
| `COUNT(DISTINCT a, b)` | `count(DISTINCT (a, b))` |
| `DEFAULT mart.seq_kunde.NEXTVAL` | `DEFAULT nextval('mart.seq_kunde')` |
| `REGEXP_SUBSTR(s, muster)`, `RLIKE(s, muster)` | `regexp_extract`, `regexp_full_match` |
| `TO_DATE(text)` | `CAST(text AS DATE)` |
| `information_schema.tables.comment`, Schemanamen gross | `information_schema.tables.TABLE_COMMENT`, Schemanamen klein |

Gleich in beiden: `QUALIFY`, `MERGE INTO ... WHEN MATCHED ... WHEN NOT MATCHED`,
`LAST_VALUE(... IGNORE NULLS)`, `COUNT_IF`, `COMMENT ON TABLE ... IS $$...$$`.

## In Snowflake nicht ausgeführt

Alle Zahlen sind mit DuckDB nachgerechnet; gegen eine Snowflake-Instanz ist
keine Datei gelaufen. Offen sind insbesondere:

- `COPY FILES` aus dem Git-Repository in die Landing Zone (`00_setup_plattform.sql`)
- das Verhalten von `ON_ERROR = CONTINUE` bei ungültigem UTF-8 (erwartet: 5 Zeilen, G1 fehlt)
- `EXECUTE IMMEDIATE FROM` mit Umlaut im Pfad und `USE`-Anweisungen in den
  ausgeführten Dateien (`90_setup_wiederherstellen.sql`)
- Laufzeit und Kosten des Tasks im Takt von fünf Minuten
- der Stream nach `CREATE OR REPLACE` von `raw_web.event` (erwartet: ungültig,
  der `MERGE` des Core Layers bricht ab; Aufgabe 2.2)
- ein Task, der nach Wochen wieder anläuft: `COPY` überspringt Dateien mit
  unbekanntem Ladestatus (älter als 64 Tage) ohne Fehlermeldung, nachladen mit
  `LOAD_UNCERTAIN_FILES = TRUE`; der Stream kann inzwischen ungültig sein
  (Reflexion 3, Leitfrage 3; Angaben aus der Snowflake-Dokumentation)
