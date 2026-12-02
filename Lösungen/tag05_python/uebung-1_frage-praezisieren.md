# Frage präzisieren

Aufgabe: [tag05_python/uebung-1_frage-praezisieren.ipynb](../../tag05_python/uebung-1_frage-praezisieren.ipynb)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Lesen Sie jede Frage so, als müssten Sie sie ohne Rückfrage beantworten. Jede Stelle, an der Sie selbst etwas entscheiden müssten, ist eine offene Bestimmung.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Fragen Sie bei jeder Bestimmung nach. Was ist eine Zeile im Ergebnis? Zählen stornierte und retournierte Bestellungen? Wird gezählt (Bestellungen, Positionen, Stück) oder summiert (Menge mal Einzelpreis)? Für welchen Zeitraum, und nach welchem Datum? Für die Änderung in Schritt 3 genügt eine Bedingung am Anfang des Loops:

```python
if order["status"] == "storniert":
    continue
```

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-Notebook: [uebung-1_frage-praezisieren_loesung.ipynb](uebung-1_frage-praezisieren_loesung.ipynb)

### Ergebnis

#### Schritt 1: Was die Fragen festlegen

| Bestimmung | Frage 1 | Frage 2 | Frage 3 |
|---|---|---|---|
| Analyseeinheit | Kunde | Artikel | Kunde |
| Grundgesamtheit | offen: mit oder ohne stornierte, Kunden ohne gültige Bestellung mit 0? | offen: ohne stornierte, auch ohne retournierte? | offen: retournierte, Bestellungen ohne Status |
| Merkmal und Kennzahl | Anzahl Bestellungen | offen: Positionen, Stück oder Bestellungen | offen: Betrag je Position oder Bestellwert, vor oder nach Retouren |
| Zeitbezug | offen: 2025 nach Bestelldatum? | offen | offen |

#### Schritt 2: Ablauf für Frage 1

1. Eine leere Strichliste anlegen, je Kunde ein Zähler.
2. Die Bestellungen Zeile für Zeile durchgehen.
3. Bestellungen, die nicht zählen sollen, überspringen.
4. Beim Kunden der Bestellung einen Strich machen. Fehlt der Kunde auf der Liste, ihn mit 0 aufnehmen.
5. Am Ende je Kunde die Striche zählen.

#### Schritt 3: Was die Zählfunktion entscheidet

Die vorgegebene Funktion meldet 4 Bestellungen für K017600, 12 Kunden und 33 Bestellungen. Mit der Bedingung «ohne stornierte» hat K017600 noch 3 Bestellungen, und die Liste schrumpft auf 10 Kunden und 26 Bestellungen. K000244 und K013705 fallen ganz heraus, weil alle ihre Bestellungen storniert sind.

#### Schritt 4: Der häufigste Artikel

Häufigster Artikel ist A21434 mit 2 Positionen. Eine gehört zu einer stornierten Bestellung (B0000297), die andere zu einer retournierten (B0017660). Ohne stornierte Bestellungen kommt jeder Artikel genau einmal vor, einen häufigsten gibt es dann nicht. Ohne stornierte und retournierte fällt A21434 ganz weg.

#### Schritt 5: Frage 3 präzisiert

«Wie hoch ist je Kunde die Summe aus Menge mal Einzelpreis aller Positionen, deren Bestellung zwischen dem 1.1. und dem 31.12.2025 eingegangen und nicht storniert ist? Retournierte Bestellungen zählen mit, Kunden mit ausschliesslich stornierten Bestellungen erscheinen mit 0.»

Andere Festlegungen sind vertretbar, etwa ohne retournierte Bestellungen. Wichtig ist, dass alle vier Bestimmungen genannt sind.

### Begründung

Frage 3 ist am stärksten mehrdeutig. Die Analyseeinheit des Ergebnisses ist klar, die des Betrags nicht: Wer einen Bestellwert je Position zählt, zählt ihn mehrfach. Diese Mehrdeutigkeit festzustellen und zu benennen ist Aufgabe der Analyse, entscheiden muss die Auftraggeberin. An Tag 7 kommt dieselbe Frage als Grain wieder.

Die vorgegebene Zählfunktion hat die Auslegung «alle Bestellungen» gewählt, ohne dass jemand gefragt wurde. Für ein Treueprogramm liegt «ohne stornierte» näher. Schritt 3 im Ablauf ist genau diese Festlegung zur Grundgesamtheit. Sie steht im Ablauf, bevor Code entsteht.

Auf dem Auszug lässt sich Frage 2 nicht sinnvoll beantworten, auf dem ganzen Jahr schon. Auch dort hängt die Antwort aber von der Grundgesamtheit ab. Die Menge ist im Auszug überall 1, deshalb fallen Stückzahl und Anzahl Positionen hier zusammen. Im ganzen Datenbestand ist das nicht so.

### Typische Denkfehler

- Die Frage wird sofort in Code übersetzt, und die Auslegung bleibt dem Code überlassen.
- Eine Mehrdeutigkeit wird stillschweigend aufgelöst, statt die Auslegungen mit ihren Folgen vorzulegen.
- «Am häufigsten» wird ohne Kennzahl beantwortet. Positionen, Stück und Bestellungen sind aber verschiedene Zählungen.

</details>
