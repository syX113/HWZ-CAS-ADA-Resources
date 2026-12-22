# Sprint 1: Raw Layer

Aufgabe: [tag08_datenplattform/sprint-1_raw-layer.md](../../tag08_datenplattform/sprint-1_raw-layer.md)

## Aufgabe 2.1: Raw Layer laden

Tipps und Lösung stehen je Team in einer eigenen Datei:

| Team | Tipps und Lösung | Lösungs-SQL |
|---|---|---|
| A | [sql/10_raw/team-a_shop_crm.md](sql/10_raw/team-a_shop_crm.md) | [team-a_shop_crm_loesung.sql](sql/10_raw/team-a_shop_crm_loesung.sql) |
| B | [sql/10_raw/team-b_web_pim.md](sql/10_raw/team-b_web_pim.md) | [team-b_web_pim_loesung.sql](sql/10_raw/team-b_web_pim_loesung.sql) |
| C | [sql/10_raw/team-c_lager.md](sql/10_raw/team-c_lager.md) | [team-c_lager_loesung.sql](sql/10_raw/team-c_lager_loesung.sql) |
| D | [sql/10_raw/team-d_retoure.md](sql/10_raw/team-d_retoure.md) | [team-d_retoure_loesung.sql](sql/10_raw/team-d_retoure_loesung.sql) |

## Aufgabe 2.2: Der zweite Lauf

<details>
<summary><strong>Tipp 1</strong></summary>

`COPY INTO` führt je Tabelle Buch darüber, welche Dateien es geladen hat. Was geschieht mit diesem Buch, wenn die Tabelle ersetzt wird?

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

`FORCE = TRUE` weist `COPY INTO` an, die Load-Metadaten zu übergehen. Vergleichen Sie nach jedem Schritt neben der Zeilenzahl auch `first_loaded`. Zu Frage 3: Auch ein Stream gehört zu genau einer Tabelle.

</details>

<details>
<summary><strong>Lösung</strong></summary>

| Schritt | Zeilen | Begründung |
|---|---:|---|
| 1, Datei noch einmal | 58'110 | Die Load-Metadaten der Tabelle kennen jede geladene Datei; `COPY` lädt keine ein zweites Mal. |
| 2, `CREATE OR REPLACE TABLE` | 58'110 | Die neue Tabelle hat keine Load-Metadaten und lädt alle Dateien neu. |
| 3, `FORCE = TRUE` | 116'220 | `FORCE` übergeht die Load-Metadaten; jede Bestellung steht zweimal da. |

Die Testtabelle `qualitaet.zweiter_lauf_x` zeigt dieselben Zahlen, und `first_loaded` springt nach Schritt 2 auf den neuen Ladelauf.

### Was nach Schritt 2 fehlt (Frage 2)

Die Zeilenzahl stimmt, aber `geladen_am` zeigt den neuen Ladelauf statt des ursprünglichen, und die Load History gehört zu einer Tabelle, die es nicht mehr gibt. Der Raw Layer kann nicht mehr belegen, wann was geladen wurde. Das bemerkt niemand von selbst, während die Verdopplung aus Schritt 3 spätestens im Core Layer auffällt: Dort meldet sie die Assertion «Business Key eindeutig».

### Der Stream von Team B (Frage 3)

Ersetzt jemand `raw_web.event` mit `CREATE OR REPLACE`, geht die Historie der Tabelle verloren, und `raw_web.event_neu` wird laut Snowflake-Dokumentation ungültig (stale). Der nächste `MERGE` des Core Layers bricht ab, bis der Stream neu angelegt ist. Ein neu angelegter Stream sieht aber nur, was nach seiner Entstehung geladen wird.

### Prüfen an der Testtabelle

Die Testtabelle ist neu und leer, weil ein Clone von `raw_shop.bestellung` andere Zahlen ergäbe: Er übernimmt die Zeilen, aber nicht die Load-Metadaten. Schon Schritt 1 würde deshalb jede Datei ein zweites Mal laden (116'220).

Hat jemand trotzdem `raw_shop.bestellung` selbst verändert, legt Team A die Tabelle mit `CREATE OR REPLACE` neu an und lädt einmal (58'110). Bei `raw_web.event` legt Team B nach der Tabelle auch den Stream neu an, noch vor dem ersten `COPY`; der `MERGE` auf `event_id` übernimmt danach nichts doppelt.

</details>

## Aufgabe 2.3: Abbruch beim Laden der Codeliste

<details>
<summary><strong>Tipp 1</strong></summary>

Die Meldung sagt nicht, dass die Datei kaputt ist. Sie sagt, dass die Bytes nicht zum angenommenen Encoding passen.

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Die Codeliste kommt aus einem älteren System. Fragen Sie die Stage mit beiden File Formats ab und vergleichen Sie die Zeile G1:

```sql
SELECT $1, $2
FROM @plattform.landezone/referenz/retourengrund.csv (FILE_FORMAT => 'plattform.ff_csv_latin1');
```

</details>

<details>
<summary><strong>Lösung</strong></summary>

Umgesetzt wird Vorschlag 2, das File Format mit dem passenden Encoding.

| Vorschlag | Zeilen | G1 | Folge |
|---|---:|---|---|
| 1, `ON_ERROR = CONTINUE` | 5 | fehlt | Die Zeile mit dem ungültigen Byte wird übersprungen, und jede Retoure mit G1 findet später keinen Grund. |
| 2, `plattform.ff_csv_latin1` | 6 | korrekt, mit ö und Eszett | Alle sechs Gründe sind lesbar. |
| 3, `REPLACE_INVALID_CHARACTERS = TRUE` | 6 | «Gr��e passt nicht» | ö und Eszett werden je zum Ersatzzeichen U+FFFD. Der Fehler ist danach unsichtbar und lässt sich nicht mehr rückgängig machen. |

Die Datei ist in Ordnung, sie ist nur anders kodiert, als das File Format annimmt. Dass der Befehl mit `ABORT_STATEMENT` abbricht, ist erwünscht: So gelangt kein falscher Text in den Raw Layer.

Vor dem Laden hätte man das Problem mit einer Query auf die Stage erkannt (Tipp 2) oder in einer Lieferabsprache, die das Encoding nennt. Deshalb steht das Encoding in `source_lineage` von `raw_retoure.retourengrund`.

</details>

## Aufgabe 2.4: Review 1, vollständig?

<details>
<summary><strong>Tipp 1</strong></summary>

Vergleichen Sie zwei Zahlen, die unabhängig voneinander entstehen: Dateien in der Landing Zone und Dateien mit Zeilen in der Tabelle, Tage im Kalender und Tage mit Daten, Retouren und Bestellungen.

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

`DIRECTORY(@plattform.landezone)` listet die Dateien der Stage, `COUNT(DISTINCT quelldatei)` zählt jene mit Zeilen. Bei Team B zeigt `MAX(geladen_am)` den letzten Ladelauf, bei Team C steht `mart.dim_datum` für die 365 Tage, und Team D braucht `NOT EXISTS`.

</details>

<details>
<summary><strong>Lösung</strong></summary>

| Team | Zahl | Einordnung |
|---|---|---|
| A | 364 von 365 Tagesdateien | Fehler der Quelle. `bestellung_2025-02-12.csv` hat 0 Byte. Die Positionsdatei desselben Tages ist vorhanden; 123 ihrer 124 Positionen finden deshalb keine Bestellung. Dazu kommen 18 Positionen mit Bestellnummern B99..., eine davon am selben Tag: zusammen 141 Positionen ohne gültige Bestellung. |
| B | 822'587 Zeilen nach der Nachlieferung von 10.30 Uhr, 818'607 um 10.00 Uhr | Kein Fehler, wenn der Task läuft. Steht die Tabelle um 11.00 Uhr noch bei 818'607, ist der Task angehalten, ein Fehler beim Laden. Die 3'980 neuen Zeilen enthalten Dubletten; der Raw Layer behält sie, der Core Layer entfernt sie. |
| C | 357 Tage mit Daten, 8 Tage ohne (3.2., 4.2., 17.3., 6.4., 20.7., 9.9., 24.11., 8.12.) | Fehler der Quelle. An einem fehlenden Tag ist der Bestand unbekannt, nicht null; der Tag wird gekennzeichnet und nicht aufgefüllt. Fortschreiben ergäbe 365 x 4'993 = 1'822'445 Zeilen, davon 39'944 erfunden. |
| D | 53 Retouren, 5'836.40 CHF | Fehler der Quelle. Die Retouren bleiben und erhalten im Core Layer ein Kennzeichen. |

Bei Team A hilft es nicht, die Datei vom 12.2. mit `FORCE` erneut zu laden. Sie enthält keine Zeilen; helfen kann nur eine neue Lieferung des Shops.

</details>
