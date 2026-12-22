# Frage präzisieren

Aufgabe: [tag05_python/uebung-1_frage-praezisieren.ipynb](../../tag05_python/uebung-1_frage-praezisieren.ipynb)

<details>
<summary><strong>Tipp 1</strong></summary>

Lesen Sie jede Frage so, als müssten Sie sie ohne Rückfrage beantworten. Jede Stelle, an der Sie selbst etwas entscheiden müssten, ist offen.

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Was ist eine Zeile im Ergebnis? Zählen stornierte und retournierte Bestellungen? Wird gezählt (Bestellungen, Positionen, Stück) oder summiert (Menge mal Einzelpreis)? Für welchen Zeitraum, und nach welchem Datum?

Für die Änderung in Schritt 3 genügt eine Bedingung am Anfang des Loops:

```python
if order["status"] == "storniert":
    continue
```

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-Notebook: [uebung-1_frage-praezisieren_loesung.ipynb](uebung-1_frage-praezisieren_loesung.ipynb)

### Was die drei Fragen festlegen (Schritt 1)

| Bestimmung | Frage 1 | Frage 2 | Frage 3 |
|---|---|---|---|
| Analyseeinheit | Kunde | Artikel | Kunde |
| Grundgesamtheit | offen: mit oder ohne stornierte, Kunden ohne gültige Bestellung mit 0? | offen: ohne stornierte, auch ohne retournierte? | offen: retournierte, Bestellungen ohne Status |
| Merkmal und Kennzahl | Anzahl Bestellungen | offen: Positionen, Stück oder Bestellungen | offen: Betrag je Position oder Bestellwert, vor oder nach Retouren |
| Zeitbezug | offen: 2025 nach Bestelldatum? | offen | offen |

Am meisten lässt Frage 3 offen. Eine Zeile im Ergebnis ist zwar ein Kunde, aber es ist unklar, worauf sich der Betrag bezieht. Wer den Bestellwert bei jeder Position addiert, zählt ihn mehrfach. An Tag 7 kommt diese Frage als Grain wieder.

### Ablauf für Frage 1 (Schritt 2)

1. Eine leere Strichliste anlegen, je Kunde ein Zähler.
2. Die Bestellungen Zeile für Zeile durchgehen.
3. Bestellungen überspringen, die nicht zählen sollen, etwa stornierte.
4. Beim Kunden der Bestellung einen Strich machen. Steht der Kunde noch nicht auf der Liste, ihn mit 0 aufnehmen.
5. Am Ende je Kunde die Striche zählen.

Der dritte Punkt legt die Grundgesamtheit fest, noch bevor Code entsteht.

### Zählfunktion (Schritt 3)

Die vorgegebene Funktion zählt alle Bestellungen: 4 für K017600, insgesamt 12 Kunden und 33 Bestellungen. Für ein Treueprogramm liegt «ohne stornierte» näher. Mit der Bedingung hat K017600 noch 3 Bestellungen, und die Liste schrumpft auf 10 Kunden und 26 Bestellungen. K000244 und K013705 fallen heraus, weil alle ihre Bestellungen storniert sind. Ob sie mit 0 aufgeführt werden sollen, ist eine weitere offene Stelle.

### Häufigster Artikel (Schritt 4)

A21434 kommt in 2 Positionen vor. Eine gehört zu einer stornierten Bestellung (B0000297), die andere zu einer retournierten (B0017660). Ohne stornierte Bestellungen kommt jeder Artikel genau einmal vor, ohne retournierte fällt A21434 ganz weg.

Auf dem Auszug lässt sich Frage 2 deshalb nicht sinnvoll beantworten. Auf dem ganzen Jahr geht es, sobald feststeht, welche Bestellungen zählen und ob Positionen, Stück oder Bestellungen gemeint sind. Im Auszug ergeben Positionen und Stück dieselbe Zahl, weil die Menge überall 1 ist.

### Frage 3, präzisiert (Schritt 5)

«Wie hoch ist je Kunde die Summe aus Menge mal Einzelpreis aller Positionen, deren Bestellung zwischen dem 1.1. und dem 31.12.2025 eingegangen und nicht storniert ist? Retournierte Bestellungen zählen mit, Kunden mit ausschliesslich stornierten Bestellungen erscheinen mit 0.»

Andere Festlegungen sind vertretbar, etwa ohne retournierte Bestellungen, solange alle vier Bestimmungen genannt sind. Entscheiden muss die Leiterin CRM. Das Datenteam legt ihr die Auslegungen vor und zeigt, welche Zahlen sie ergeben.

</details>
