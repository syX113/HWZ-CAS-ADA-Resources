# Sprint 1: Rohschicht

10.00 bis 10.55 Uhr, danach Review 1 bis 11.10 Uhr.

## Auftrag

Jedes Team lädt seine Quellen unverändert aus der Landezone in seine
RAW-Schemas: alle Fachspalten als Text, dazu je Zeile die Herkunft. Die
Rohschicht bereinigt nichts. Sie ist der Beleg dafür, was geliefert wurde.

| Team | Datei | Objekte |
|---|---|---|
| A | [sql/10_raw/team-a_shop_crm.sql](sql/10_raw/team-a_shop_crm.sql) | `raw_shop.bestellung`, `raw_shop.bestellposition`, `raw_crm.kunde` |
| B | [sql/10_raw/team-b_web_pim.sql](sql/10_raw/team-b_web_pim.sql) | `raw_pim.artikel`, `raw_pim.preishistorie`, `raw_web.event` mit Stream und Task |
| C | [sql/10_raw/team-c_lager.sql](sql/10_raw/team-c_lager.sql) | `raw_lager.bestand`, `raw_lager.lager` |
| D | [sql/10_raw/team-d_retoure.sql](sql/10_raw/team-d_retoure.sql) | `raw_retoure.retoure`, `raw_retoure.retourengrund` |

**Fertig, wenn** alle Dateien geladen sind, die Zeilenzahl gegen die Quelle
geprüft ist, jede Zeile ihre Herkunft trägt, ein zweiter Lauf nichts ändert,
eine Nachlieferung aufgenommen wird, ohne Bekanntes erneut zu laden, und die
fünf Governance-Angaben gesetzt sind. Die vollständige Liste steht in der
[Review-Checkliste](vorlagen/review-checkliste_vorlage.md).

## Tipps aus der Praxis

- Zuerst die Datei ansehen, dann laden. Eine Stage lässt sich abfragen, ohne
  etwas zu laden:
  `SELECT $1, $2, $3 FROM @plattform.landezone/crm/ (FILE_FORMAT => 'plattform.ff_csv') LIMIT 5;`
- `LIST @plattform.landezone/lager/;` zeigt Dateien, Grösse und Zeitpunkt.
- `COPY INTO` merkt sich je Tabelle 64 Tage lang, welche Dateien geladen sind.
  Deshalb `CREATE TABLE IF NOT EXISTS` und nicht `CREATE OR REPLACE TABLE`.
- `CURRENT_TIMESTAMP()` ist in `COPY INTO` nicht erlaubt;
  `METADATA$START_SCAN_TIME` liefert den Zeitpunkt des Ladelaufs.
- Ein neuer Task ist angehalten. Er läuft erst nach `ALTER TASK ... RESUME`.

---

## Aufgabe 2.1: Rohschicht laden

**Situation.** Das Gerüst Ihres Teams enthält die Tabellen, die Ladebefehle
und die Prüfabfragen. Die Lücken sind Entscheidungen, keine Tipparbeit.

**Frage.** Füllen Sie die Lücken, führen Sie die Datei aus und beantworten Sie
die Fragen in den Kommentaren des Gerüsts.

**Erwartet.** Eine Datei, die ohne Fehler durchläuft, und die Ergebnisse der
Prüfabfragen am Ende der Datei.

## Aufgabe 2.2: Der zweite Lauf

**Situation.** Team A hat `raw_shop.bestellung` geladen, 58'110 Zeilen.
Danach geschieht nacheinander:

1. Ein Teammitglied führt die ganze Datei noch einmal aus.
2. Ein zweites ersetzt `CREATE TABLE IF NOT EXISTS` durch
   `CREATE OR REPLACE TABLE` und führt die Datei aus.
3. Ein drittes führt nur den Befehl `COPY INTO raw_shop.bestellung`
   aus, ergänzt um `FORCE = TRUE`.

**Frage.** Wie viele Zeilen enthält die Tabelle nach jedem Schritt? Was ist
nach Schritt 2 verloren, obwohl die Zeilenzahl stimmt? Was bedeutet Schritt 2
für Team B, dessen Stream auf `raw_web.event` liegt?

**Erwartet.** Drei Zeilenzahlen, zuerst geschätzt, dann mit der eigenen
Tabelle geprüft, und je ein Satz zu den beiden Folgefragen.

## Aufgabe 2.3: Abbruch beim Laden der Codeliste

**Situation.** Team D lädt `referenz/retourengrund.csv` mit dem Dateiformat
`plattform.ff_csv`. Der Befehl bricht ab: `Invalid UTF8 detected in string`.
Im Team liegen drei Vorschläge auf dem Tisch:

1. `ON_ERROR = CONTINUE` setzen.
2. Ein Dateiformat mit `REPLACE_INVALID_CHARACTERS = TRUE` verwenden.
3. Das Dateiformat `plattform.ff_csv_latin1` verwenden (`ENCODING = 'ISO88591'`).

**Frage.** Was steht nach jedem Vorschlag in `raw_retoure.retourengrund`,
insbesondere beim Grund G1? Welcher Vorschlag ist richtig, und woran hätte man
das Problem vor dem Laden erkannt?

**Erwartet.** Je Vorschlag die Zeilenzahl und der Text von G1, dazu die
Begründung für den gewählten Vorschlag.

## Aufgabe 2.4: Review 1, vollständig?

**Situation.** Jedes Team zeigt in drei Minuten seine Zeilenzahl, eine
Beispielzeile und einen unerwarteten Befund. Die anderen Teams fragen nach.

**Frage.** Ist Ihre Rohschicht vollständig? Beantworten Sie dazu die Frage
Ihres Teams mit einer Zahl:

| Team | Frage |
|---|---|
| A | In der Landezone liegen 365 Tagesdateien mit Bestellungen. Aus wie vielen stammen Zeilen in der Tabelle, und fehlt deshalb ein Tag? |
| B | Ist `raw_web.event` vollständig? Wie viele Zeilen zeigt die Tabelle jetzt, und wie viele um 10.00 Uhr? |
| C | Zwölf Monatsdateien: Für wie viele Tage liegen Bestände vor? Ist ein fehlender Tag ein Bestand null? |
| D | Wie viele Retouren verweisen auf eine Bestellung, die es im Shop nicht gibt? |

**Erwartet.** Je Team eine Zahl und eine Einordnung: Fehler der Quelle,
Fehler beim Laden oder kein Fehler.
