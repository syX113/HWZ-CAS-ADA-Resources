# Bestellte Artikel

Aufgabe: [tag07_sql/uebung-1_bestellte-artikel.sql](../../tag07_sql/uebung-1_bestellte-artikel.sql)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Rechnen Sie die Zeilenbilanz vom INNER JOIN aus: Welche Zeilen kommen bei einem LEFT JOIN hinzu, welche bei einem FULL OUTER JOIN? Und wie oft erscheint ein Bestellkopf nach dem Join mit seinen Positionen?

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

`anzahl_artikel` steht einmal je Bestellung. Nach dem Join steht der Wert in jeder Positionszeile der Bestellung. Eine Bestellung mit drei Positionen und `anzahl_artikel = 3` trägt deshalb 9 zur Summe bei. Die Gegenprobe in der Lösung rechnet `SUM(anzahl_artikel * Positionen)`.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-SQL: [uebung-1_bestellte-artikel_loesung.sql](uebung-1_bestellte-artikel_loesung.sql)

### Schritt 1: Zeilenbilanz

| Join | Zeilen | Herleitung |
|---|---:|---|
| INNER JOIN | 84'169 | Positionen mit passender Bestellung |
| LEFT JOIN, Bestellungen links | 84'177 | 84'169 + 8 Bestellungen ohne Position |
| LEFT JOIN, Positionen links | 84'310 | 84'169 + 141 Positionen ohne Bestellung |
| FULL OUTER JOIN | 84'318 | 84'169 + 8 + 141 |

### Schritt 2: Fan-out

Vor dem Join ergibt `SUM(anzahl_artikel)` 84'186, danach 159'446. Der Join wiederholt jeden Bestellkopf so oft, wie die Bestellung Positionen hat. Die Spalte steht auf dem Grain «Bestellung», die Zeilen danach auf dem Grain «Position». Die Gegenprobe `SUM(anzahl_artikel * Positionen)` ergibt ebenfalls 159'446. Die Zahl des Kollegen ist also keine Artikelzahl.

### Schritt 3: Positionen ohne Bestellung

124 der 141 Positionen stammen aus `bestellposition_2025-02-12.csv`, die übrigen 17 einzeln von anderen Tagen. Nach Ursache: Bei 123 Positionen fehlt der Kopf, weil die Bestelldatei vom 12.2. leer ist. 18 Positionen, eine davon aus der Datei vom 12.2., tragen Nummern der Form B99…, zu denen es keine Bestellung gibt. Ohne Bestellkopf fehlen Datum, Kunde und Status. Die Positionen gehören als Meldung an die Datenlieferung, nicht in die Zählung.

### Schritt 4: Antwort an den Einkauf

Für die Lagerkapazität zählen bestellte Stück, also `SUM(menge)` der Positionen. Ausgeschlossen werden die 141 Positionen ohne Bestellung und die Positionen stornierter Bestellungen:

| Umfang | Positionen | Stück |
|---|---:|---:|
| alle Positionen | 84'310 | 84'304 |
| mit Bestellung | 84'169 | 84'163 |
| mit Bestellung, nicht storniert | 71'633 | 71'627 |

Antwort: 2025 wurden 71'627 Stück in 71'633 Positionen nicht stornierter Bestellungen bestellt. Jede Position hat die Menge 1, ausser 6 Positionen mit Menge 0. Ob Bestellungen ohne Status mitzählen, entscheidet der Einkauf; hier zählen sie mit (Aufgabe «Ohne Stornierungen»).

### Typische Denkfehler

- Eine Spalte des Bestellkopfs nach dem Join mit den Positionen summieren.
- Die Anzahl Positionen als Anzahl Stück ausgeben. Im Kursstand liegen beide nah beieinander, weil fast jede Position die Menge 1 hat; die Definition ist trotzdem eine andere.
- Den INNER JOIN für neutral halten: Er verliert 141 Positionen und 8 Bestellungen ohne Meldung.

Fehlerart nach Taipalus: Die Query des Kollegen läuft und liefert eine Zahl, misst aber etwas anderes als gefragt (logischer Fehler). Der entlarvende Kontrollwert ist die Summe vor und nach dem Join.

</details>
