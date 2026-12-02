# Umsatz je Kunde

Aufgabe: [tag05_python/uebung-1_umsatz-je-kunde.ipynb](../../tag05_python/uebung-1_umsatz-je-kunde.ipynb)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Lücke 1 prüft den Status der Bestellung. Lücke 2 muss auch funktionieren, wenn der Kunde noch nicht im Dictionary steht. Die letzte Zeile der Fehlermeldung nennt den Wert, der sie auslöst. Die Zeile mit dem Pfeil davor zeigt die Codezeile.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Für Lücke 1 passt `order["status"] == "storniert"`, für Lücke 2 `revenue.get(customer, 0) + amount`, denn `get` liefert 0, solange der Kunde fehlt. Für Option B ersetzen Sie in der Zeile mit `amount` den Aufruf `float(...)` durch `to_float(...)`. Für Schritt 4 legen Sie das Dictionary vor dem Loop mit allen Kunden an:

```python
revenue = {order["kunde_id"]: 0 for order in orders}
```

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-Notebook: [uebung-1_umsatz-je-kunde_loesung.ipynb](uebung-1_umsatz-je-kunde_loesung.ipynb)

### Ergebnis

Lücke 1 ist `order["status"] == "storniert"`, Lücke 2 ist `revenue.get(customer, 0) + amount`. Die Zelle läuft trotzdem nicht durch. Von unten gelesen meldet sie `ValueError: could not convert string to float: '180,00'` in der Zeile `amount = ...`. Der Wert gehört zu Position 2 der Bestellung B0067834 von Kunde K054190.

Die drei Entscheidungen:

1. Dezimalkomma: Option B, das Komma durch einen Punkt ersetzen.
2. Kunden ohne Umsatz: K000244 und K013705 erscheinen mit 0.
3. Bestellung ohne Status: B0021033 zählt mit.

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

### Begründung

Der Wert «180,00» ist eindeutig ein Preis von 180.00, nur mit Komma geschrieben. Option A verwirft die Position ohne Meldung. Der Umsatz von K054190 sinkt dann von 288.99 auf 108.99, der Gesamtumsatz von 3'501.28 auf 3'321.28. Option C passt zu Werten, die sich nicht eindeutig deuten lassen, etwa Text im Preisfeld.

Ohne Anpassung stehen 10 Kunden im Ergebnis. Es fehlen K000244 mit zwei stornierten Bestellungen und K013705 mit einer stornierten, weil der Loop einen Kunden erst bei seiner ersten gültigen Position anlegt. Für das Treueprogramm erscheinen beide mit 0, denn «hat bestellt, aber alles storniert» ist eine andere Aussage als «unbekannt». Wer die Liste ausdrücklich als «Kunden mit Umsatz» definiert, darf sie weglassen.

Der Status von B0021033 ist ein leerer String `''`. Die Bedingung `== "storniert"` ist für ihn falsch, die Bestellung zählt also mit, 27.90 bei K016757. Das passt zur Definition, denn als storniert ist sie nicht erfasst, und ihre Position hat den Status «abgeschlossen». Der fehlende Status gehört trotzdem in die Rückmeldung an die Datenlieferung. Wer Bestellungen ohne Status ausschliesst, erhält 3'473.38 und muss das ebenso begründen.

### Typische Denkfehler

- `revenue[customer] = amount` überschreibt den bisherigen Umsatz, statt zu addieren.
- `revenue[customer] += amount` scheitert mit `KeyError`, sobald ein Kunde zum ersten Mal vorkommt.
- Ein `try` und `except` um den ganzen Loop beendet die Summierung beim ersten Fehler. Das Ergebnis ist unvollständig, ohne dass es auffällt.

</details>
