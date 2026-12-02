# Bestellte Artikel

Aufgabe: [tag07_sql/uebung-1_bestellte-artikel.sql](../../tag07_sql/uebung-1_bestellte-artikel.sql)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Gehen Sie in der Zeilenbilanz vom INNER JOIN aus: Welche Zeilen kommen bei einem LEFT JOIN hinzu, welche bei einem FULL OUTER JOIN? Und wie oft erscheint ein Bestellkopf nach dem Join mit seinen Positionen?

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

`anzahl_artikel` steht einmal je Bestellung. Nach dem Join steht der Wert in jeder Positionszeile dieser Bestellung. Eine Bestellung mit drei Positionen und `anzahl_artikel = 3` trägt deshalb 9 zur Summe bei. Die Lösung prüft das mit `SUM(anzahl_artikel * Positionen)`.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-SQL: [uebung-1_bestellte-artikel_loesung.sql](uebung-1_bestellte-artikel_loesung.sql)

### Ergebnis

| Join | Zeilen | Herleitung |
|---|---:|---|
| INNER JOIN | 84'169 | Positionen mit passender Bestellung |
| LEFT JOIN, Bestellungen links | 84'177 | 84'169 plus 8 Bestellungen ohne Position |
| LEFT JOIN, Positionen links | 84'310 | 84'169 plus 141 Positionen ohne Bestellung |
| FULL OUTER JOIN | 84'318 | 84'169 plus 8 plus 141 |

Die Zahl des Kollegen ist keine Stückzahl. Antwort an den Einkauf: 2025 wurden 71'627 Stück in 71'633 Positionen nicht stornierter Bestellungen bestellt.

### Begründung

Vor dem Join ergibt `SUM(anzahl_artikel)` 84'186, danach 159'446. Der Join wiederholt jeden Bestellkopf so oft, wie die Bestellung Positionen hat: Die Spalte gehört zum Grain «Bestellung», die Zeilen nach dem Join haben den Grain «Position» (Fan-out). `SUM(anzahl_artikel * Positionen)` ergibt ebenfalls 159'446.

Für die Lagerkapazität zählen bestellte Stück, also `SUM(menge)` der Positionen. Ausgeschlossen werden die 141 Positionen ohne Bestellung und die Positionen stornierter Bestellungen.

| Umfang | Positionen | Stück |
|---|---:|---:|
| alle Positionen | 84'310 | 84'304 |
| mit Bestellung | 84'169 | 84'163 |
| mit Bestellung, nicht storniert | 71'633 | 71'627 |

Jede Position hat die Menge 1, ausser 6 Positionen mit Menge 0. Bestellungen ohne Status zählen hier mit (siehe Aufgabe «Ohne Stornierungen»); ob das für den Einkauf richtig ist, klärt man mit ihm ab.

124 der 141 Positionen ohne Bestellung stammen aus `bestellposition_2025-02-12.csv`, die übrigen 17 einzeln von anderen Tagen. Nach Ursache: Bei 123 Positionen fehlt der Kopf, weil die Bestelldatei vom 12.2. leer ist. 18 Positionen, eine davon aus der Datei vom 12.2., tragen Nummern der Form B99…, zu denen es keine Bestellung gibt. Ohne Bestellkopf fehlen Datum, Kunde und Status. Diese Positionen gehören als Meldung an die Datenlieferung, nicht in die Zählung.

Die Query des Kollegen läuft und liefert eine Zahl, misst aber etwas anderes als gefragt, in Teil 2 ein logischer Fehler. Aufgedeckt wird er durch den Vergleich der Summe vor und nach dem Join.

### Typische Denkfehler

- Eine Spalte des Bestellkopfs nach dem Join mit den Positionen summieren.
- Die Zahl der Positionen als Zahl der Stück melden. Im Datenbestand liegen beide nah beieinander, weil fast jede Position die Menge 1 hat; gemeint ist trotzdem etwas anderes.
- Den INNER JOIN für neutral halten: Er verliert 141 Positionen und 8 Bestellungen, ohne dass es jemand merkt.

</details>
