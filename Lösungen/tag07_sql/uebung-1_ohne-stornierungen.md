# Ohne Stornierungen

Aufgabe: [tag07_sql/uebung-1_ohne-stornierungen.sql](../../tag07_sql/uebung-1_ohne-stornierungen.sql)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Bei 25 Bestellungen fehlt der Status. Welchen Wert hat `NULL <> 'storniert'`: wahr, falsch oder etwas Drittes? Und was macht `CASE WHEN` mit diesem Wert?

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Ein Vergleich mit NULL ergibt UNKNOWN, und `NOT UNKNOWN` bleibt UNKNOWN. `CASE WHEN`, `WHERE` und `HAVING` behandeln UNKNOWN wie falsch. `IS DISTINCT FROM` vergleicht NULL wie einen gewöhnlichen Wert und liefert nur wahr oder falsch.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-SQL: [uebung-1_ohne-stornierungen_loesung.sql](uebung-1_ohne-stornierungen_loesung.sql)

### Ergebnis

| Spalte | Wert | Warum |
|---|---:|---|
| all_orders | 58'110 | jede Zeile |
| with_status | 58'085 | `COUNT(status)` lässt die 25 NULL-Werte aus |
| not_equal | 49'428 | 58'085 mit Status minus 8'657 stornierte; für NULL ist die Bedingung UNKNOWN |
| distinct_from | 49'453 | die 25 Bestellungen ohne Status zählen mit |
| negated_equal | 49'428 | `NOT (NULL = 'storniert')` ist ebenfalls UNKNOWN |

Beim Umsatz ergeben sich mit `IS DISTINCT FROM` 4'299'423.38 CHF und mit `<>` 4'297'460.03 CHF. Die Differenz von 1'963.35 CHF ist genau der Umsatz der 25 Bestellungen ohne Status.

Antwort an das Controlling: 49'453 nicht stornierte Bestellungen mit 4'299'423.38 CHF Umsatz, darin 25 Bestellungen ohne Status mit 1'963.35 CHF.

### Begründung

Die 25 Bestellungen ohne Status haben 31 Positionen. Deren Status lautet bei 8 Bestellungen «abgeschlossen», bei 7 «offen», bei 5 «retourniert» und bei 4 «versandt». Nur bei einer Bestellung, B0121257 vom 9.2.2025 mit einer Position zu 119.50 CHF, steht auf der Position «storniert».

Die Bestellungen ohne Status zählen deshalb zu «nicht storniert»: Keine ist als storniert erfasst, und bei 24 der 25 sagen die Positionen etwas anderes als «storniert». Die Bedingung lautet `status IS DISTINCT FROM 'storniert'`, und die Antwort nennt die 25 Bestellungen ausdrücklich. B0121257 geht als Rückfrage an die Datenlieferung. Wer die 25 ausschliesst, schreibt das ebenso ausdrücklich dazu. Falsch ist nur, sie ohne Vermerk zu verlieren.

Die Query mit `<>` ist syntaktisch korrekt und liefert ein Ergebnis, beantwortet aber eine andere Frage. In Teil 2 heisst das ein logischer Fehler.

### Typische Denkfehler

- `<>` gilt als Gegenteil von `=`. Bei NULL sind beide UNKNOWN, die Zeile fällt aus beiden Mengen.
- `NOT (status = 'storniert')` als vermeintliche Abhilfe: Die Negation von UNKNOWN bleibt UNKNOWN.
- `COUNT(status)` und `COUNT(*)` gelten als gleichwertig.

</details>
