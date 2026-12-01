# Zwei Fassungen, ein Ergebnis

<details>
<summary>Tipp 1</summary>

Für den Verbund mit DIM_KUNDE zählt nur eine Frage: Wie viele Zeilen in DIM_KUNDE passen zu einer `kunde_sid` der Fact Table, keine, eine oder mehrere? Für die Gegenprobe: Was ergibt `NULL = NULL`?

</details>

<details>
<summary>Tipp 2</summary>

`IS NOT DISTINCT FROM` behandelt zwei NULL als gleich. Für die Hebel: Ein Filter kann Partitionen nur ausschliessen, wenn er auf einer Spalte der gelesenen Tabelle liegt. Zählen Sie je Fassung die Verbunde und die Zeilen, die in den ersten Verbund gehen.

</details>

<details>
<summary>Lösung</summary>

**Schritt 1: Vorhersage**

Beide Fassungen liefern dieselben 27 Kategorien für März 2025, zusammen 277'673.41 CHF; zuoberst steht Outerwear & Coats mit 35'842.36 CHF. Der Verbund mit DIM_KUNDE ändert nichts. `kunde_sid` ist der Surrogate Key, jede Version hat ihren eigenen; deshalb passt zu jeder Zeile der Fact Table genau eine Zeile, und nichts vervielfacht sich. Verloren geht auch nichts, weil Zeilen ohne bekannten Kunden auf den Platzhalter -1 zeigen, der in DIM_KUNDE steht. Ohne Platzhalter, mit NULL in `kunde_sid`, fielen im März 2 Zeilen weg.

**Schritt 2: Gegenprobe**

Die Lücke lautet `y.kategorie IS NOT DISTINCT FROM x.kategorie`, in der zweiten Unterabfrage umgekehrt. Ergebnis: 27, 27, 0, 0. Mit `=` meldet die Gegenprobe je eine Abweichung in beide Richtungen: die Gruppe ohne Kategorie (60 Artikel ohne Kategorie, im März 276.55 CHF). Die Zeile ist in beiden Ergebnissen vorhanden, aber `NULL = NULL` ist nicht wahr.

**Schritt 3: Die Hebel**

| Hebel | Fassung A | Fassung B |
|---|---|---|
| gelesene Spalten | nur scheinbar verletzt: `SELECT *` in der CTE, gelesen werden nur die verwendeten Spalten | eingehalten |
| gelesene Partitionen | verletzt: Der Filter liegt auf `d.datum` in DIM_DATUM, nicht auf einer Spalte der Fact Table | eingehalten: Filter auf `f.datum_sid` |
| Zeilen in Verbunden | verletzt: Alle 71'633 Zeilen der Fact Table werden gelesen und erst über den Verbund mit DIM_DATUM auf 4'610 reduziert | eingehalten: Filter vor dem Verbund, danach 4'265 Zeilen je Artikelversion |
| Zahl der Verbunde | verletzt: DIM_KUNDE liefert keine Spalte; DIM_DATUM ist vermeidbar, weil `datum_sid` lesbar ist (JJJJMMTT) | ein Verbund |

B setzt voraus, dass `datum_sid` die Form JJJJMMTT hat. Das ist eine bewusste Ausnahme in DIM_DATUM; bei einem Schlüssel aus einer Sequenz ginge nur der Weg über die Dimension.

**Schritt 4: Query Profile (nur in Snowflake)**

Die Werte selbst ablesen; erwartet wird:

| Angabe | Fassung A | Fassung B |
|---|---|---|
| TableScans | 4 (Fact Table, DIM_DATUM, DIM_KUNDE, DIM_ARTIKEL) | 2 (Fact Table, DIM_ARTIKEL) |
| Partitions scanned / total, Fact Table | alle | alle, solange die Tabelle klein ist |
| Bytes scanned | grösser, vor allem durch DIM_KUNDE mit 116'683 Sätzen | kleiner |

Bei rund 72'000 Zeilen liegt die Fact Table voraussichtlich in einer einzigen Micro-Partition. Beide Fassungen lesen sie ganz; der Unterschied zeigt sich in der Zahl der TableScans und in den Bytes, nicht in den Partitionen. Erst wenn die Tabelle über viele Micro-Partitions verteilt ist, etwa mit Millionen Zeilen über mehrere Jahre in der Reihenfolge der Ladung, kann B mit dem Filter auf `f.datum_sid` die meisten Partitionen überspringen. A liest dann weiterhin die ganze Tabelle.

`ALTER SESSION SET USE_CACHED_RESULT = FALSE` verhindert, dass eine wiederholte Abfrage aus dem Ergebnis-Cache kommt. Lokal in DuckDB gibt es kein Query Profile; `EXPLAIN` vor der Abfrage zeigt den Plan.

**Typische Denkfehler**

- Gleiche Zeilenzahl für gleiches Ergebnis halten. Die Gegenprobe vergleicht Werte in beide Richtungen.
- `SELECT *` für das Hauptproblem halten. In Spaltenspeichern kostet erst `SELECT *` im Ergebnis, nicht in einer CTE, aus der nur einzelne Spalten weiterverwendet werden.
- Aus der kleinen Tabelle schliessen, dass die Fassung keine Rolle spielt. Der Bericht läuft jede Nacht auf einer wachsenden Tabelle.

Lösungs-SQL: [uebung-5_zwei-fassungen_loesung.sql](uebung-5_zwei-fassungen_loesung.sql)

</details>
