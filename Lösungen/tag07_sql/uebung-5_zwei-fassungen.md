# Zwei Fassungen, ein Ergebnis

Aufgabe: [tag07_sql/uebung-5_zwei-fassungen.sql](../../tag07_sql/uebung-5_zwei-fassungen.sql)

<details>
<summary><strong>Tipp 1</strong></summary>

Für den Join mit DIM_KUNDE zählt nur eine Frage: Wie viele Zeilen in DIM_KUNDE passen zu einer `kunde_sid` der Fact Table, keine, eine oder mehrere? Für die Gegenprobe: Was ergibt `NULL = NULL`?

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

`IS NOT DISTINCT FROM` behandelt zwei NULL als gleich. Für die Hebel: Ein Filter kann Partitions nur ausschliessen, wenn er auf einer Spalte der gelesenen Tabelle liegt. Zählen Sie je Fassung die Joins und die Zeilen, die in den ersten Join gehen.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-SQL: [uebung-5_zwei-fassungen_loesung.sql](uebung-5_zwei-fassungen_loesung.sql)

Beide Fassungen liefern dieselben 27 Kategorien für März 2025, zusammen 277'673.41 CHF; zuoberst steht Outerwear & Coats mit 35'842.36 CHF. Fassung B liest weniger und gehört in den nächtlichen Lauf.

### Der Join mit DIM_KUNDE (Schritt 1)

Er ändert das Ergebnis nicht. `kunde_sid` ist der Surrogate Key, zu jeder Zeile der Fact Table passt deshalb genau ein Satz. Das gilt auch für Zeilen ohne bekannten Kunden, weil sie auf den Unknown Member -1 zeigen. Stünde dort NULL, fielen im März 2 Zeilen weg.

### Gegenprobe (Schritt 2)

Die Bedingung lautet in beiden Subqueries `y.kategorie IS NOT DISTINCT FROM x.kategorie`, das Ergebnis ist 27, 27, 0 und 0. Mit `=` meldet die Gegenprobe je eine Abweichung, nämlich die Gruppe ohne Kategorie (im März 276.55 CHF). Die Zeile steht zwar in beiden Ergebnissen, aber `NULL = NULL` ist nicht wahr. Die gleiche Zeilenzahl allein sagt noch nichts, verglichen werden müssen die Werte.

### Vier Hebel (Schritt 3)

| Hebel | Fassung A | Fassung B |
|---|---|---|
| gelesene Spalten | nur scheinbar verletzt: `SELECT *` steht in einer CTE, gelesen werden nur die weiterverwendeten Spalten | eingehalten |
| gelesene Partitions | verletzt: Der Filter liegt auf `d.datum` in DIM_DATUM | eingehalten: Filter auf `f.datum_sid` |
| Zeilen in Joins | verletzt: 71'633 Zeilen gehen in den ersten Join, erst danach sind es 4'610 | eingehalten: nach Filter und Verdichtung 4'265 Zeilen, eine je Artikelversion |
| Zahl der Joins | verletzt: DIM_KUNDE liefert keine Spalte, DIM_DATUM ist vermeidbar | ein Join |

B setzt voraus, dass `datum_sid` die Form JJJJMMTT hat. In DIM_DATUM ist das eine gewollte Ausnahme. Bei einem Key aus einer Sequence ginge nur der Weg über die Dimension.

### Query Profile (Schritt 4)

Zu erwarten sind bei A vier TableScans, bei B zwei. Auch bei den Bytes liegt A höher, vor allem wegen DIM_KUNDE mit 116'683 Sätzen. An den Partitions zeigt sich dagegen kaum ein Unterschied: Mit rund 72'000 Zeilen liegt die Fact Table voraussichtlich in einer einzigen Micro-Partition, und beide Fassungen lesen sie ganz.

Das ändert sich, wenn die Tabelle über viele Micro-Partitions verteilt ist, etwa mit Millionen Zeilen über mehrere Jahre in der Reihenfolge der Ladung. Dann überspringt B mit dem Filter auf `f.datum_sid` die meisten davon. Bei A ist das nicht gesichert; ob Snowflake zur Laufzeit über den Join einen Teil ausgleicht, zeigt erst das Profil. Für einen Bericht, der jede Nacht auf einer wachsenden Tabelle läuft, ist das der wichtigere Grund für B.

`ALTER SESSION SET USE_CACHED_RESULT = FALSE` verhindert, dass eine wiederholte Query aus dem Result Cache kommt. Lokal in DuckDB gibt es kein Query Profile; `EXPLAIN` vor der Query zeigt den Plan.

</details>
