# Grain der Fact Table

Aufgabe: [tag07_sql/uebung-3_grain-der-fact-table.sql](../../tag07_sql/uebung-3_grain-der-fact-table.sql)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Ein Grain ist eine Behauptung: «Jede Kombination kommt höchstens einmal vor.» Sie gilt erst, wenn die Zahl der Zeilen gleich der Zahl der verschiedenen Kombinationen ist. Prüfen Sie ausserdem, ob sich mit dem Grain alle drei Kennzahlen bestimmen lassen.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Additiv heisst: Die Summe über jede Dimension ergibt Sinn. Einen Einzelpreis kann man nicht summieren, und eine Spalte des Bestellkopfs wiederholt sich auf jeder Position. Um Bestellungen zu zählen, braucht die Fact Table ein Merkmal, das die Bestellung erkennt.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-SQL: [uebung-3_grain-der-fact-table_loesung.sql](uebung-3_grain-der-fact-table_loesung.sql)

### Ergebnis

- Geschäftsprozess: Bestellungen im Webshop.
- Grain: eine Zeile je Position einer nicht stornierten Bestellung, 71'633 Zeilen.
- Dimensionen: Datum, Kunde und Artikel. Dazu `bestell_id` als Degenerate Dimension, also ein Merkmal ohne eigene Dimension Table, und `kanal` als Text.
- Kennzahlen: `menge` und `umsatz`, beide additiv. `einzelpreis` ist nicht additiv; ein Durchschnittspreis entsteht als `SUM(umsatz) / SUM(menge)`. `anzahl_artikel` gehört zum Bestellkopf und würde sich auf jeder Position wiederholen.

Der Status gehört zur Bestellung. Die Fact Table lädt nur nicht stornierte Bestellungen und führt den Status nicht als Spalte.

### Begründung

Es gibt 71'633 Positionen, aber nur 71'632 Kombinationen aus Tag, Kunde und Artikel. Der vorgeschlagene Grain ist also nicht eindeutig. Die Abweichung ist Bestellung B0011820 vom 20.5.2025 (Kunde K009476): Sie enthält den Artikel A21845 in Position 1 und in Position 2. Das ist zulässig, ein Shop darf denselben Artikel zweimal in eine Bestellung aufnehmen.

Schwerer wiegt die Zahl der Bestellungen. In 68 Fällen hat ein Kunde am selben Tag mehr als eine nicht stornierte Bestellung aufgegeben. Bei einem Grain aus Tag, Kunde und Artikel lassen sich diese Bestellungen nicht mehr unterscheiden, die Zahl der Bestellungen ist nicht mehr bestimmbar. Mit dem Grain «Position» und `bestell_id` in der Fact Table ergibt `COUNT(DISTINCT bestell_id)` 49'446. Wer auf Tag, Kunde und Artikel verdichten will, summiert `menge` und `umsatz`, ergänzt eine Kennzahl `positionen` und verliert die Zahl der Bestellungen, die der Verkauf ausdrücklich sehen will.

31 Positionen haben einen anderen Status als ihre Bestellung; alle gehören zu den 25 Bestellungen ohne Status. Derselbe Sachverhalt steht an zwei Stellen und läuft auseinander, eine Änderungsanomalie, wie sie die Normalisierung vermeiden will. Wer den Status für Auswertungen braucht, nimmt ihn als Merkmal der Bestellung auf, nicht aus der Position.

### Typische Denkfehler

- Den Grain aus der Anforderung übernehmen, ohne ihn mit einer Zählung zu prüfen.
- `einzelpreis` als Kennzahl summieren.
- `anzahl_artikel` auf den Positionen führen; jede Summe darüber ist ein Fan-out.

</details>
