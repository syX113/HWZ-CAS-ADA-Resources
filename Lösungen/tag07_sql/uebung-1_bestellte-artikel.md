# Bestellte Artikel

Aufgabe: [tag07_sql/uebung-1_bestellte-artikel.sql](../../tag07_sql/uebung-1_bestellte-artikel.sql)

<details>
<summary><strong>Tipp 1</strong></summary>

Gehen Sie in der Zeilenbilanz vom INNER JOIN aus: Welche Zeilen kommen bei einem LEFT JOIN hinzu, welche bei einem FULL OUTER JOIN? Und wie oft erscheint ein Bestellkopf nach dem Join mit seinen Positionen?

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

`anzahl_artikel` steht einmal je Bestellung. Nach dem Join steht der Wert in jeder Positionszeile dieser Bestellung. Eine Bestellung mit drei Positionen und `anzahl_artikel = 3` trägt deshalb 9 zur Summe bei.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-SQL: [uebung-1_bestellte-artikel_loesung.sql](uebung-1_bestellte-artikel_loesung.sql)

Die Zahl des Kollegen ist keine Stückzahl. 2025 wurden 71'627 Stück bestellt, in 71'633 Positionen nicht stornierter Bestellungen.

### Zeilenbilanz (Schritt 1)

| Join | Zeilen | Herleitung |
|---|---:|---|
| INNER JOIN | 84'169 | Positionen mit passender Bestellung |
| LEFT JOIN, Bestellungen links | 84'177 | 84'169 plus 8 Bestellungen ohne Position |
| LEFT JOIN, Positionen links | 84'310 | 84'169 plus 141 Positionen ohne Bestellung |
| FULL OUTER JOIN | 84'318 | 84'169 plus 8 plus 141 |

Der INNER JOIN in der Query des Kollegen verliert also 8 Bestellungen und 141 Positionen, ohne es zu melden.

### Woher 159'446 kommt (Schritt 2)

Vor dem Join ergibt `SUM(anzahl_artikel)` 84'186, danach 159'446. Der Join wiederholt jeden Bestellkopf so oft, wie die Bestellung Positionen hat (Fan-out). `SUM(anzahl_artikel * Positionen)` ergibt ebenfalls 159'446. Die Query läuft und beantwortet eine andere als die gestellte Frage, in Teil 2 ein logischer Fehler; sichtbar wird er durch den Vergleich der Summe vor und nach dem Join.

### Positionen ohne Bestellung (Schritt 3)

124 der 141 Positionen stammen aus `bestellposition_2025-02-12.csv`, die übrigen 17 einzeln aus anderen Tagesdateien. Bei 123 fehlt der Kopf, weil die Bestelldatei vom 12.2. leer ist. 18 Positionen, eine davon aus der Datei vom 12.2., tragen Nummern der Form B99…, zu denen es keine Bestellung gibt. Ohne Bestellkopf fehlen Datum, Kunde und Status. Die Positionen werden gemeldet, aber nicht gezählt.

### Antwort an den Einkauf (Schritt 4)

Für die Lagerkapazität zählt `SUM(menge)`, ohne Positionen ohne Bestellung und ohne stornierte Bestellungen:

| Umfang | Positionen | Stück |
|---|---:|---:|
| alle Positionen | 84'310 | 84'304 |
| mit Bestellung | 84'169 | 84'163 |
| mit Bestellung, nicht storniert | 71'633 | 71'627 |

Jede Position hat die Menge 1, ausser 6 mit Menge 0. Deshalb liegen Stück und Positionen hier fast gleichauf; bei einem Shop mit grösseren Mengen je Position wäre das anders. Die 25 Bestellungen ohne Status zählen wie in «Ohne Stornierungen» mit. Ob das für die Lagerplanung passt, klärt man mit dem Einkauf.

</details>
