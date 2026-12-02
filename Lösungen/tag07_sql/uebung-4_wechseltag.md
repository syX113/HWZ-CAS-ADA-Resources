# Mehr Zeilen als Positionen

Aufgabe: [tag07_sql/uebung-4_wechseltag.sql](../../tag07_sql/uebung-4_wechseltag.sql)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Vergleichen Sie die Lade-Query des Kollegen Zeile für Zeile mit der Lade-Query aus «Die Fact Table laden». Was bedeutet `x BETWEEN a AND b` ausgeschrieben, und welcher Tag gehört bei `gueltig_bis = gueltig_ab der Nachfolgerin` zu beiden Versionen?

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

`BETWEEN` schliesst beide Grenzen ein: `x >= a AND x <= b`. Gesucht sind in Schritt 2 Positionen mit mehr als einer Zeile, also `HAVING COUNT(*) > 1`. Getrennt zählen: `customer_versions > 1` oder `article_versions > 1`.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-SQL: [uebung-4_wechseltag_loesung.sql](uebung-4_wechseltag_loesung.sql)

### Ergebnis

Die beiden fehlerhaften Bedingungen:

```sql
AND b.bestelltag BETWEEN k.gueltig_ab AND k.gueltig_bis
AND b.bestelltag BETWEEN a.gueltig_ab AND a.gueltig_bis
```

| Ursache | Positionen | zusätzliche Zeilen | zusätzlicher Umsatz (CHF) |
|---|---:|---:|---:|
| über DIM_KUNDE | 77 | 77 | 5'855.59 |
| über DIM_ARTIKEL | 135 | 135 | 7'947.72 |
| über beide | 0 | 0 | 0.00 |
| zusammen | 212 | 212 | 13'803.31 |

Die Korrektur:

```sql
AND b.bestelltag >= k.gueltig_ab AND b.bestelltag < k.gueltig_bis
AND b.bestelltag >= a.gueltig_ab AND b.bestelltag < a.gueltig_bis
```

Damit gehört der Wechseltag der neuen Version. Ergebnis: 71'633 Zeilen, 4'299'423.38 CHF.

### Begründung

Doppelt erscheinen Positionen, deren Bestelltag genau auf einen Wechseltag fällt. Bei DIM_KUNDE sind das die Tage der Abzüge, an denen Kunden das Segment wechselten, also der 15.7. und der 15.11.2025. Bei DIM_ARTIKEL sind es die Tage, an denen ein Preis wechselte. An diesem Tag endet die alte Version (`gueltig_bis`), und die neue beginnt (`gueltig_ab`); `BETWEEN` trifft beide.

Bei DIM_KUNDE betrifft es 23 Bestellungen vom 15.7.2025 und 31 vom 15.11.2025. 71'633 plus 212 ergibt 71'845 Zeilen, 4'299'423.38 plus 13'803.31 ergibt 4'313'226.69 CHF. Damit sind die Werte der nächtlichen Kontrolle vollständig erklärt.

Die Query läuft und liefert plausible Zahlen. In der Einteilung von Teil 2 ist das ein logischer Fehler, und erst der Kontrollwert «Zeilen gleich Positionen» zeigt ihn.

### Typische Denkfehler

- Die Dimension für fehlerhaft halten. Die Zeiträume sind korrekt gebaut; die Join-Bedingung muss zum halboffenen Zeitraum passen.
- `gueltig_bis` um einen Tag verkürzen, damit `BETWEEN` funktioniert. Das bringt eine zweite Konvention in die Dimension, die jede weitere Query kennen muss.
- Mit `SELECT DISTINCT` die doppelten Zeilen entfernen. Die Zeilen unterscheiden sich im Surrogate Key, und welche Version richtig ist, bliebe offen.

</details>
