# Drei Fassungen, drei Zahlen

Aufgabe: [tag05_python/uebung-1_drei-fassungen.ipynb](../../tag05_python/uebung-1_drei-fassungen.ipynb)

<details>
<summary><strong>Tipp 1</strong></summary>

Gehen Sie jede Fassung für K017600 von Hand durch, Bestellung für Bestellung. Notieren Sie nach jeder Bestellung, was in `revenue["K017600"]` steht.

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Vergleichen Sie drei Stellen: den String, mit dem der Status verglichen wird (auch die Gross- und Kleinschreibung), den Betrag, den der innerste Loop addiert, und die Zeile, in der `revenue[customer]` auf 0 gesetzt wird.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-Notebook: [uebung-1_drei-fassungen_loesung.ipynb](uebung-1_drei-fassungen_loesung.ipynb)

Keine der drei Zahlen stimmt. Von Hand ergeben sich 92.99 + 29.99 + 169.97 = 292.95. Die stornierte Bestellung B0022072 zählt nicht, die retournierte B0022073 zählt mit.

| Fassung | Zahl | fehlerhafte Zeile | Was geschieht |
|---|---:|---|---|
| A | 169.97 | `revenue[customer] = 0` | Jede Bestellung setzt den Umsatz des Kunden auf 0 zurück. Übrig bleibt die letzte, B0022074. |
| B | 895.85 | `revenue[customer] += order_value` | Der Bestellwert wird bei jeder Position addiert: 2 × 92.99 + 29.99 + 4 × 169.97. |
| C | 362.94 | `if order["status"] == "Storniert":` | Im Datenbestand steht «storniert» klein. Die Bedingung trifft nie zu, und die stornierte Bestellung zählt mit: 292.95 + 69.99. |

Korrigiert wird je eine Stelle:

- In A wird der Umsatz nur beim ersten Auftreten des Kunden auf 0 gesetzt (`if customer not in revenue:`).
- In B addiert der innere Loop den Betrag der Position statt des Bestellwerts.
- In C wird «storniert» klein geschrieben.

Danach liefert jede Fassung 292.95 für K017600 und 3'501.28 für alle Kunden des Auszugs.

Der Fehler in Fassung B heisst Fan-out und kommt am Nachmittag beim Verbinden von Tabellen wieder. Keine der drei Fassungen gibt eine Fehlermeldung aus. Aufgefallen sind die Fehler nur, weil die Leiterin CRM drei Listen nebeneinander hatte. Bei einer einzigen Liste braucht es dafür einen Wert, den man vorher von Hand gerechnet hat.

</details>
