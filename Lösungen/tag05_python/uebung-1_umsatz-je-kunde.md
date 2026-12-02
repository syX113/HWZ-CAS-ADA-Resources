# Umsatz je Kunde

Aufgabe: [tag05_python/uebung-1_umsatz-je-kunde.ipynb](../../tag05_python/uebung-1_umsatz-je-kunde.ipynb)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Lücke 1 prüft den Status der Bestellung. Lücke 2 muss auch funktionieren, wenn der Kunde noch nicht im Dictionary steht. Die Fehlermeldung nennt in ihrer letzten Zeile den Wert, der sie auslöst; die Zeile mit dem Pfeil davor zeigt die Codezeile.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Bausteine: `order["status"] == "storniert"` für Lücke 1; `revenue.get(customer, 0) + amount` für Lücke 2, denn `get` liefert 0, solange der Kunde fehlt. Für Option A ersetzen Sie in der Zeile mit `amount` den Aufruf `float(...)` durch `to_float(...)`. Für Schritt 4 legen Sie das Dictionary vor dem Loop mit allen Kunden an:

```python
revenue = {order["kunde_id"]: 0 for order in orders}
```

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Schritt 2: Lücken und Vorhersage

Lücke 1: `order["status"] == "storniert"`. Lücke 2: `revenue.get(customer, 0) + amount`. Die Zelle läuft nicht durch. Von unten gelesen meldet sie `ValueError: could not convert string to float: '180,00'` in der Zeile `amount = ...`. Der Wert gehört zu Position 2 der Bestellung B0067834 von Kunde K054190.

### Schritt 3: Dezimalkomma

Option A ist richtig: Der Wert ist eindeutig ein Preis von 180.00, nur mit Komma geschrieben. Option B verwirft die Position ohne Meldung; der Umsatz von K054190 sinkt von 288.99 auf 108.99, der Gesamtumsatz von 3'501.28 auf 3'321.28. Option C passt zu Werten, die sich nicht eindeutig deuten lassen, etwa Text im Preisfeld.

### Schritt 4: Kunden ohne Umsatz

Ohne Anpassung stehen 10 Kunden im Ergebnis. Es fehlen K000244 (zwei stornierte Bestellungen) und K013705 (eine stornierte), weil der Loop einen Kunden erst bei seiner ersten gültigen Position anlegt. Für das Treueprogramm erscheinen beide mit 0: «hat bestellt, aber alles storniert» ist eine andere Aussage als «unbekannt». Wer die Liste ausdrücklich als «Kunden mit Umsatz» definiert, darf sie weglassen.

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

### Schritt 5: Bestellung ohne Status

Der Status von B0021033 ist ein leerer String `''`. Die Bedingung `== "storniert"` ist für ihn falsch, die Bestellung zählt mit (27.90 bei K016757). Das passt zur Definition, denn als storniert ist sie nicht erfasst, und ihre Position trägt den Status «abgeschlossen». Der fehlende Status gehört trotzdem in die Rückmeldung an die Datenlieferung. Wer Bestellungen ohne Status ausschliesst, erhält 3'473.38 und muss das ebenso begründen.

### Typische Denkfehler

- `revenue[customer] = amount` überschreibt den bisherigen Umsatz, statt zu addieren.
- `revenue[customer] += amount` scheitert mit `KeyError`, sobald ein Kunde zum ersten Mal vorkommt.
- `try` und `except` um den ganzen Loop: Der erste Fehler beendet die Summierung, und das Ergebnis ist unvollständig, ohne dass es auffällt.

Lösungs-Notebook: [uebung-1_umsatz-je-kunde_loesung.ipynb](uebung-1_umsatz-je-kunde_loesung.ipynb)

</details>
