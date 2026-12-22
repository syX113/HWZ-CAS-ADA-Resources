# Dashboard vorberechnen

Aufgabe: [tag03_computing_cloud/uebung-2_dashboard-vorberechnen.md](../../tag03_computing_cloud/uebung-2_dashboard-vorberechnen.md)

<details>
<summary><strong>Tipp 1</strong></summary>

Wie oft wird heute dieselbe Rechnung ausgeführt, und wie oft nach der
Umstellung? Zur Jahreszeile: Kann dieselbe Bestellung oder derselbe Kunde in
mehreren Monaten vorkommen?

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Summen, Anzahlen und Maxima lassen sich aus Teilergebnissen zusammensetzen
(distributiv). Ein Mittelwert braucht Summe und Anzahl der Teile (algebraisch).
Eine Zählung verschiedener Kunden braucht die Kundennummern selbst (holistisch).

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Lohnt sich die Vorberechnung?

Ja. Heute rechnet das Warehouse an jedem Arbeitstag rund 45-mal dieselbe Query, je
30 Sekunden lang. Künftig rechnet es einmal pro Nacht, und die Aufrufe lesen nur
noch fertige Zeilen. Dafür sprechen

- die Kosten, denn abgerechnet wird nach Rechenzeit,
- die Antwortzeit, denn das Dashboard erscheint sofort statt nach 30 Sekunden,
- und dass alle Aufrufe eines Tages denselben Stand der letzten Nacht zeigen.

Keinen Vorteil brächte sie zum Beispiel, wenn

- das Dashboard nur ein paarmal im Monat aufgerufen würde, also seltener, als die
  Vorberechnung läuft,
- fest bereitgestellte Kapazität pauschal abgerechnet würde statt nach Nutzung,
- ein Result Cache wiederholte Queries ohne neue Berechnung beantworten würde,
- das Dashboard untertags aktuell sein müsste.

### Die Jahreszeile

| Spalte | Jahreszeile | Urteil | richtiger Wert |
|---|---:|---|---:|
| Umsatz CHF | 4'299'423.38 | stimmt | 4'299'423.38 |
| Bestellungen | 49'453 | stimmt | 49'453 |
| Ø Bestellwert CHF | 86.77 | falsch | 86.94 |
| grösste Bestellung CHF | 1'347.29 | stimmt | 1'347.29 |
| verschiedene Kunden | 47'654 | falsch | 38'847 |

Umsatz und Bestellungen dürfen addiert werden, weil jede Bestellung zu genau einem
Monat gehört. Auch das Maximum stimmt: Die grösste Bestellung des Jahres ist der
grösste der zwölf Monatswerte, hier der vom Dezember.

Der Ø Bestellwert ist als Mittel der Monatsmittel gerechnet. Darin zählt der
Januar gleich viel wie der Dezember, der mehr als doppelt so viele Bestellungen
hat. Richtig ist der Umsatz des Jahres geteilt durch die Bestellungen des Jahres,
4'299'423.38 ÷ 49'453 = 86.94. Beide Zahlen stehen schon in der Tabelle, die
Monatszeilen reichen also.

Bei den Kunden reichen sie nicht. Wer in mehreren Monaten bestellt hat, wird
mehrfach gezählt; die Jahreszeile weist 8'807 Kunden zu viel aus, 22.7 % mehr als
richtig. Die 38'847 ergeben sich nur, wenn über die Kundennummern des ganzen
Jahres gezählt wird. Die Vorberechnung braucht dafür eine eigene Zählung.

### Zusatzfrage

Die Bindung entsteht auf der Ebene der Logik: Die Berechnung steckt in einer
Sprache, die nur dieser Anbieter ausführt, und müsste bei einem Wechsel neu
geschrieben werden. Klein bleibt sie, wenn die Logik als versioniertes
Standard-SQL oder in Python vorliegt und das Warehouse sie nur ausführt.

</details>
