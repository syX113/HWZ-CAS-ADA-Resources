# Umsatz je Kunde

Aufgabe: [tag05_python/uebung-1_umsatz-je-kunde.ipynb](../../tag05_python/uebung-1_umsatz-je-kunde.ipynb)

<details>
<summary><strong>Tipp 1</strong></summary>

Lücke 1 prüft den Status der Bestellung. Lücke 2 muss auch funktionieren, wenn der Kunde noch nicht im Dictionary steht.

In der Fehlermeldung nennt die letzte Zeile den Wert, der sie auslöst. Die Zeile mit dem Pfeil weiter oben zeigt die Stelle im Code.

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Für Lücke 1 passt `order["status"] == "storniert"`, für Lücke 2 `revenue.get(customer, 0) + amount`, denn `get` liefert 0, solange der Kunde fehlt. Für Option B ersetzen Sie in der Zeile mit `amount` den Aufruf `float(...)` durch `to_float(...)`. Für Schritt 4 legen Sie das Dictionary vor dem Loop mit allen Kunden an:

```python
revenue = {order["kunde_id"]: 0 for order in orders}
```

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-Notebook: [uebung-1_umsatz-je-kunde_loesung.ipynb](uebung-1_umsatz-je-kunde_loesung.ipynb)

### Lücken und Fehlermeldung (Schritt 2)

Lücke 1 ist `order["status"] == "storniert"`, Lücke 2 ist `revenue.get(customer, 0) + amount`. Nur `= amount` würde den bisherigen Umsatz überschreiben, und `+= amount` scheitert mit `KeyError`, sobald ein Kunde zum ersten Mal vorkommt.

Auch mit den richtigen Lücken läuft die Zelle nicht durch. Von unten gelesen meldet sie `ValueError: could not convert string to float: '180,00'` in der Zeile `amount = ...`. Der Wert steht in Position 2 der Bestellung B0067834 von Kunde K054190.

### Dezimalkomma (Schritt 3)

Option B. «180,00» ist eindeutig ein Preis von 180.00, nur mit Komma geschrieben.

Option A lässt die Position ohne Meldung weg. Der Umsatz von K054190 sinkt dann von 288.99 auf 108.99, der Gesamtumsatz von 3'501.28 auf 3'321.28. Steht das `try` sogar um den ganzen Loop, endet die Summierung beim ersten Fehler. Option C passt zu Werten, die sich nicht eindeutig deuten lassen, etwa Text im Preisfeld.

### Kunden ohne Umsatz (Schritt 4)

Im Ergebnis stehen 10 Kunden. K000244 (zwei stornierte Bestellungen) und K013705 (eine) fehlen, weil der Loop einen Kunden erst bei seiner ersten gültigen Position anlegt. Für das Treueprogramm gehören beide mit 0 auf die Liste: Sie haben bestellt, nur wurde alles storniert. Wer die Liste ausdrücklich «Kunden mit Umsatz» nennt, darf sie weglassen.

### Bestellung ohne Status (Schritt 5)

Der Status von B0021033 ist ein leerer String `''`. Er ist ungleich «storniert», also zählt die Bestellung mit, 27.90 bei K016757. Das passt zur Definition, denn als storniert ist sie nicht erfasst, und ihre Position hat den Status «abgeschlossen». Wer Bestellungen ohne Status ausschliesst, erhält 3'473.38 und muss das ebenfalls begründen. In die Rückmeldung an die Datenlieferung gehört der fehlende Status auf jeden Fall.

### Liste für die Leiterin CRM

Mit dem ersetzten Komma, allen 12 Kunden und der Bestellung ohne Status:

| Kunde | Umsatz |
|---|---:|
| K000244 | 0.00 |
| K000613 | 346.99 |
| K000952 | 387.80 |
| K001916 | 129.00 |
| K001967 | 545.25 |
| K005537 | 150.00 |
| K013705 | 0.00 |
| K014068 | 420.55 |
| K016757 | 254.79 |
| K017600 | 292.95 |
| K041959 | 684.96 |
| K054190 | 288.99 |
| Summe | 3'501.28 |

</details>
