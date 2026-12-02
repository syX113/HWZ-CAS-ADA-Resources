# Dashboard vorberechnen

| Format | Richtzeit | Sozialform |
|---|---|---|
| Schätzung und Plausibilisierung | 15 Minuten (10 zu zweit, 5 Auswertung) | zu zweit |

## Ausgangslage

Das Dashboard «Monatskennzahlen 2025» rechnet bei jedem Aufruf neu im Cloud Data
Warehouse. Abgerechnet wird nach Rechenzeit, ein Result Cache ist nicht
eingeschaltet. Der Leiter Finanzen fragt, ob sich eine nächtliche Vorberechnung
lohnt. Eine Kollegin hat die vorberechnete Monatstabelle bereits gebaut und
unten eine Jahreszeile angefügt.

## Material

### Angaben

- 45 Aufrufe je Arbeitstag, 21 Arbeitstage im Monat.
- Eine Berechnung dauert 30 Sekunden.
- Bestellungen gehen an allen Tagen ein. Die Vorberechnung liefe deshalb jede
  Nacht, 30 Nächte im Monat.

### Vorberechnete Monatstabelle

Bestellungen ohne stornierte, Umsatz = Menge × Einzelpreis der Positionen.

| Monat | Umsatz CHF | Bestellungen | verschiedene Kunden | Ø Bestellwert CHF |
|---|---:|---:|---:|---:|
| Januar | 238'499.51 | 2'822 | 2'773 | 84.51 |
| Februar | 223'031.47 | 2'586 | 2'549 | 86.25 |
| März | 277'673.41 | 3'158 | 3'102 | 87.93 |
| April | 267'887.86 | 3'215 | 3'144 | 83.32 |
| Mai | 289'718.90 | 3'390 | 3'309 | 85.46 |
| Juni | 308'897.70 | 3'633 | 3'522 | 85.03 |
| Juli | 356'169.55 | 4'035 | 3'921 | 88.27 |
| August | 372'726.39 | 4'197 | 4'074 | 88.81 |
| September | 411'079.66 | 4'565 | 4'431 | 90.05 |
| Oktober | 464'444.43 | 5'119 | 4'926 | 90.73 |
| November | 489'942.67 | 5'819 | 5'505 | 84.20 |
| Dezember | 599'351.83 | 6'914 | 6'398 | 86.69 |
| Jahr | 4'299'423.38 | 49'453 | 47'654 | 86.77 |

Die Jahreszeile hat die Kollegin aus den Monatszeilen gebildet: Umsatz,
Bestellungen und verschiedene Kunden als Summe, den Ø Bestellwert als Mittel der
zwölf Monatswerte.

## Aufgabe

1. Berechnen Sie die Rechenzeit je Monat: bei Berechnung je Aufruf und bei
   nächtlicher Vorberechnung. Um welchen Faktor unterscheiden sich die beiden?
2. Prüfen Sie die Jahreszeile. Welche der vier Jahreswerte darf man aus den
   Monatszeilen bilden, welche nicht? Wie kommt man zum richtigen Wert?
3. Nennen Sie eine Bedingung, unter der die Vorberechnung keinen Vorteil bringt.

Zusatzfrage, falls Zeit bleibt: Die Kollegin will die Vorberechnung als Stored
Procedure in der Prozedursprache des Warehouse-Anbieters schreiben. Welche
Bindung entsteht, und wie bleibt sie klein?

## Ergebnis

Zwei Rechenzeiten und der Faktor, ein Urteil zu jedem Jahreswert, eine
Bedingung.

> [!TIP]
> Tipps und Lösung: [Lösungen/tag03_computing_cloud/uebung-2_dashboard-vorberechnen.md](../Lösungen/tag03_computing_cloud/uebung-2_dashboard-vorberechnen.md)
