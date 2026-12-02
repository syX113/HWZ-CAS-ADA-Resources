# Dashboard vorberechnen

Aufgabe: [tag03_computing_cloud/uebung-2_dashboard-vorberechnen.md](../../tag03_computing_cloud/uebung-2_dashboard-vorberechnen.md)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Bei Berechnung je Aufruf zählt jeder Aufruf, bei der Vorberechnung jede Nacht.
Für die Jahreszeile: Fragen Sie je Spalte, ob dieselbe Bestellung oder derselbe
Kunde in mehreren Monaten vorkommen kann.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Summen und Anzahlen lassen sich aus Teilergebnissen zusammenzählen
(distributiv). Ein Mittelwert braucht Summe und Anzahl der Teile (algebraisch).
Eine Zählung verschiedener Kunden braucht die Kundennummern selbst (holistisch).

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

- Rechenzeit je Monat: 28'350 s, rund 7.9 h, bei Berechnung je Aufruf; 900 s bei
  nächtlicher Vorberechnung. Faktor 31.5.
- Jahreszeile: Umsatz und Bestellungen sind richtig. Verschiedene Kunden
  (richtig 38'847 statt 47'654) und Ø Bestellwert (richtig 86.94 statt 86.77)
  sind falsch.
- Ohne Vorteil ist die Vorberechnung zum Beispiel bei weniger als 30 Aufrufen im
  Monat.

### Begründung

#### 1. Rechenzeit je Monat

| Variante | Rechnung | Rechenzeit |
|---|---|---:|
| Berechnung je Aufruf | 45 × 21 × 30 s | 28'350 s |
| Vorberechnung jede Nacht | 30 × 30 s | 900 s |

28'350 s sind rund 7.9 h, 900 s sind 15 min. Faktor 28'350 ÷ 900 = 31.5. Der
Faktor ist nicht 45, weil die Vorberechnung 30-mal im Monat läuft, die Aufrufe
aber nur an 21 Tagen anfallen. Die Aufrufe lesen danach nur noch zwölf fertige
Zeilen; ihre Rechenzeit fällt kaum ins Gewicht. Die Query bleibt dieselbe, nur
der Zeitpunkt der Berechnung ändert sich.

#### 2. Jahreszeile

| Spalte | Jahreszeile | Urteil | richtiger Wert |
|---|---:|---|---:|
| Umsatz CHF | 4'299'423.38 | richtig | 4'299'423.38 |
| Bestellungen | 49'453 | richtig | 49'453 |
| verschiedene Kunden | 47'654 | falsch | 38'847 |
| Ø Bestellwert CHF | 86.77 | falsch | 86.94 |

- Umsatz: Summe der Monatssummen (distributiv).
- Bestellungen: Jede Bestellung gehört zu genau einem Monat.
- Verschiedene Kunden: Wer in mehreren Monaten bestellt, wird mehrfach gezählt.
  Richtig sind 38'847, gezählt über die Kundennummern des ganzen Jahres. Die
  Jahreszeile zählt 8'807 Kunden zu viel (22.7 %).
- Ø Bestellwert: Die Jahreszeile ist das Mittel der Monatsmittel; der Januar
  zählt darin gleich viel wie der Dezember mit mehr als doppelt so vielen
  Bestellungen. Richtig: 4'299'423.38 ÷ 49'453 = 86.94.

Abhilfe in der vorberechneten Tabelle: Summe und Anzahl speichern und den
Mittelwert erst daraus bilden. Verschiedene Kunden für jeden Zeitraum eigens aus
den Bestellungen zählen; aus Monatszahlen geht das nicht.

#### 3. Bedingungen ohne Vorteil

Eine genügt.

- Weniger als 30 Aufrufe im Monat: 30 × 30 s = 900 s, gleich viel wie die
  Vorberechnung.
- Abrechnung als Pauschale für fest bereitgestellte Kapazität statt nach
  Nutzung.
- Ein Result Cache liefert wiederholte Queries ohne neue Berechnung.
- Das Dashboard muss untertags aktuell sein; der Stand der letzten Nacht genügt
  nicht.
- Es werden viele Varianten vorberechnet, die niemand aufruft.

#### Zusatzfrage

Bindung auf der Logikebene: Die Geschäftslogik steckt in einer Sprache, die nur
dieser Anbieter ausführt. Bei einem Wechsel muss sie neu geschrieben werden.
Klein bleibt die Bindung, wenn die Logik als versioniertes Standard-SQL oder in
Python vorliegt und das Warehouse nur ausführt.

### Typische Denkfehler

- Faktor 45: die Nächte ohne Arbeitstag vergessen.
- Die Jahreszeile mit derselben Formel über alle Spalten bilden.
- Das Mittel der Monatsmittel als Jahresmittel nehmen.

</details>
