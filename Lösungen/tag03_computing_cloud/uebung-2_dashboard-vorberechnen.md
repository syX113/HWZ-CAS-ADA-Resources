# Dashboard vorberechnen

Aufgabe: [tag03_computing_cloud/uebung-2_dashboard-vorberechnen.md](../../tag03_computing_cloud/uebung-2_dashboard-vorberechnen.md)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Wie oft wird heute dieselbe Rechnung ausgeführt, und wie oft nach der
Umstellung? Für die Jahreszeile: Kann dieselbe Bestellung oder derselbe Kunde in
mehreren Monaten vorkommen?

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Summen, Anzahlen und Maxima lassen sich aus Teilergebnissen zusammensetzen
(distributiv). Ein Mittelwert braucht Summe und Anzahl der Teile (algebraisch).
Eine Zählung verschiedener Kunden braucht die Kundennummern selbst (holistisch).

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

- Die Vorberechnung lohnt sich. Heute rechnet jeder der rund 45 Aufrufe je
  Arbeitstag 30 Sekunden, künftig rechnet das Warehouse einmal pro Nacht, und
  die Aufrufe lesen nur noch fertige Zeilen. Das spart Rechenzeit und damit
  Kosten, und das Dashboard antwortet sofort. Keinen Vorteil brächte sie etwa,
  wenn das Dashboard seltener aufgerufen würde, als die Vorberechnung läuft.
- In der Jahreszeile stimmen Umsatz, Bestellungen und grösste Bestellung. Ø
  Bestellwert und verschiedene Kunden sind falsch.
- Richtig sind ein Ø Bestellwert von 86.94 CHF, gebildet aus Umsatz und
  Bestellungen des Jahres, und 38'847 verschiedene Kunden, gezählt über die
  Kundennummern des ganzen Jahres. Für den Ø Bestellwert reichen die
  Monatszeilen, für die Kunden nicht.

### Begründung

#### 1. Vorberechnung

Gründe dafür, zwei genügen:

- Rechenzeit und Kosten: Dieselbe Query läuft einmal pro Nacht statt rund 45-mal
  an jedem Arbeitstag. Weil nach Rechenzeit abgerechnet wird, sinken die Kosten
  auf einen Bruchteil.
- Antwortzeit: Das Dashboard liest fertige Zeilen und antwortet sofort statt
  nach 30 Sekunden.
- Gleiche Zahlen für alle: Alle Aufrufe eines Tages zeigen denselben Stand der
  letzten Nacht.

Bedingungen ohne Vorteil, eine genügt:

- Das Dashboard wird seltener aufgerufen, als die Vorberechnung läuft, etwa nur
  ein paarmal im Monat.
- Abgerechnet wird eine Pauschale für fest bereitgestellte Kapazität statt nach
  Nutzung.
- Ein Result Cache liefert wiederholte Queries ohne neue Berechnung.
- Das Dashboard muss untertags aktuell sein; der Stand der letzten Nacht genügt
  nicht.
- Es werden viele Varianten vorberechnet, die niemand aufruft.

Die Query bleibt dieselbe. Es ändert sich nur der Zeitpunkt der Berechnung.

#### 2. und 3. Jahreszeile

| Spalte | Jahreszeile | Urteil | richtiger Wert |
|---|---:|---|---:|
| Umsatz CHF | 4'299'423.38 | stimmt | 4'299'423.38 |
| Bestellungen | 49'453 | stimmt | 49'453 |
| Ø Bestellwert CHF | 86.77 | falsch | 86.94 |
| grösste Bestellung CHF | 1'347.29 | stimmt | 1'347.29 |
| verschiedene Kunden | 47'654 | falsch | 38'847 |

- Umsatz: Die Summe der Monatssummen ist die Jahressumme (distributiv).
- Bestellungen: Jede Bestellung gehört zu genau einem Monat; die Summe zählt
  jede einmal.
- Ø Bestellwert: Die Jahreszeile ist das Mittel der Monatsmittel. Darin zählt
  der Januar gleich viel wie der Dezember, der mehr als doppelt so viele
  Bestellungen hat. Richtig ist der Umsatz des Jahres geteilt durch die
  Bestellungen des Jahres: 4'299'423.38 ÷ 49'453 = 86.94. Ein Mittelwert braucht
  Summe und Anzahl (algebraisch); beide stehen schon in der Tabelle.
- Grösste Bestellung: Die grösste Bestellung des Jahres entspricht dem grössten
  der zwölf Monatswerte, hier dem Wert vom Dezember (distributiv).
- Verschiedene Kunden: Wer in mehreren Monaten bestellt, wird mehrfach gezählt.
  Die Jahreszeile zählt 8'807 Kunden zu viel, 22.7 % mehr als richtig. Richtig
  sind 38'847, gezählt über die Kundennummern des ganzen Jahres. Aus den
  Monatszahlen geht das nicht (holistisch); die Vorberechnung braucht dafür eine
  eigene Zählung über das Jahr.

#### Zusatzfrage

Es entsteht eine Bindung auf der Ebene der Logik: Die Geschäftslogik steckt in
einer Sprache, die nur dieser Anbieter ausführt. Bei einem Wechsel muss sie neu
geschrieben werden. Klein bleibt die Bindung, wenn die Logik als versioniertes
Standard-SQL oder in Python vorliegt und das Warehouse sie nur ausführt.

### Typische Denkfehler

- Die Jahreszeile für alle Spalten mit derselben Regel bilden.
- Das Mittel der Monatsmittel für das Jahresmittel halten.
- Annehmen, eine Vorberechnung lohne sich immer. Sie lohnt sich nur, wenn das
  Ergebnis öfter gelesen als neu berechnet wird.

</details>
