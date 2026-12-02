# Grain der Fact Table

Aufgabe: [tag07_sql/uebung-3_grain-der-fact-table.sql](../../tag07_sql/uebung-3_grain-der-fact-table.sql)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Ein Grain ist eine Behauptung: «Jede Kombination kommt höchstens einmal vor.» Die Behauptung gilt erst, wenn die Zahl der Zeilen gleich der Zahl der verschiedenen Kombinationen ist. Prüfen Sie ausserdem, ob sich aus dem Grain alle drei Kennzahlen bestimmen lassen.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Additiv heisst: Die Summe über jede Dimension ergibt Sinn. Ein Einzelpreis lässt sich nicht summieren, eine Spalte des Bestellkopfs wiederholt sich auf jeder Position. Für die Zahl der Bestellungen braucht die Fact Table ein Merkmal, das die Bestellung erkennt.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-SQL: [uebung-3_grain-der-fact-table_loesung.sql](uebung-3_grain-der-fact-table_loesung.sql)

### Schritt 1: Entwurf in vier Schritten

- Geschäftsprozess: Bestellungen im Webshop.
- Grain: eine Zeile je Position einer nicht stornierten Bestellung.
- Dimensionen: Datum, Kunde, Artikel. Dazu `bestell_id` als Degenerate Dimension, also ein Merkmal ohne eigene Dimension Table, und `kanal` als Text.
- Kennzahlen: `menge` und `umsatz`, beide additiv. `einzelpreis` ist nicht additiv; ein Durchschnittspreis entsteht als `SUM(umsatz) / SUM(menge)`. `anzahl_artikel` gehört zum Bestellkopf und würde sich auf jeder Position wiederholen.

### Schritt 2: Grain nachweisen

71'633 Positionen, aber nur 71'632 Kombinationen aus Tag, Kunde und Artikel. Der vorgeschlagene Grain ist nicht eindeutig.

### Schritt 3: Die Abweichung

Bestellung B0011820 vom 20.5.2025 (Kunde K009476) enthält den Artikel A21845 in Position 1 und Position 2. Das ist zulässig: Ein Shop darf denselben Artikel zweimal in eine Bestellung aufnehmen.

### Schritt 4: Bestellungen zählen

In 68 Fällen hat ein Kunde am selben Tag mehr als eine nicht stornierte Bestellung aufgegeben. Bei einem Grain aus Tag, Kunde und Artikel sind diese Bestellungen nicht mehr unterscheidbar; die Zahl der Bestellungen lässt sich nicht bestimmen. Mit dem Grain «Position» und `bestell_id` in der Fact Table ergibt `COUNT(DISTINCT bestell_id)` 49'446.

Entscheidung: eine Zeile je Position einer nicht stornierten Bestellung, 71'633 Zeilen. Wer auf Tag, Kunde und Artikel verdichten will, summiert `menge` und `umsatz`, ergänzt eine Kennzahl `positionen` (COUNT) und verliert die Zahl der Bestellungen, die der Verkauf ausdrücklich verlangt.

### Schritt 5: Der Status

31 Positionen tragen einen anderen Status als ihre Bestellung; alle gehören zu den 25 Bestellungen ohne Status. Derselbe Sachverhalt steht an zwei Stellen und läuft auseinander: eine Änderungsanomalie, wie sie die Normalisierung vermeiden will. Der Status gehört zur Bestellung. Die Fact Table filtert beim Laden auf nicht stornierte Bestellungen und führt den Status nicht als Spalte. Wer ihn für Auswertungen braucht, nimmt ihn als Merkmal der Bestellung auf, nicht aus der Position.

### Typische Denkfehler

- Den Grain aus der Anforderung übernehmen, ohne ihn mit einer Zählung zu prüfen.
- `einzelpreis` als Kennzahl summieren.
- `anzahl_artikel` auf den Positionen führen; jede Summe darüber ist ein Fan-out.

</details>
