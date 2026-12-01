# Dashboard vorberechnen

<details>
<summary>Tipp 1</summary>

Bei Berechnung je Aufruf zählt jeder Aufruf, bei der Vorberechnung jede
Nacht. Für die Jahreszeile: Fragen Sie je Spalte, ob dieselbe Bestellung
oder derselbe Kunde in mehreren Monaten vorkommen kann.

</details>

<details>
<summary>Tipp 2</summary>

Summen und Anzahlen lassen sich aus Teilergebnissen zusammenzählen
(distributiv). Ein Mittelwert braucht Summe und Anzahl der Teile
(algebraisch). Eine Zählung verschiedener Kunden braucht die Kundennummern
selbst (holistisch).

</details>

<details>
<summary>Lösung</summary>

**1. Rechenzeit je Monat**

| Variante | Rechnung | Rechenzeit |
|---|---|---:|
| Berechnung je Aufruf | 45 × 21 × 30 s | 28'350 s ≈ 7.9 h |
| Vorberechnung jede Nacht | 30 × 30 s | 900 s = 15 min |

Faktor 28'350 ÷ 900 = 31.5. Der Faktor ist nicht 45, weil die
Vorberechnung 30-mal im Monat läuft, die Aufrufe aber nur an 21 Tagen
anfallen. Die Aufrufe lesen danach nur noch zwölf fertige Zeilen; ihre
Rechenzeit fällt kaum ins Gewicht. Die Abfrage bleibt dieselbe, nur der
Zeitpunkt der Berechnung ändert sich.

**2. Jahreszeile**

| Spalte | Jahreszeile | Urteil | Begründung |
|---|---:|---|---|
| Umsatz | 4'299'423.38 | richtig | Summe der Monatssummen (distributiv). |
| Bestellungen | 49'453 | richtig | Jede Bestellung gehört zu genau einem Monat. |
| verschiedene Kunden | 47'654 | falsch | Wer in mehreren Monaten bestellt, wird mehrfach gezählt. Richtig sind 38'847, gezählt über die Kundennummern des ganzen Jahres. Die Jahreszeile zählt 8'807 Kunden zu viel (22.7 %). |
| Ø Bestellwert | 86.77 | falsch | Mittel der Monatsmittel; der Januar zählt gleich viel wie der Dezember mit mehr als doppelt so vielen Bestellungen. Richtig: 4'299'423.38 ÷ 49'453 = 86.94. |

Abhilfe in der vorberechneten Tabelle: Summe und Anzahl speichern und den
Mittelwert erst daraus bilden. Verschiedene Kunden für jeden Zeitraum
eigens aus den Bestellungen zählen; aus Monatszahlen geht das nicht.

**3. Bedingungen ohne Vorteil, eine genügt**

- Weniger als 30 Aufrufe im Monat: 30 × 30 s = 900 s, gleich viel wie die
  Vorberechnung.
- Abrechnung als Pauschale für fest bereitgestellte Kapazität statt nach
  Nutzung.
- Ein Result Cache liefert wiederholte Abfragen ohne neue Berechnung.
- Das Dashboard muss untertags aktuell sein; der Stand der letzten Nacht
  genügt nicht.
- Es werden viele Varianten vorberechnet, die niemand aufruft.

**Zusatzfrage**

Bindung auf der Logikebene: Die Geschäftslogik steckt in einer Sprache, die
nur dieser Anbieter ausführt. Bei einem Wechsel muss sie neu geschrieben
werden. Klein bleibt die Bindung, wenn die Logik als versioniertes
Standard-SQL oder in Python vorliegt und das Warehouse nur ausführt.

**Typische Denkfehler**

- Faktor 45: die Nächte ohne Arbeitstag vergessen.
- Die Jahreszeile mit derselben Formel über alle Spalten bilden.
- Das Mittel der Monatsmittel als Jahresmittel nehmen.

</details>
