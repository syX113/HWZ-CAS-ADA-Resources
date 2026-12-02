# Zwei Fassungen, ein Ergebnis

Aufgabe: [tag07_sql/uebung-5_zwei-fassungen.sql](../../tag07_sql/uebung-5_zwei-fassungen.sql)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Für den Join mit DIM_KUNDE zählt nur eine Frage: Wie viele Zeilen in DIM_KUNDE passen zu einer `kunde_sid` der Fact Table, keine, eine oder mehrere? Für die Gegenprobe: Was ergibt `NULL = NULL`?

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

`IS NOT DISTINCT FROM` behandelt zwei NULL als gleich. Für die Hebel: Ein Filter kann Partitions nur ausschliessen, wenn er auf einer Spalte der gelesenen Tabelle liegt. Zählen Sie je Fassung die Joins und die Zeilen, die in den ersten Join gehen.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-SQL: [uebung-5_zwei-fassungen_loesung.sql](uebung-5_zwei-fassungen_loesung.sql)

### Ergebnis

Beide Fassungen liefern dieselben 27 Kategorien für März 2025, zusammen 277'673.41 CHF; zuoberst steht Outerwear & Coats mit 35'842.36 CHF. Die Gegenprobe ergibt 27, 27, 0 und 0. In den nächtlichen Lauf gehört Fassung B.

| Hebel | Fassung A | Fassung B |
|---|---|---|
| gelesene Spalten | nur scheinbar verletzt | eingehalten |
| gelesene Partitions | verletzt | eingehalten |
| Zeilen in Joins | verletzt | eingehalten |
| Zahl der Joins | verletzt | ein Join |

### Begründung

Der Join mit DIM_KUNDE ändert das Ergebnis nicht. `kunde_sid` ist der Surrogate Key, jede Version hat ihren eigenen; deshalb passt zu jeder Zeile der Fact Table genau eine Zeile, und nichts vervielfacht sich. Verloren geht auch nichts, weil Zeilen ohne bekannten Kunden auf den Unknown Member -1 zeigen, der in DIM_KUNDE steht. Ohne Unknown Member, mit NULL in `kunde_sid`, fielen im März 2 Zeilen weg.

Die Lücke der Gegenprobe lautet `y.kategorie IS NOT DISTINCT FROM x.kategorie`, in der zweiten Subquery umgekehrt. Mit `=` meldet die Gegenprobe je eine Abweichung in beide Richtungen, nämlich die Gruppe ohne Kategorie (60 Artikel ohne Kategorie, im März 276.55 CHF). Die Zeile ist in beiden Ergebnissen vorhanden, aber `NULL = NULL` ist nicht wahr.

Zu den Hebeln in Fassung A:

- Gelesene Spalten: `SELECT *` steht in einer CTE; gelesen werden trotzdem nur die Spalten, die die Query weiterverwendet.
- Gelesene Partitions: Der Filter liegt auf `d.datum` in DIM_DATUM, nicht auf einer Spalte der Fact Table. B filtert auf `f.datum_sid`.
- Zeilen in Joins: A liest alle 71'633 Zeilen der Fact Table und reduziert sie erst über den Join mit DIM_DATUM auf 4'610. B filtert vor dem Join und verdichtet auf 4'265 Zeilen je Artikelversion.
- Zahl der Joins: DIM_KUNDE liefert keine Spalte, und DIM_DATUM ist vermeidbar, weil `datum_sid` lesbar ist (JJJJMMTT).

B setzt voraus, dass `datum_sid` die Form JJJJMMTT hat. Das ist eine gewollte Ausnahme in DIM_DATUM; bei einem Key aus einer Sequence ginge nur der Weg über die Dimension.

Im Query Profile (nur in Snowflake, die Werte selbst ablesen) ist zu erwarten:

| Angabe | Fassung A | Fassung B |
|---|---|---|
| TableScans | 4 (Fact Table, DIM_DATUM, DIM_KUNDE, DIM_ARTIKEL) | 2 (Fact Table, DIM_ARTIKEL) |
| Partitions scanned und total, Fact Table | alle | alle, solange die Tabelle klein ist |
| Bytes scanned | grösser, vor allem durch DIM_KUNDE mit 116'683 Sätzen | kleiner |

Bei rund 72'000 Zeilen liegt die Fact Table voraussichtlich in einer einzigen Micro-Partition. Beide Fassungen lesen sie ganz; der Unterschied zeigt sich in der Zahl der TableScans und in den Bytes, nicht in den Partitions. Erst wenn die Tabelle über viele Micro-Partitions verteilt ist, etwa mit Millionen Zeilen über mehrere Jahre in der Reihenfolge der Ladung, kann B mit dem Filter auf `f.datum_sid` die meisten Partitions überspringen. A liest dann weiterhin die ganze Tabelle.

`ALTER SESSION SET USE_CACHED_RESULT = FALSE` verhindert, dass eine wiederholte Query aus dem Result Cache kommt. Lokal in DuckDB gibt es kein Query Profile; `EXPLAIN` vor der Query zeigt den Plan.

### Typische Denkfehler

- Gleiche Zeilenzahl für gleiches Ergebnis halten. Die Gegenprobe vergleicht Werte in beide Richtungen.
- `SELECT *` für das Hauptproblem halten. In Column Stores kostet erst `SELECT *` im Ergebnis, nicht in einer CTE, aus der nur einzelne Spalten weiterverwendet werden.
- Aus der kleinen Tabelle schliessen, dass die Fassung keine Rolle spielt. Der Bericht läuft jede Nacht auf einer wachsenden Tabelle.

</details>
