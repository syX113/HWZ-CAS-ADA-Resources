# Sprint 2b: Dimensionen

12.35 bis 13.20 Uhr, danach Review 2 bis 13.40 Uhr.

## Auftrag

Jedes Team baut seine Dimension nach den Beschlüssen aus Teil 1 und hält sie
im Data Contract fest. Die Dimension wird von bis zu drei anderen Teams
verwendet: Ihr Surrogate Key muss über alle Ladeläufe stabil bleiben.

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
- Eine Sequenz garantiert eindeutige, nicht lückenlose Werte. Lücken sind
  kein Fehler.
- Das Ende einer Version ist der Beginn der nächsten:
  `LEAD(gueltig_ab) OVER (PARTITION BY artikel_id ORDER BY gueltig_ab)`.
- Ein `MERGE` bricht ab, wenn zwei Zeilen der Quelle auf dieselbe Zeile des
  Ziels treffen. Die Quelle muss auf dem Key des `MERGE` eindeutig sein.

## Aufgabe 4.1: Dimension laden

| Format | Richtzeit | Sozialform |
|---|---|---|
| Lücke im Gerüst | 30 Minuten | im Team, Datei des eigenen Teams |

### Ausgangslage

Das Gerüst Ihres Teams lädt die Dimension per `MERGE`. Die Lücken betreffen
Keys, Platzhalter und Historisierung.

### Material

Die Datei Ihres Teams aus der Tabelle unter [Auftrag](#auftrag).

### Aufgabe

1. Füllen Sie die Lücken.
2. Führen Sie die Datei zweimal aus.
3. Vergleichen Sie die Prüf-Query nach beiden Läufen.

### Ergebnis

Eine lauffähige Datei; nach dem zweiten Lauf dieselbe Zeilenzahl und derselbe
höchste Surrogate Key wie nach dem ersten.

## Aufgabe 4.2: Type 2 auch auf dem Ort?

| Format | Richtzeit | Sozialform |
|---|---|---|
| Vorhersage | 5 Minuten | im Team |

### Ausgangslage

Team A historisiert in `dim_kunde` das `segment` (Type 2) und überschreibt
den `ort` (Type 1). Eine Kollegin schlägt vor, auch den Ort als Type 2 zu
führen: Umzüge seien für Auswertungen nach Region wichtig.

### Material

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
3. Was sind die zusätzlichen Versionen also, und was folgt daraus für den
   Vorschlag?

### Ergebnis

Eine Schätzung, das Ergebnis der Query und eine Entscheidung mit Begründung.

## Aufgabe 4.3: Neu aufbauen oder nachführen

| Format | Richtzeit | Sozialform |
|---|---|---|
| Vergleich | 10 Minuten | im Team |

### Ausgangslage

An Tag 7 entstand `DIM_ARTIKEL` mit `CREATE OR REPLACE TABLE` und
`ROW_NUMBER()` als Surrogate Key. Für Tag 8 liegen zwei Fassungen vor, beide
ergeben 49'430 Sätze.

Am nächsten Morgen liefert das PIM einen neuen Artikel, dessen `artikel_id`
alphabetisch mitten im Bestand liegt. `fakt_ansicht` ist gestern geladen
worden und wird per `MERGE` nur ergänzt, nicht neu aufgebaut.

### Material

```sql
-- Fassung 1: jeder Lauf baut neu auf
CREATE OR REPLACE TABLE mart.dim_artikel AS
SELECT ROW_NUMBER() OVER (ORDER BY artikel_id, gueltig_ab) AS artikel_sid, ...
FROM core.preishistorie ...;

-- Fassung 2: einmal anlegen, danach nachführen
CREATE TABLE IF NOT EXISTS mart.dim_artikel (
  artikel_sid NUMBER DEFAULT mart.seq_artikel.NEXTVAL, ...);
MERGE INTO mart.dim_artikel t USING (...) s
ON t.artikel_id = s.artikel_id AND t.gueltig_ab = s.gueltig_ab
WHEN MATCHED THEN UPDATE SET ...
WHEN NOT MATCHED THEN INSERT (...) VALUES (...);
```

### Aufgabe

1. Was geschieht mit den gestern geladenen Zeilen von `fakt_ansicht`, wenn
   Team B Fassung 1 erneut ausführt?
2. Was geschieht bei Fassung 2?
3. Warum genügte an Tag 7 Fassung 1?

### Ergebnis

Je Fassung ein Satz zur Wirkung auf die Fact Table und eine Entscheidung.

## Aufgabe 4.4: Review 2, Assertions gegenseitig prüfen

| Format | Richtzeit | Sozialform |
|---|---|---|
| Code lesen | 20 Minuten | Teams prüfen gegenseitig |

### Ausgangslage

Ein Beschluss im Plenum ist noch keine Implementierung. Jedes Team prüft die
Dimension eines anderen Teams: A prüft `dim_artikel`, B prüft `dim_kunde`,
C und D prüfen Platzhalter, Key-Format und Kommentar beider
Type-2-Dimensionen gegen deren Data Contract.

### Material

[sql/40_qualitaet/scd2_assertions.sql](sql/40_qualitaet/scd2_assertions.sql)

### Aufgabe

1. Lesen Sie die Datei und ergänzen Sie die Lücke.
2. Welchen Fehler fängt jede der vier Assertions, und was würde dieser Fehler
   in einer Fact Table anrichten?
3. Führen Sie die Datei danach aus.

### Ergebnis

Eine Tabelle mit vier Zeilen (Assertion, Fehler, Folge in der Fact Table) und
das Ergebnis der Prüfung für die geprüfte Dimension.

> [!TIP]
> Tipps und Lösung: [Lösungen/tag08_datenplattform/sprint-2b_dimensionen.md](../Lösungen/tag08_datenplattform/sprint-2b_dimensionen.md)
