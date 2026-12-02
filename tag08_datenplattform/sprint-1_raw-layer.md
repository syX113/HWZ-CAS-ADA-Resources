# Sprint 1: Raw Layer

10.00 bis 10.55 Uhr, danach Review 1 bis 11.10 Uhr.

## Auftrag

Jedes Team lädt seine Quellen unverändert aus der Landing Zone in seine
RAW-Schemas: alle Fachspalten als Text, dazu je Zeile die Herkunft. Der
Raw Layer bereinigt nichts. Er ist der Beleg dafür, was geliefert wurde.

| Team | Datei | Objekte |
|---|---|---|
| A | [sql/10_raw/team-a_shop_crm.sql](sql/10_raw/team-a_shop_crm.sql) | `raw_shop.bestellung`, `raw_shop.bestellposition`, `raw_crm.kunde` |
| B | [sql/10_raw/team-b_web_pim.sql](sql/10_raw/team-b_web_pim.sql) | `raw_pim.artikel`, `raw_pim.preishistorie`, `raw_web.event` mit Stream und Task |
| C | [sql/10_raw/team-c_lager.sql](sql/10_raw/team-c_lager.sql) | `raw_lager.bestand`, `raw_lager.lager` |
| D | [sql/10_raw/team-d_retoure.sql](sql/10_raw/team-d_retoure.sql) | `raw_retoure.retoure`, `raw_retoure.retourengrund` |

### Definition of Done

- Alle Dateien sind geladen, die Zeilenzahl ist gegen die Quelle geprüft.
- Jede Zeile trägt ihre Herkunft.
- Ein zweiter Lauf ändert nichts.
- Eine Nachlieferung wird aufgenommen, ohne Bekanntes erneut zu laden.
- Die fünf Governance-Angaben sind gesetzt.

Die vollständige Liste steht in der
[Review-Checkliste](vorlagen/review-checkliste_vorlage.md).

## Tipps aus der Praxis

- Zuerst die Datei ansehen, dann laden. Eine Stage lässt sich abfragen, ohne
  etwas zu laden:

  ```sql
  SELECT $1, $2, $3
  FROM @plattform.landezone/crm/ (FILE_FORMAT => 'plattform.ff_csv')
  LIMIT 5;
  ```

- `LIST @plattform.landezone/lager/;` zeigt Dateien, Grösse und Zeitpunkt.
- `COPY INTO` merkt sich je Tabelle 64 Tage lang, welche Dateien geladen sind.
  Deshalb `CREATE TABLE IF NOT EXISTS` und nicht `CREATE OR REPLACE TABLE`.
- `CURRENT_TIMESTAMP()` ist in `COPY INTO` nicht erlaubt;
  `METADATA$START_SCAN_TIME` liefert den Zeitpunkt des Ladelaufs.
- Ein neuer Task ist angehalten. Er läuft erst nach `ALTER TASK ... RESUME`.

## Aufgabe 2.1: Raw Layer laden

| Format | Richtzeit | Sozialform |
|---|---|---|
| Lücke im Gerüst | 40 Minuten | im Team, Datei des eigenen Teams |

### Ausgangslage

Das Gerüst Ihres Teams enthält die Tabellen, die Ladebefehle und die
Prüf-Queries. Die Lücken sind Entscheidungen, keine Tipparbeit.

### Material

Die Datei Ihres Teams aus der Tabelle unter [Auftrag](#auftrag).

### Aufgabe

1. Füllen Sie die Lücken.
2. Führen Sie die Datei aus.
3. Beantworten Sie die Fragen in den Kommentaren des Gerüsts.

### Ergebnis

Eine Datei, die ohne Fehler durchläuft, und die Ergebnisse der Prüf-Queries
am Ende der Datei.

## Aufgabe 2.2: Der zweite Lauf

| Format | Richtzeit | Sozialform |
|---|---|---|
| Vorhersage | 5 Minuten | im Team |

### Ausgangslage

Team A hat `raw_shop.bestellung` geladen, 58'110 Zeilen. Danach geschieht
nacheinander:

1. Ein Teammitglied führt die ganze Datei noch einmal aus.
2. Ein zweites ersetzt `CREATE TABLE IF NOT EXISTS` durch
   `CREATE OR REPLACE TABLE` und führt die Datei aus.
3. Ein drittes führt nur den Befehl `COPY INTO raw_shop.bestellung`
   aus, ergänzt um `FORCE = TRUE`.

> [!WARNING]
> Die drei Schritte nicht an `raw_shop.bestellung`, `raw_web.event` oder einer
> anderen Raw-Tabelle nachstellen. Alle Teams bauen auf diesen Tabellen auf:
> `CREATE OR REPLACE` löscht den Beleg und macht den Stream von Team B
> unbrauchbar, `FORCE = TRUE` verdoppelt die Zeilen für alle folgenden Sprints.
> Geprüft wird an einer eigenen Testtabelle.

### Material

Testtabelle im Schema `qualitaet`, geladen wie `raw_shop.bestellung`. Statt `x`
den Buchstaben des eigenen Teams einsetzen.

```sql
CREATE TABLE IF NOT EXISTS qualitaet.zweiter_lauf_x (
  bestell_id VARCHAR, kunde_id VARCHAR, bestelldatum VARCHAR, status VARCHAR,
  kanal VARCHAR, anzahl_artikel VARCHAR,
  quelldatei VARCHAR, zeilennummer NUMBER, geladen_am TIMESTAMP_LTZ);

COPY INTO qualitaet.zweiter_lauf_x
FROM (SELECT $1, $2, $3, $4, $5, $6,
             METADATA$FILENAME, METADATA$FILE_ROW_NUMBER, METADATA$START_SCAN_TIME
      FROM @plattform.landezone/shop/bestellung/)
FILE_FORMAT = (FORMAT_NAME = 'plattform.ff_csv')
PATTERN = '.*bestellung_2025-.*[.]csv';

SELECT COUNT(*) AS row_count, MIN(geladen_am) AS first_loaded
FROM qualitaet.zweiter_lauf_x;
```

Die drei Anweisungen einmal ausführen, dann die Schritte 1 bis 3 an der
Testtabelle nachstellen. Zum Schluss: `DROP TABLE qualitaet.zweiter_lauf_x;`

### Aufgabe

1. Wie viele Zeilen enthält die Tabelle nach jedem Schritt?
2. Was ist nach Schritt 2 verloren, obwohl die Zeilenzahl stimmt?
3. Was bedeutet Schritt 2 für Team B, dessen Stream auf `raw_web.event` liegt?
   Nur durchdenken, nicht ausprobieren.

### Ergebnis

Drei Zeilenzahlen, zuerst geschätzt, dann an der Testtabelle geprüft, und je
ein Satz zu den beiden Folgefragen.

## Aufgabe 2.3: Abbruch beim Laden der Codeliste

| Format | Richtzeit | Sozialform |
|---|---|---|
| Fehlersuche | 5 Minuten | im Team |

### Ausgangslage

Team D lädt `referenz/retourengrund.csv` mit dem File Format
`plattform.ff_csv`. Der Befehl bricht ab: `Invalid UTF8 detected in string`.

### Material

Im Team liegen drei Vorschläge auf dem Tisch:

1. `ON_ERROR = CONTINUE` setzen.
2. Ein File Format mit `REPLACE_INVALID_CHARACTERS = TRUE` verwenden.
3. Das File Format `plattform.ff_csv_latin1` verwenden (`ENCODING = 'ISO88591'`).

### Aufgabe

1. Was steht nach jedem Vorschlag in `raw_retoure.retourengrund`,
   insbesondere beim Grund G1?
2. Welcher Vorschlag ist richtig?
3. Woran hätte man das Problem vor dem Laden erkannt?

### Ergebnis

Je Vorschlag die Zeilenzahl und der Text von G1, dazu die Begründung für den
gewählten Vorschlag.

## Aufgabe 2.4: Review 1, vollständig?

| Format | Richtzeit | Sozialform |
|---|---|---|
| Zahl plausibilisieren | 15 Minuten | Plenum, drei Minuten je Team |

### Ausgangslage

Jedes Team zeigt in drei Minuten seine Zeilenzahl, eine Beispielzeile und
einen unerwarteten Befund. Die anderen Teams fragen nach.

### Material

| Team | Frage |
|---|---|
| A | In der Landing Zone liegen 365 Tagesdateien mit Bestellungen. Aus wie vielen stammen Zeilen in der Tabelle, und fehlt deshalb ein Tag? |
| B | Ist `raw_web.event` vollständig? Wie viele Zeilen zeigt die Tabelle jetzt, und wie viele um 10.00 Uhr? |
| C | Zwölf Monatsdateien: Für wie viele Tage liegen Bestände vor? Ist ein fehlender Tag ein Bestand null? |
| D | Wie viele Retouren verweisen auf eine Bestellung, die es im Shop nicht gibt? |

### Aufgabe

1. Ist Ihr Raw Layer vollständig? Beantworten Sie dazu die Frage Ihres Teams
   mit einer Zahl.
2. Ordnen Sie den Befund ein: Fehler der Quelle, Fehler beim Laden oder kein
   Fehler.

### Ergebnis

Je Team eine Zahl und eine Einordnung.

> [!TIP]
> Tipps und Lösung: [Lösungen/tag08_datenplattform/sprint-1_raw-layer.md](../Lösungen/tag08_datenplattform/sprint-1_raw-layer.md)
