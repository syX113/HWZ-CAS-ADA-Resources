# Dashboard vorberechnen

Zu zweit, 10 Minuten, danach 5 Minuten im Plenum.

## Ausgangslage

Das Dashboard «Monatskennzahlen 2025» rechnet bei jedem Aufruf neu im Cloud Data
Warehouse. Es wird an Arbeitstagen rund 45-mal aufgerufen, und jeder Aufruf
rechnet rund 30 Sekunden. Abgerechnet wird nach Rechenzeit, ein Result Cache ist
nicht eingeschaltet. Eine Kollegin hat deshalb eine Monatstabelle gebaut, die
jede Nacht einmal vorberechnet wird. Das Dashboard liest dann nur noch diese
zwölf Zeilen und eine Jahreszeile, die sie unten angefügt hat.

Beim ersten Test fällt der Leitung Finanzen eine Zahl auf: Das Marketing zählt
für 2025 38'847 verschiedene Kundinnen und Kunden mit einer Bestellung, die
Jahreszeile zeigt 47'654. Bevor das Dashboard umgestellt wird, sollen Sie die
Tabelle prüfen.

## Unterlagen

### Vorberechnete Monatstabelle

Ohne stornierte Bestellungen. Umsatz = Menge × Einzelpreis der Positionen; der
Bestellwert ist der Umsatz einer Bestellung.

| Monat | Umsatz CHF | Bestellungen | Ø Bestellwert CHF | grösste Bestellung CHF | verschiedene Kunden |
|---|---:|---:|---:|---:|---:|
| Januar | 238'499.51 | 2'822 | 84.51 | 1'001.00 | 2'773 |
| Februar | 223'031.47 | 2'586 | 86.25 | 1'094.00 | 2'549 |
| März | 277'673.41 | 3'158 | 87.93 | 1'275.33 | 3'102 |
| April | 267'887.86 | 3'215 | 83.32 | 955.00 | 3'144 |
| Mai | 289'718.90 | 3'390 | 85.46 | 973.46 | 3'309 |
| Juni | 308'897.70 | 3'633 | 85.03 | 1'115.74 | 3'522 |
| Juli | 356'169.55 | 4'035 | 88.27 | 1'228.99 | 3'921 |
| August | 372'726.39 | 4'197 | 88.81 | 1'004.49 | 4'074 |
| September | 411'079.66 | 4'565 | 90.05 | 1'283.49 | 4'431 |
| Oktober | 464'444.43 | 5'119 | 90.73 | 1'341.49 | 4'926 |
| November | 489'942.67 | 5'819 | 84.20 | 1'054.98 | 5'505 |
| Dezember | 599'351.83 | 6'914 | 86.69 | 1'347.29 | 6'398 |
| Jahr | 4'299'423.38 | 49'453 | 86.77 | 1'347.29 | 47'654 |

So hat die Kollegin die Jahreszeile gebildet: Umsatz, Bestellungen und
verschiedene Kunden als Summe der Monatswerte, den Ø Bestellwert als Mittel der
zwölf Monatswerte und die grösste Bestellung als grössten der zwölf Monatswerte.

## Aufgabe

1. Lohnt sich die nächtliche Vorberechnung? Nennen Sie zwei Gründe dafür und
   eine Bedingung, unter der sie keinen Vorteil brächte.
2. Prüfen Sie die Jahreszeile Spalte für Spalte: Darf der Jahreswert so aus den
   Monatszeilen gebildet werden?
3. Wie kommt man bei den falschen Jahreswerten zum richtigen Wert? Reichen dafür
   die Monatszeilen?

Zusatzfrage, falls Zeit bleibt: Die Kollegin will die Vorberechnung als Stored
Procedure in der Prozedursprache des Warehouse-Anbieters schreiben. Welche
Bindung an den Anbieter entsteht, und wie bleibt sie klein?

> [!TIP]
> Tipps und Lösung: [Lösungen/tag03_computing_cloud/uebung-2_dashboard-vorberechnen.md](../Lösungen/tag03_computing_cloud/uebung-2_dashboard-vorberechnen.md)
