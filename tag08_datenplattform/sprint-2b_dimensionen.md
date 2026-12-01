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

**Fertig, wenn** der Surrogate Key aus einer Sequenz stammt, der Platzhalter
`-1` existiert, Type 2 mit halboffenem Zeitraum umgesetzt ist, die vier
Zusicherungen bestanden sind, der Data Contract mit Version, Änderungspolitik
und Zusagen vorliegt und die fünf Governance-Angaben mit dem Vertrag
übereinstimmen.

## Tipps aus der Praxis

- `kunde_sid NUMBER DEFAULT mart.seq_kunde.NEXTVAL`: Wer beim Einfügen keinen
  Wert angibt, erhält den nächsten Wert der Sequenz.
- Eine Sequenz garantiert eindeutige, nicht lückenlose Werte. Lücken sind
  kein Fehler.
- Das Ende einer Version ist der Beginn der nächsten:
  `LEAD(gueltig_ab) OVER (PARTITION BY artikel_id ORDER BY gueltig_ab)`.
- Ein `MERGE` bricht ab, wenn zwei Zeilen der Quelle auf dieselbe Zeile des
  Ziels treffen. Die Quelle muss auf dem Schlüssel des `MERGE` eindeutig sein.

---

## Aufgabe 4.1: Dimension laden

**Situation.** Das Gerüst Ihres Teams lädt die Dimension per `MERGE`. Die
Lücken betreffen Schlüssel, Platzhalter und Historisierung.

**Frage.** Füllen Sie die Lücken, führen Sie die Datei zweimal aus und
vergleichen Sie die Prüfabfrage nach beiden Läufen.

**Erwartet.** Eine lauffähige Datei; nach dem zweiten Lauf dieselbe
Zeilenzahl und derselbe höchste Surrogate Key wie nach dem ersten.

## Aufgabe 4.2: Type 2 auch auf dem Ort?

**Situation.** Team A historisiert in `dim_kunde` das `segment` (Type 2) und
überschreibt den `ort` (Type 1). Eine Kollegin schlägt vor, auch den Ort als
Type 2 zu führen: Umzüge seien für Auswertungen nach Region wichtig.

**Frage.** Schätzen Sie zuerst: Wie viele zusätzliche Versionen entstehen,
wenn eine neue Version auch dann beginnt, wenn sich `ort` gegenüber dem
vorherigen Abzug unterscheidet? Prüfen Sie dann mit dieser Abfrage, wie viele
Ortswechsel zwischen zwei bekannten Orten es gibt:

```sql
SELECT COUNT(*) AS city_changes
FROM (SELECT ort, LAG(ort) OVER (PARTITION BY kunde_id ORDER BY abzug_am) AS previous_city
      FROM core.kunde_abzug)
WHERE ort <> previous_city;
```

Was sind die zusätzlichen Versionen also, und was folgt daraus für den
Vorschlag?

**Erwartet.** Eine Schätzung, das Ergebnis der Abfrage und eine Entscheidung
mit Begründung.

## Aufgabe 4.3: Neu aufbauen oder nachführen

**Situation.** An Tag 7 entstand `DIM_ARTIKEL` mit `CREATE OR REPLACE TABLE`
und `ROW_NUMBER()` als Surrogate Key. Für Tag 8 liegen zwei Fassungen vor,
beide ergeben 49'430 Sätze:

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

Am nächsten Morgen liefert das PIM einen neuen Artikel, dessen `artikel_id`
alphabetisch mitten im Bestand liegt. `fakt_ansicht` ist gestern geladen
worden und wird per `MERGE` nur ergänzt, nicht neu aufgebaut.

**Frage.** Was geschieht mit den gestern geladenen Zeilen von `fakt_ansicht`,
wenn Team B Fassung 1 erneut ausführt? Was bei Fassung 2? Warum genügte an
Tag 7 Fassung 1?

**Erwartet.** Je Fassung ein Satz zur Wirkung auf die Fact Table und eine
Entscheidung.

## Aufgabe 4.4: Review 2, Zusicherungen gegenseitig prüfen

**Situation.** Ein Beschluss im Plenum ist noch keine Implementierung. Jedes
Team prüft die Dimension eines anderen Teams: A prüft `dim_artikel`, B prüft
`dim_kunde`, C und D prüfen Platzhalter, Schlüsselformat und Kommentar beider
Type-2-Dimensionen gegen deren Vertrag.

**Frage.** Lesen Sie
[sql/40_qualitaet/scd2_zusicherungen.sql](sql/40_qualitaet/scd2_zusicherungen.sql)
und ergänzen Sie die Lücke. Welchen Fehler fängt jede der vier Zusicherungen,
und was würde dieser Fehler in einer Fact Table anrichten? Führen Sie die
Datei danach aus.

**Erwartet.** Eine Tabelle mit vier Zeilen (Zusicherung, Fehler, Folge in der
Fact Table) und das Ergebnis der Prüfung für die geprüfte Dimension.
