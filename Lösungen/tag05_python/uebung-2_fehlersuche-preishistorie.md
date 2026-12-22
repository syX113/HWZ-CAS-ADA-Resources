# Fehlersuche in der Preishistorie

Aufgabe: [tag05_python/uebung-2_fehlersuche-preishistorie.ipynb](../../tag05_python/uebung-2_fehlersuche-preishistorie.ipynb)

<details>
<summary><strong>Tipp 1</strong></summary>

Zählen Sie die Zeilen vor und nach jeder Zeile der Funktion. Wo werden es mehr? Schauen Sie danach nach, wie viele Sätze die Preishistorie für einen Artikel hat.

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Beim Verbinden bleibt die Zeilenzahl der linken Tabelle nur gleich, wenn die rechte Tabelle je Key höchstens eine Zeile hat. `validate="m:1"` prüft das und bricht sonst ab.

Für die Wahl zwischen `prices_a` und `prices_b`: Welchen Preisstand will das Pricing-Team? Nach dem Sortieren nach `gueltig_ab` steht je Artikel der älteste Satz zuerst und der jüngste zuletzt.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-Notebook: [uebung-2_fehlersuche-preishistorie_loesung.ipynb](uebung-2_fehlersuche-preishistorie_loesung.ipynb)

### Zeile und Ursache (Schritte 1 bis 3)

`report` müsste gleich viele Zeilen haben wie `valid`, also 71'633, und der bezahlte Umsatz müsste 4'299'423.38 bleiben. Es kommt ja nur eine Spalte dazu. Nach der Zeile

```python
report = valid.merge(prices, on="artikel_id", how="left")
```

sind es aber 121'521 Zeilen, und alles Weitere rechnet mit der vergrösserten Tabelle.

Die Preishistorie hat je Artikel bis zu drei Sätze, nur mit Beginn (`gueltig_ab`) und ohne Ende. Das Verbinden über `artikel_id` hängt an jede Position alle Sätze ihres Artikels, eine Position mit A08255 erscheint dreimal. Die Zahl lässt sich nachrechnen: 32'291 Positionen mit einem Satz, 28'796 mit zwei und 10'546 mit drei ergeben 32'291 + 2 × 28'796 + 3 × 10'546 = 121'521.

### Behebung (Schritt 4)

`prices_a` ist richtig. Die Tabelle behält je Artikel den Satz mit dem spätesten `gueltig_ab`, also den Listenpreis vom Jahresende, nach dem das Pricing-Team fragt. `prices_b` hat zwar auch nur eine Zeile je Artikel, aber den Preisstand vom 1.1.2025.

Mit `validate="m:1"` bricht die Funktion bei der ursprünglichen Tabelle `prices` mit `MergeError` ab: «Merge keys are not unique in right dataset; not a many-to-one merge». Der Fehler wäre so beim ersten Lauf aufgefallen und nicht erst beim Vergleich mit dem Controlling.

Andere Wege führen nicht zum Ziel:

- `report.drop_duplicates()` nach dem Verbinden entfernt nichts, weil sich die Kopien in `gueltig_ab` und `listenpreis` unterscheiden.
- `prices.drop_duplicates("artikel_id")` ohne Sortieren behält den ersten Satz in der Reihenfolge der Datei, hier den vom 1.1.2025.
- Den bezahlten Umsatz direkt aus `valid` zu nehmen, korrigiert nur die erste der beiden Zahlen. Der Umsatz zu Listenpreisen bleibt zu hoch.

### Antwort auf das Ticket (Schritt 5)

«Zu den Listenpreisen vom Jahresende hätten die Positionen 2025 4'347'937.61 CHF gekostet, 48'514.23 CHF oder 1.1 % mehr als bezahlt (4'299'423.38 CHF).»

Eine Rückfrage an die Fachabteilung lohnt sich: Mit `prices_b` ist der Umsatz zu Listenpreisen genau gleich dem bezahlten. Die Einzelpreise der Positionen entsprechen also durchwegs dem Preisstand vom 1.1.2025, die Preisänderungen des Jahres sind in den Bestellungen nicht zu sehen.

Den Preis, der am Bestelltag galt, liefert keine der beiden Tabellen. Dafür braucht es eine Zuordnung mit `gueltig_ab <= bestelldatum < gueltig_bis`. Sie folgt an Tag 6 und Tag 7.

</details>
