# Fehlersuche: Preisänderungen 2025

Aufgabe: [tag05_python/uebung-2_fehlersuche-preishistorie.ipynb](../../tag05_python/uebung-2_fehlersuche-preishistorie.ipynb)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Zählen Sie die Zeilen vor und nach jeder Zeile der Funktion. Die Zeile, nach der es mehr sind als vorher, ist die Stelle. Schauen Sie danach nach, wie viele Sätze die Preishistorie für einen Artikel hat.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Ein Verbinden hält die Zeilenzahl der linken Tabelle nur, wenn die rechte Tabelle je Key höchstens eine Zeile hat. `validate="m:1"` prüft genau das und bricht sonst ab. Für die Wahl zwischen `prices_a` und `prices_b`: Welchen Preisstand will das Pricing-Team, und welchen Satz behält `drop_duplicates` ohne vorheriges Sortieren?

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Vorhersage

`report` muss 71'633 Zeilen haben, gleich viele wie `valid`, und der bezahlte Umsatz muss 4'299'423.38 bleiben. Eine Spalte anfügen darf weder Zeilen erzeugen noch Beträge verändern.

### Zeile

`report = valid.merge(prices, on="artikel_id", how="left")`. Vorher 71'633 Zeilen, nachher 121'521. Alle folgenden Zeilen rechnen mit der vergrösserten Tabelle.

### Ursache

Die Preishistorie hat je Artikel bis zu drei Sätze, nur mit Beginn (`gueltig_ab`) und ohne Ende. Das Verbinden über `artikel_id` hängt an jede Position alle Sätze ihres Artikels; eine Position mit A08255 erscheint dreimal. Rechnung: 32'291 Positionen mit einem Satz, 28'796 mit zwei, 10'546 mit drei ergeben 32'291 + 2 × 28'796 + 3 × 10'546 = 121'521.

### Behebung

`prices_b`: Sie behält je Artikel den Satz mit dem spätesten `gueltig_ab`, also den Listenpreis vom Jahresende, nach dem gefragt ist. `prices_a` verhindert den Fan-out ebenso, behält aber den ersten Satz je Artikel in der Reihenfolge der Datei; welcher das ist, bestimmt die Datei, nicht die Frage. Hier ist es der Preisstand vom 1.1.2025, also der falsche Zeitbezug. Mit `validate="m:1"` bricht die ursprüngliche Fassung mit `MergeError` ab: «Merge keys are not unique in right dataset». Ein lauter Abbruch ist besser als eine stille, falsche Zahl.

### Antwort an das Pricing-Team

«Zu den Listenpreisen vom Jahresende hätten die Positionen 2025 4'347'937.61 CHF gekostet, 48'514.23 CHF oder 1.1 % mehr als bezahlt (4'299'423.38 CHF).»

### Nebenbefund

Mit `prices_a` ist der Umsatz zu Listenpreisen genau gleich dem bezahlten. Die Einzelpreise der Positionen entsprechen durchwegs dem Preisstand vom 1.1.2025; die Preisänderungen des Jahres sind in den Bestellungen nicht zu sehen. Das ist eine Frage an die Fachabteilung, kein Rechenfehler.

### Typische Denkfehler

- Den bezahlten Umsatz einfach aus `valid` nehmen: Die erste Zahl stimmt dann, der Umsatz zu Listenpreisen bleibt aufgebläht.
- Die Summe durch die mittlere Zahl der Preissätze teilen. Das korrigiert den Betrag nur ungefähr und verschleiert die Ursache.
- `report.drop_duplicates()` nach dem Verbinden: Die Kopien unterscheiden sich in `gueltig_ab` und `listenpreis`, es fällt nichts weg.

Ausblick: Den Preis, der zum Bestellzeitpunkt galt, liefert eine stichtagsgenaue Zuordnung mit `gueltig_ab <= bestelldatum < gueltig_bis`. Sie folgt an Tag 6 und Tag 7.

Lösungs-Notebook: [uebung-2_fehlersuche-preishistorie_loesung.ipynb](uebung-2_fehlersuche-preishistorie_loesung.ipynb)

</details>
