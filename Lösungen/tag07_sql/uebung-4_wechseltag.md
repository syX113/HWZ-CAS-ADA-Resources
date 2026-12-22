# Mehr Zeilen als Positionen

Aufgabe: [tag07_sql/uebung-4_wechseltag.sql](../../tag07_sql/uebung-4_wechseltag.sql)

<details>
<summary><strong>Tipp 1</strong></summary>

Vergleichen Sie die Lade-Query des Kollegen Zeile für Zeile mit der Lade-Query aus «Die Fact Table laden». Was bedeutet `x BETWEEN a AND b` ausgeschrieben, und welcher Tag gehört bei `gueltig_bis = gueltig_ab der Nachfolgerin` zu beiden Versionen?

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

`BETWEEN` schliesst beide Grenzen ein: `x >= a AND x <= b`. Gesucht sind in Schritt 2 Positionen mit mehr als einer Zeile, also `HAVING COUNT(*) > 1`. Getrennt zählen: `customer_versions > 1` oder `article_versions > 1`.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-SQL: [uebung-4_wechseltag_loesung.sql](uebung-4_wechseltag_loesung.sql)

Doppelt erscheinen 212 Positionen, deren Bestelltag genau auf einen Wechseltag fällt. Fehlerhaft sind die beiden Zeitraumvergleiche:

```sql
AND b.bestelltag BETWEEN k.gueltig_ab AND k.gueltig_bis
AND b.bestelltag BETWEEN a.gueltig_ab AND a.gueltig_bis
```

### Warum gerade diese Positionen (Schritt 1)

Am Wechseltag endet die alte Version, und die neue beginnt. `BETWEEN` schliesst beide Grenzen ein und trifft deshalb beide Versionen. Bei DIM_KUNDE sind die Wechseltage die Tage der Abzüge, an denen Kunden das Segment wechselten, also der 15.7. und der 15.11.2025. Bei DIM_ARTIKEL sind es die Tage, an denen ein Preis wechselte.

### Betroffene Positionen (Schritte 2 und 3)

| Ursache | Positionen | zusätzlicher Umsatz (CHF) |
|---|---:|---:|
| über DIM_KUNDE | 77 | 5'855.59 |
| über DIM_ARTIKEL | 135 | 7'947.72 |
| über beide | 0 | 0.00 |
| zusammen | 212 | 13'803.31 |

Die 77 Positionen gehören zu 23 Bestellungen vom 15.7.2025 und 31 vom 15.11.2025. Jede der 212 Positionen erzeugt genau eine Zeile zu viel. 71'633 plus 212 ergibt 71'845 Zeilen, 4'299'423.38 plus 13'803.31 ergibt 4'313'226.69 CHF, und damit sind die Werte der nächtlichen Kontrolle erklärt.

### Korrektur (Schritt 3)

```sql
AND b.bestelltag >= k.gueltig_ab AND b.bestelltag < k.gueltig_bis
AND b.bestelltag >= a.gueltig_ab AND b.bestelltag < a.gueltig_bis
```

Der Wechseltag gehört jetzt der neuen Version, und es sind wieder 71'633 Zeilen mit 4'299'423.38 CHF.

An der Dimension ist nichts zu ändern. Würde man `gueltig_bis` um einen Tag verkürzen, damit `BETWEEN` passt, käme eine zweite Konvention in die Tabelle, die jede weitere Query kennen müsste. Auch `SELECT DISTINCT` hilft nicht: Die doppelten Zeilen unterscheiden sich im Surrogate Key, und welche Version stimmt, bliebe offen.

In der Einteilung von Teil 2 ist das ein logischer Fehler. Die Query läuft und liefert plausible Zahlen; aufgefallen ist sie nur, weil die Kontrolle Zeilen mit Positionen vergleicht.

</details>
