# Ohne Stornierungen

Aufgabe: [tag07_sql/uebung-1_ohne-stornierungen.sql](../../tag07_sql/uebung-1_ohne-stornierungen.sql)

<details>
<summary><strong>Tipp 1</strong></summary>

Bei 25 Bestellungen fehlt der Status. Welchen Wert hat `NULL <> 'storniert'`: wahr, falsch oder etwas Drittes? Und was macht `CASE WHEN` mit diesem Wert?

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Ein Vergleich mit NULL ergibt UNKNOWN, und `NOT UNKNOWN` bleibt UNKNOWN. `CASE WHEN`, `WHERE` und `HAVING` behandeln UNKNOWN wie falsch. `IS DISTINCT FROM` vergleicht NULL wie einen gewöhnlichen Wert und liefert nur wahr oder falsch.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-SQL: [uebung-1_ohne-stornierungen_loesung.sql](uebung-1_ohne-stornierungen_loesung.sql)

2025 wurden 49'453 Bestellungen nicht storniert, mit 4'299'423.38 CHF Umsatz. Darin enthalten sind 25 Bestellungen ohne Status mit 1'963.35 CHF, und das steht so auch in der Antwort an das Controlling. Die Bedingung lautet `status IS DISTINCT FROM 'storniert'`.

### Fünf Zählungen (Schritt 1)

| Spalte | Wert | Herleitung |
|---|---:|---|
| all_orders | 58'110 | jede Zeile |
| with_status | 58'085 | `COUNT(status)` lässt die 25 NULL-Werte aus |
| not_equal | 49'428 | 58'085 mit Status minus 8'657 stornierte |
| distinct_from | 49'453 | die 25 Bestellungen ohne Status zählen mit |
| negated_equal | 49'428 | `NOT (NULL = 'storniert')` ist ebenfalls UNKNOWN |

Bei NULL sind `=` und `<>` beide UNKNOWN. Eine Bestellung ohne Status fehlt deshalb in der Menge «storniert» und in der Menge «nicht storniert».

### Umsatz (Schritt 2)

Mit `IS DISTINCT FROM` ergeben sich 4'299'423.38 CHF, mit `<>` 4'297'460.03 CHF. Die Differenz von 1'963.35 CHF ist der Umsatz der 25 Bestellungen ohne Status.

### Bestellungen ohne Status (Schritte 3 und 4)

Die 25 Bestellungen haben 31 Positionen. Deren Status lautet bei 8 Bestellungen «abgeschlossen», bei 7 «offen», bei 5 «retourniert», bei 4 «versandt» und bei einer «storniert». Diese eine ist B0121257 vom 9.2.2025 mit einer Position zu 119.50 CHF.

Keine der 25 ist als storniert erfasst, und bei 24 sprechen auch die Positionen dagegen. Sie zählen deshalb mit; B0121257 geht als Rückfrage an das Team, das die Bestelldaten liefert. Vertretbar ist auch, die 25 auszuschliessen, wenn die Antwort das vermerkt. Mit `<>` fallen sie weg, ohne dass es jemand erfährt. In Teil 2 heisst das ein logischer Fehler.

</details>
