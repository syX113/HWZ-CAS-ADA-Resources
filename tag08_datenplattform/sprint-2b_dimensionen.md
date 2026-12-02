# Sprint 2b: Dimensionen

Sprint 2b dauert von 12.35 bis 13.20 Uhr, danach folgt Review 2 bis 13.40 Uhr.

## Auftrag

Jedes Team baut seine Dimension nach den Beschlüssen aus Teil 1 und hält sie
im Data Contract fest. Bis zu drei andere Teams verwenden die Dimension.
Deshalb muss ihr Surrogate Key über alle Ladeläufe stabil bleiben.

| Team | Datei | Objekt | Historisierung |
|---|---|---|---|
| A | [sql/30_mart/team-a_dim_kunde.sql](sql/30_mart/team-a_dim_kunde.sql) | `mart.dim_kunde` | Type 2 nach Beschluss 1.2 |
| B | [sql/30_mart/team-b_dim_artikel.sql](sql/30_mart/team-b_dim_artikel.sql) | `mart.dim_artikel` | Type 2 nach Beschluss 1.2 |
| C | [sql/30_mart/team-c_dim_lager.sql](sql/30_mart/team-c_dim_lager.sql) | `mart.dim_lager` | Type 1 |
| D | [sql/30_mart/team-d_dim_grund.sql](sql/30_mart/team-d_dim_grund.sql) | `mart.dim_grund` | Type 1 |

### Definition of Done

- Der Surrogate Key stammt aus einer Sequenz.
- Der Platzhalter `-1` existiert.
- Type 2 ist mit halboffenem Zeitraum umgesetzt.
- Die vier Assertions sind bestanden.
- Der Data Contract liegt mit Version, Änderungspolitik und Zusagen vor.
- Die fünf Governance-Angaben stimmen mit dem Data Contract überein.

## Tipps aus der Praxis

- `kunde_sid NUMBER DEFAULT mart.seq_kunde.NEXTVAL`: Wer beim Einfügen keinen
  Wert angibt, erhält den nächsten Wert der Sequenz.
- Eine Sequenz garantiert eindeutige, aber nicht lückenlose Werte. Lücken sind
  kein Fehler.
- Das Ende einer Version ist der Beginn der nächsten:
  `LEAD(gueltig_ab) OVER (PARTITION BY artikel_id ORDER BY gueltig_ab)`.
- Ein `MERGE` bricht ab, wenn zwei Zeilen der Quelle auf dieselbe Zeile des
  Ziels treffen. Die Quelle muss auf dem Key des `MERGE` eindeutig sein.

## Aufgabe 4.1: Dimension laden

Im Team, 30 Minuten, in der Datei des eigenen Teams.

### Ausgangslage

Das Gerüst Ihres Teams lädt die Dimension per `MERGE`. Die Lücken betreffen
Keys, Platzhalter und Historisierung.

### Unterlagen

Die Datei Ihres Teams aus der Tabelle unter [Auftrag](#auftrag).

### Aufgabe

1. Füllen Sie die Lücken.
2. Führen Sie die Datei zweimal aus.
3. Vergleichen Sie die Prüf-Query nach beiden Läufen.

Die Datei ist fertig, wenn sie ohne Fehler durchläuft und nach dem zweiten
Lauf dieselbe Zeilenzahl und denselben höchsten Surrogate Key zeigt wie nach
dem ersten.

## Aufgabe 4.2: Type 2 auch auf dem Ort?

Im Team, 5 Minuten.

### Ausgangslage

Team A historisiert in `dim_kunde` das `segment` (Type 2) und überschreibt
den `ort` (Type 1). Das CRM-Team möchte Umsätze nach dem Wohnort zum
Zeitpunkt der Bestellung auswerten. Eine Kollegin schlägt deshalb vor, auch
den Ort als Type 2 zu führen, damit Umzüge sichtbar werden.

### Unterlagen

Die Query zählt die Ortswechsel zwischen zwei bekannten Orten:

```sql
SELECT COUNT(*) AS city_changes
FROM (SELECT ort, LAG(ort) OVER (PARTITION BY kunde_id ORDER BY abzug_am) AS previous_city
      FROM core.kunde_abzug)
WHERE ort <> previous_city;
```

### Aufgabe

1. Schätzen Sie zuerst: Wie viele zusätzliche Versionen entstehen, wenn eine
   neue Version auch dann beginnt, wenn sich `ort` gegenüber dem vorherigen
   Abzug unterscheidet?
2. Prüfen Sie dann mit der Query, wie viele Ortswechsel zwischen zwei
   bekannten Orten es gibt.
3. Woraus entstehen die zusätzlichen Versionen also?
4. Übernimmt Team A den Vorschlag?

Notieren Sie Ihre Schätzung, das Ergebnis der Query und Ihre Entscheidung mit
Begründung.

## Aufgabe 4.3: Neu aufbauen oder nachführen

Im Team, 10 Minuten.

### Ausgangslage

Das Merchandising plant das Sortiment mit den Ansichten je Kategorie und
schaut dazu jeden Morgen ins Dashboard. Am nächsten Morgen liefert das PIM
einen neuen Artikel, dessen `artikel_id` alphabetisch mitten im Bestand liegt.
`fakt_ansicht` ist gestern geladen worden und wird per `MERGE` nur ergänzt,
nicht neu aufgebaut.

An Tag 7 entstand `DIM_ARTIKEL` mit `CREATE OR REPLACE TABLE` und
`ROW_NUMBER()` als Surrogate Key. Für Tag 8 liegen zwei Fassungen vor, beide
ergeben 49'430 Sätze.

### Unterlagen

```sql
-- Fassung 1: einmal anlegen, danach nachführen
CREATE TABLE IF NOT EXISTS mart.dim_artikel (
  artikel_sid NUMBER DEFAULT mart.seq_artikel.NEXTVAL, ...);
MERGE INTO mart.dim_artikel t USING (...) s
ON t.artikel_id = s.artikel_id AND t.gueltig_ab = s.gueltig_ab
WHEN MATCHED THEN UPDATE SET ...
WHEN NOT MATCHED THEN INSERT (...) VALUES (...);

-- Fassung 2: jeder Lauf baut neu auf
CREATE OR REPLACE TABLE mart.dim_artikel AS
SELECT ROW_NUMBER() OVER (ORDER BY artikel_id, gueltig_ab) AS artikel_sid, ...
FROM core.preishistorie ...;
```

### Aufgabe

1. Team B lädt am Morgen den neuen Artikel. Was geschieht mit den gestern
   geladenen Zeilen von `fakt_ansicht`, wenn Team B dafür Fassung 1 ausführt,
   und was, wenn es Fassung 2 ausführt?
2. Würde das Merchandising einen Fehler im Dashboard bemerken?
3. Warum genügte an Tag 7 der Neuaufbau mit `ROW_NUMBER()`?

Notieren Sie je Fassung einen Satz zur Wirkung auf die Fact Table und
entscheiden Sie, welche Fassung Team B übernimmt.

## Aufgabe 4.4: Review 2, Assertions gegenseitig prüfen

Im Team, 20 Minuten. Jedes Team prüft die Dimension eines anderen Teams.

### Ausgangslage

Ab Sprint 3 schliessen alle Fact Tables an `dim_kunde` und `dim_artikel` an.
Ein Fehler in einer dieser Dimensionen verfälscht danach jede Kennzahl, ohne
dass eine Meldung erscheint. Prüfen Sie deshalb, ob die Dimension des anderen
Teams umsetzt, was in Teil 1 beschlossen wurde. Team A prüft `dim_artikel`,
Team B prüft `dim_kunde`. Team C und D prüfen Platzhalter, Key-Format und
Kommentar beider Type-2-Dimensionen gegen deren Data Contract.

### Unterlagen

[sql/40_qualitaet/scd2_assertions.sql](sql/40_qualitaet/scd2_assertions.sql)

### Aufgabe

1. Lesen Sie die Datei und ergänzen Sie die Lücke.
2. Halten Sie in einer Tabelle fest, welchen Fehler jede der vier Assertions
   findet und was dieser Fehler in einer Fact Table anrichten würde.
3. Führen Sie die Datei aus und notieren Sie das Ergebnis für die geprüfte
   Dimension.

> [!TIP]
> Tipps und Lösung: [Lösungen/tag08_datenplattform/sprint-2b_dimensionen.md](../Lösungen/tag08_datenplattform/sprint-2b_dimensionen.md)
