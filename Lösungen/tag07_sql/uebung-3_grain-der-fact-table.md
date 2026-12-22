# Grain der Fact Table

Aufgabe: [tag07_sql/uebung-3_grain-der-fact-table.sql](../../tag07_sql/uebung-3_grain-der-fact-table.sql)

<details>
<summary><strong>Tipp 1</strong></summary>

Ein Grain ist eine Behauptung: «Jede Kombination kommt höchstens einmal vor.» Sie gilt erst, wenn die Zahl der Zeilen gleich der Zahl der verschiedenen Kombinationen ist. Prüfen Sie ausserdem, ob sich mit dem Grain alle drei Kennzahlen bestimmen lassen.

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Additiv heisst: Die Summe über jede Dimension ergibt Sinn. Einen Einzelpreis kann man nicht summieren, und eine Spalte des Bestellkopfs wiederholt sich auf jeder Position. Um Bestellungen zu zählen, braucht die Fact Table ein Merkmal, das die Bestellung erkennt.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-SQL: [uebung-3_grain-der-fact-table_loesung.sql](uebung-3_grain-der-fact-table_loesung.sql)

Der Grain ist eine Zeile je Position einer nicht stornierten Bestellung, 71'633 Zeilen. Mit dem Vorschlag des Leiters Verkauf liesse sich die Zahl der Bestellungen nicht mehr bestimmen.

### Entwurf (Schritt 1)

- Geschäftsprozess: Bestellungen im Webshop
- Grain: eine Zeile je Position einer nicht stornierten Bestellung
- Dimensionen: Datum, Kunde und Artikel, dazu `bestell_id` als Degenerate Dimension, also ein Merkmal ohne eigene Dimension Table, und `kanal` als Text
- Kennzahlen: `menge` und `umsatz`, beide additiv

`einzelpreis` ist nicht additiv; ein Durchschnittspreis entsteht als `SUM(umsatz) / SUM(menge)`. `anzahl_artikel` gehört zum Bestellkopf und würde sich auf jeder Position wiederholen, jede Summe darüber wäre ein Fan-out.

### Der vorgeschlagene Grain (Schritte 2 und 3)

71'633 Positionen ergeben nur 71'632 Kombinationen aus Tag, Kunde und Artikel, der Vorschlag ist also nicht eindeutig. Die Abweichung ist Bestellung B0011820 vom 20.5.2025 (Kunde K009476) mit dem Artikel A21845 in Position 1 und in Position 2. Ein Shop darf denselben Artikel zweimal in eine Bestellung aufnehmen, ein Datenfehler ist das nicht.

### Zahl der Bestellungen (Schritt 4)

Schwerer wiegt, dass 68 Mal ein Kunde am selben Tag mehrere nicht stornierte Bestellungen aufgegeben hat. Bei einem Grain aus Tag, Kunde und Artikel lassen sie sich nicht mehr unterscheiden. Mit `bestell_id` in der Fact Table ergibt `COUNT(DISTINCT bestell_id)` 49'446.

Wer trotzdem auf Tag, Kunde und Artikel verdichtet, summiert `menge` und `umsatz`, ergänzt die Zahl der Positionen und verzichtet auf eine der drei Kennzahlen, die der Verkauf sehen will.

### Status (Schritt 5)

31 Positionen haben einen anderen Status als ihre Bestellung, alle gehören zu den 25 Bestellungen ohne Status. Derselbe Sachverhalt steht an zwei Stellen und läuft auseinander, eine Änderungsanomalie aus Tag 4. Der Status gehört zur Bestellung. Die Fact Table lädt nur nicht stornierte Bestellungen und braucht ihn nicht als Spalte; soll er für Auswertungen dazukommen, dann aus der Bestellung und nicht aus der Position.

</details>
