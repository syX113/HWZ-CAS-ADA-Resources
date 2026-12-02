# Sprint 1: Raw Layer

Sprint 1 dauert von 10.00 bis 10.55 Uhr, danach folgt Review 1 bis 11.10 Uhr.

## Auftrag

Jedes Team lädt seine Quellen unverändert aus der Landing Zone in seine
RAW-Schemas: alle Fachspalten als Text, dazu je Zeile die Herkunft. Der
Raw Layer bereinigt nichts. Fragt das Controlling später, woher eine Bestellung
stammt, zeigt er die Datei und die Zeile, so wie das System sie geliefert hat.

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

Im Team, 40 Minuten, in der Datei des eigenen Teams.

### Ausgangslage

Das Gerüst Ihres Teams enthält die Tabellen, die Ladebefehle und die
Prüf-Queries. Offen sind die Stellen, an denen Sie etwas entscheiden müssen,
etwa wie ein fehlerhafter Satz behandelt wird, welche Dateien ein Befehl liest
oder wie die Tabelle eingestuft wird.

### Unterlagen

Die Datei Ihres Teams aus der Tabelle unter [Auftrag](#auftrag).

### Aufgabe

1. Füllen Sie die Lücken.
2. Führen Sie die Datei aus.
3. Beantworten Sie die Fragen in den Kommentaren des Gerüsts.

Am Ende läuft die Datei ohne Fehler durch, und Sie halten die Ergebnisse der
Prüf-Queries fest, die am Ende der Datei stehen.

## Aufgabe 2.2: Der zweite Lauf

Im Team, 5 Minuten.

### Ausgangslage

Im Betrieb läuft die Datei von Team A jede Nacht, und nach einer Störung
startet sie jemand auch einmal von Hand. Bevor das Plattform-Team das
freigibt, will es wissen, was dabei mit `raw_shop.bestellung` geschieht. Die
Tabelle ist geladen, 58'110 Zeilen. Danach geschieht nacheinander:

1. Ein Teammitglied führt die ganze Datei noch einmal aus.
2. Ein zweites ersetzt `CREATE TABLE IF NOT EXISTS` durch
   `CREATE OR REPLACE TABLE` und führt die Datei aus.
3. Ein drittes führt nur den Befehl `COPY INTO raw_shop.bestellung`
   aus, ergänzt um `FORCE = TRUE`.

> [!WARNING]
> Stellen Sie die drei Schritte nicht an `raw_shop.bestellung`, `raw_web.event`
> oder einer anderen Raw-Tabelle nach. Alle Teams bauen auf diesen Tabellen auf:
> `CREATE OR REPLACE` löscht den Beleg und macht den Stream von Team B
> unbrauchbar, `FORCE = TRUE` verdoppelt die Zeilen für alle folgenden Sprints.
> Prüfen Sie an einer eigenen Testtabelle.

### Unterlagen

Testtabelle im Schema `qualitaet`, geladen wie `raw_shop.bestellung`. Setzen Sie
statt `x` den Buchstaben Ihres Teams ein.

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

Führen Sie die drei Anweisungen einmal aus und stellen Sie dann die Schritte 1
bis 3 an der Testtabelle nach. Zum Schluss:
`DROP TABLE qualitaet.zweiter_lauf_x;`

### Aufgabe

1. Wie viele Zeilen enthält die Tabelle nach jedem Schritt? Schätzen Sie
   zuerst und prüfen Sie dann an der Testtabelle.
2. Was ist nach Schritt 2 verloren, obwohl die Zeilenzahl stimmt?
3. Was bedeutet Schritt 2 für Team B, dessen Stream auf `raw_web.event` liegt?
   Nur durchdenken, nicht ausprobieren.

Notieren Sie die drei Zeilenzahlen und zu Frage 2 und 3 je einen Satz.

## Aufgabe 2.3: Abbruch beim Laden der Codeliste

Im Team, 5 Minuten.

### Ausgangslage

Die Logistik will wissen, aus welchen Gründen Kundinnen und Kunden Ware
zurückschicken. Team D lädt dafür die Codeliste `referenz/retourengrund.csv`
mit dem File Format `plattform.ff_csv`. Der Befehl bricht ab:
`Invalid UTF8 detected in string`.

### Unterlagen

Im Team liegen drei Vorschläge auf dem Tisch:

1. `ON_ERROR = CONTINUE` setzen.
2. Das File Format `plattform.ff_csv_latin1` verwenden (`ENCODING = 'ISO88591'`).
3. Ein File Format mit `REPLACE_INVALID_CHARACTERS = TRUE` verwenden.

### Aufgabe

1. Was steht nach jedem Vorschlag in `raw_retoure.retourengrund`? Achten Sie
   besonders auf den Grund G1.
2. Welchen Vorschlag setzen Sie um, und warum?
3. Woran hätte man das Problem vor dem Laden erkannt?

Notieren Sie je Vorschlag die Zahl der Zeilen und den Text von G1.

## Aufgabe 2.4: Review 1, vollständig?

Im Plenum, 15 Minuten.

### Ausgangslage

Ab Sprint 2a baut der Core Layer auf dem Raw Layer auf. Fehlt dort etwas,
fehlt es in jeder späteren Zahl. Deshalb zeigt jedes Team in drei Minuten
seine Zeilenzahl, eine Beispielzeile und einen Befund, den es nicht erwartet
hat. Die anderen Teams fragen nach.

### Unterlagen

| Team | Frage |
|---|---|
| A | In der Landing Zone liegen 365 Tagesdateien mit Bestellungen. Aus wie vielen stammen Zeilen in der Tabelle, und fehlt deshalb ein Tag? |
| B | Ist `raw_web.event` vollständig? Wie viele Zeilen zeigt die Tabelle jetzt, und wie viele waren es um 10.00 Uhr? |
| C | Zwölf Monatsdateien: Für wie viele Tage liegen Bestände vor? Ist ein fehlender Tag ein Bestand null? |
| D | Wie viele Retouren verweisen auf eine Bestellung, die es im Shop nicht gibt? |

### Aufgabe

1. Ist Ihr Raw Layer vollständig? Beantworten Sie dazu die Frage Ihres Teams
   mit einer Zahl.
2. Ist das, was Sie nicht erwartet haben, ein Fehler der Quelle, ein Fehler
   beim Laden oder kein Fehler?

> [!TIP]
> Tipps und Lösung: [Lösungen/tag08_datenplattform/sprint-1_raw-layer.md](../Lösungen/tag08_datenplattform/sprint-1_raw-layer.md)
