# Drei Fassungen, drei Zahlen

Aufgabe: [tag05_python/uebung-1_drei-fassungen.ipynb](../../tag05_python/uebung-1_drei-fassungen.ipynb)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Gehen Sie jede Fassung für K017600 im Kopf durch, Bestellung für Bestellung. Notieren Sie nach jeder Bestellung, was in `revenue["K017600"]` steht.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Achten Sie auf drei Stellen: den String, mit dem der Status verglichen wird (Gross- und Kleinschreibung), das, was der innerste Loop addiert (den Betrag einer Position oder den Wert der ganzen Bestellung), und die Stelle, an der `revenue[customer]` auf 0 gesetzt wird.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-Notebook: [uebung-1_drei-fassungen_loesung.ipynb](uebung-1_drei-fassungen_loesung.ipynb)

### Ergebnis

Von Hand: 92.99 + 29.99 + 169.97 = 292.95. Die stornierte Bestellung B0022072 zählt nicht, die retournierte B0022073 zählt mit.

| Fassung | Zahl | fehlerhafte Zeile | Denkfehler |
|---|---:|---|---|
| A | 169.97 | `revenue[customer] = 0` | Akkumulator an der falschen Stelle |
| B | 895.85 | `revenue[customer] += order_value` | Analyseeinheit, Fan-out |
| C | 362.94 | `if order["status"] == "Storniert":` | Grundgesamtheit |

Korrekturen: In A wird der Umsatz nur beim ersten Auftreten des Kunden auf 0 gesetzt (`if customer not in revenue:`). In B addiert der innere Loop den Betrag der Position. In C wird «storniert» klein geschrieben. Jede korrigierte Fassung liefert 292.95 für K017600 und 3'501.28 für alle Kunden des Auszugs.

### Begründung

In Fassung A setzt jede Bestellung den Umsatz des Kunden zurück. Übrig bleibt die letzte Bestellung, B0022074 mit 169.97.

In Fassung B wird der Wert der Bestellung je Position addiert, also mehrfach: 2 × 92.99 + 29.99 + 4 × 169.97 = 895.85. Das ist ein Fan-out. Er kommt am Nachmittag beim Verbinden von Tabellen wieder.

In Fassung C prüft die Bedingung auf «Storniert» mit grossem S. Im Datenbestand steht «storniert» klein, die Bedingung trifft nie zu, und die stornierte Bestellung zählt mit: 292.95 + 69.99 = 362.94.

Keiner der drei Fehler erzeugt eine Fehlermeldung. Aufgedeckt werden sie nur durch einen Wert, der vor der Rechnung feststeht.

### Typische Denkfehler

- Code, der ohne Fehlermeldung läuft, gilt als richtig.
- Viele wählen die mittlere von drei Zahlen, weil sie am plausibelsten wirkt.
- Andere wählen die grösste Zahl, weil darin «am meisten Daten» stecken.

</details>
