# Drei Fassungen, drei Zahlen

Aufgabe: [tag05_python/uebung-1_drei-fassungen.ipynb](../../tag05_python/uebung-1_drei-fassungen.ipynb)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Gehen Sie jede Fassung für K017600 im Kopf durch, Bestellung für Bestellung. Notieren Sie nach jeder Bestellung, was in `revenue["K017600"]` steht.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Achten Sie auf drei Stellen: den String, mit dem der Status verglichen wird (Gross- und Kleinschreibung), die Stelle, an der `revenue[customer]` auf 0 gesetzt wird, und das, was der innerste Loop addiert: den Betrag einer Position oder den Wert der ganzen Bestellung.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Von Hand

92.99 + 29.99 + 169.97 = 292.95. Die stornierte Bestellung B0022072 zählt nicht, die retournierte B0022073 zählt mit.

| Fassung | Zahl | fehlerhafte Zeile | Denkfehler |
|---|---:|---|---|
| A | 362.94 | `if order["status"] == "Storniert":` | Grundgesamtheit |
| B | 169.97 | `revenue[customer] = 0` | Akkumulator an der falschen Stelle |
| C | 895.85 | `revenue[customer] += order_value` | Analyseeinheit, Fan-out |

- A: Im Datenbestand steht «storniert» klein. Die Bedingung trifft nie zu, die stornierte Bestellung zählt mit: 292.95 + 69.99.
- B: Jede Bestellung setzt den Umsatz des Kunden zurück; übrig bleibt die letzte Bestellung B0022074.
- C: Der Wert der Bestellung wird je Position addiert, also mehrfach: 2 × 92.99 + 29.99 + 4 × 169.97. Das ist ein Fan-out; er kehrt am Nachmittag beim Verbinden von Tabellen wieder.

### Korrekturen

A: «storniert» klein schreiben. B: den Umsatz nur beim ersten Auftreten des Kunden auf 0 setzen (`if customer not in revenue:`). C: im inneren Loop den Betrag der Position addieren. Jede korrigierte Fassung liefert 292.95 für K017600 und 3'501.28 für alle Kunden des Auszugs.

Keiner der drei Fehler erzeugt eine Fehlermeldung. Aufgedeckt werden sie nur durch einen Wert, der vor der Rechnung feststeht.

### Typische Denkfehler

- Code, der ohne Fehlermeldung läuft, für richtig halten.
- Die mittlere von drei Zahlen wählen, weil sie am plausibelsten wirkt.
- Die grösste Zahl wählen, weil sie «am meisten Daten» enthalte.

Lösungs-Notebook: [uebung-1_drei-fassungen_loesung.ipynb](uebung-1_drei-fassungen_loesung.ipynb)

</details>
