# Team C: dim_lager, ohne Historisierung

Aufgabe: [tag08_datenplattform/sql/30_mart/team-c_dim_lager.sql](../../../../tag08_datenplattform/sql/30_mart/team-c_dim_lager.sql) (Aufgabe 4.1)

<details>
<summary><strong>Tipp 1</strong></summary>

Die Vorgabe für Platzhalter steht in Teil 1: Surrogate Key, Business Key und Text sind festgelegt.

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Beide `MERGE` verbinden über den Business Key. Unter `WHEN MATCHED` stehen bei Type 1 alle Attribute ausser den Keys.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-SQL: [team-c_dim_lager_loesung.sql](team-c_dim_lager_loesung.sql)

| Lücke | Lösung | Begründung |
|---|---|---|
| 1 | `SELECT -1 AS lager_sid, 'UNBEKANNT' AS lager_id, 'UNBEKANNT' AS bezeichnung` | Vorgabe der Plattform; der feste Key ist bei allen Dimensionen gleich. |
| 2 | `t.lager_id = s.lager_id` | Bei Type 1 gibt es je Verteilzentrum genau einen Satz. |
| 3 | `bezeichnung = s.bezeichnung, breitengrad = s.breitengrad, laengengrad = s.laengengrad` | Eine neue Bezeichnung überschreibt die alte im bestehenden Satz. |

### Umbenennung eines Verteilzentrums

Es behält seinen `lager_sid`. Alle Facts, auch die vergangenen, zeigen danach den neuen Namen; der alte ist verloren. Das ist richtig, solange eine Umbenennung die Bedeutung nicht ändert.

### Kontrollwerte

Die Dimension hat 11 Sätze, 10 Verteilzentren und den Platzhalter. Jede `lager_id` aus Bestand und Retouren findet ihren Satz; beide Prüfungen zeigen 0.

</details>
