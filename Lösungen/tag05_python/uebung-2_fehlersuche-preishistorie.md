# Fehlersuche in der Preishistorie

Aufgabe: [tag05_python/uebung-2_fehlersuche-preishistorie.ipynb](../../tag05_python/uebung-2_fehlersuche-preishistorie.ipynb)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Zählen Sie die Zeilen vor und nach jeder Zeile der Funktion. Die Zeile, nach der es mehr sind als vorher, ist die Stelle. Schauen Sie danach nach, wie viele Sätze die Preishistorie für einen Artikel hat.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Ein Verbinden hält die Zeilenzahl der linken Tabelle nur, wenn die rechte Tabelle je Key höchstens eine Zeile hat. `validate="m:1"` prüft genau das und bricht sonst ab. Für die Wahl zwischen `prices_a` und `prices_b` hilft die Frage, welchen Preisstand das Pricing-Team will. Nach dem Sortieren nach `gueltig_ab` steht je Artikel der älteste Satz zuerst und der jüngste zuletzt.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-Notebook: [uebung-2_fehlersuche-preishistorie_loesung.ipynb](uebung-2_fehlersuche-preishistorie_loesung.ipynb)

### Ergebnis

`report` müsste 71'633 Zeilen haben, gleich viele wie `valid`, und der bezahlte Umsatz müsste 4'299'423.38 bleiben. Eine Spalte anzufügen darf weder Zeilen erzeugen noch Beträge verändern.

Die Abweichung entsteht in der Zeile `report = valid.merge(prices, on="artikel_id", how="left")`. Vorher hat die Tabelle 71'633 Zeilen, nachher 121'521. Alle folgenden Zeilen rechnen mit der vergrösserten Tabelle.

Die richtige Behebung ist `prices_a`. Mit `validate="m:1"` bricht die ursprüngliche Fassung mit `MergeError` ab: «Merge keys are not unique in right dataset».

Die Antwort auf das Ticket: «Zu den Listenpreisen vom Jahresende hätten die Positionen 2025 4'347'937.61 CHF gekostet, 48'514.23 CHF oder 1.1 % mehr als bezahlt (4'299'423.38 CHF).»

### Begründung

Die Preishistorie hat je Artikel bis zu drei Sätze, nur mit Beginn (`gueltig_ab`) und ohne Ende. Das Verbinden über `artikel_id` hängt an jede Position alle Sätze ihres Artikels, eine Position mit A08255 erscheint dreimal. Nachgerechnet: 32'291 Positionen mit einem Satz, 28'796 mit zwei und 10'546 mit drei ergeben 32'291 + 2 × 28'796 + 3 × 10'546 = 121'521.

`prices_a` behält je Artikel den Satz mit dem spätesten `gueltig_ab`, also den Listenpreis vom Jahresende, nach dem gefragt ist. `prices_b` verhindert den Fan-out ebenso, behält aber nach dem Sortieren den frühesten Satz, also den Preisstand vom 1.1.2025. Das ist der falsche Zeitbezug. Ein lauter Abbruch mit `validate="m:1"` ist besser als eine stille, falsche Zahl.

Mit `prices_b` ist der Umsatz zu Listenpreisen genau gleich dem bezahlten. Die Einzelpreise der Positionen entsprechen durchwegs dem Preisstand vom 1.1.2025, die Preisänderungen des Jahres sind in den Bestellungen nicht zu sehen. Das ist eine Frage an die Fachabteilung, kein Rechenfehler.

Den Preis, der zum Bestellzeitpunkt galt, liefert erst eine stichtagsgenaue Zuordnung mit `gueltig_ab <= bestelldatum < gueltig_bis`. Sie folgt an Tag 6 und Tag 7.

### Typische Denkfehler

- Wer den bezahlten Umsatz einfach aus `valid` nimmt, hat die erste Zahl richtig. Der Umsatz zu Listenpreisen bleibt aber aufgebläht.
- Die Summe durch die mittlere Zahl der Preissätze zu teilen, korrigiert den Betrag nur ungefähr und verdeckt die Ursache.
- `report.drop_duplicates()` nach dem Verbinden hilft nicht. Die Kopien unterscheiden sich in `gueltig_ab` und `listenpreis`, es fällt nichts weg.
- `prices.drop_duplicates("artikel_id")` ohne Sortieren behält den ersten Satz in der Reihenfolge der Datei. Welcher das ist, bestimmt die Datei, nicht die Frage. Hier wäre es zufällig der Preisstand vom 1.1.2025.

</details>
