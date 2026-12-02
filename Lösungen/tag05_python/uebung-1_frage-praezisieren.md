# Frage präzisieren

Aufgabe: [tag05_python/uebung-1_frage-praezisieren.ipynb](../../tag05_python/uebung-1_frage-praezisieren.ipynb)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Lesen Sie jede Frage so, als müssten Sie sie ohne Rückfrage beantworten. Jede Stelle, an der Sie selbst etwas entscheiden müssten, ist eine offene Bestimmung.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Prüffragen je Bestimmung: Was ist eine Zeile im Ergebnis? Zählen stornierte und retournierte Bestellungen? Wird gezählt (Bestellungen, Positionen, Stück) oder summiert (Menge mal Einzelpreis)? Für welchen Zeitraum, nach welchem Datum? Für die Änderung in Schritt 3 genügt eine Bedingung am Anfang des Loops:

```python
if order["status"] == "storniert":
    continue
```

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Schritt 1: Vier Bestimmungen

| Bestimmung | Frage 1 | Frage 2 | Frage 3 |
|---|---|---|---|
| Analyseeinheit | Kunde | Artikel | Kunde |
| Grundgesamtheit | offen: alle Bestellungen oder ohne stornierte; Kunden ohne gültige Bestellung mit 0 oder gar nicht | offen: alle Positionen oder ohne stornierte, eventuell auch ohne retournierte | offen: ohne stornierte; retournierte mit oder ohne; Bestellungen ohne Status |
| Merkmal und Kennzahl | Anzahl Bestellungen | offen: Anzahl Positionen, Stückzahl oder Anzahl Bestellungen | offen: Summe aus Menge mal Einzelpreis je Position oder ein Bestellwert je Bestellung; vor oder nach Retouren |
| Zeitbezug | offen: Geschäftsjahr 2025 nach Bestelldatum? | offen | offen |

Frage 3 ist am stärksten mehrdeutig. Die Analyseeinheit des Ergebnisses ist klar, die des Betrags nicht: Wer einen Bestellwert je Position zählt, zählt ihn mehrfach. Diese Mehrdeutigkeit festzustellen und zu benennen ist Aufgabe der Analyse; entscheiden muss die Auftraggeberin. An Tag 7 kehrt die Frage als Grain wieder.

### Schritt 2: Ablauf für Frage 1

1. Eine leere Strichliste anlegen, je Kunde ein Zähler.
2. Die Bestellungen Zeile für Zeile durchgehen.
3. Bestellungen, die nicht zählen sollen, überspringen.
4. Beim Kunden der Bestellung einen Strich machen; fehlt der Kunde auf der Liste, ihn mit 0 aufnehmen.
5. Am Ende je Kunde die Striche zählen.

Schritt 3 der Beschreibung ist eine Festlegung zur Grundgesamtheit. Sie steht im Ablauf, bevor Code entsteht.

### Schritt 3: Vorhersage Frage 1

Die vorgegebene Funktion zählt jede Bestellung: 4 für K017600, 12 Kunden, 33 Bestellungen. Sie hat die Auslegung «alle Bestellungen» gewählt, ohne dass jemand gefragt wurde. Mit der Bedingung «ohne stornierte» hat K017600 noch 3 Bestellungen; die Liste schrumpft auf 10 Kunden und 26 Bestellungen. K000244 und K013705 fallen ganz heraus, weil alle ihre Bestellungen storniert sind.

### Schritt 4: Vorhersage Frage 2

Häufigster Artikel ist A21434 mit 2 Positionen. Eine gehört zu einer stornierten Bestellung (B0000297), die andere zu einer retournierten (B0017660). Ohne stornierte Bestellungen kommt jeder Artikel genau einmal vor; einen häufigsten gibt es nicht. Ohne stornierte und retournierte fällt A21434 ganz weg. Auf dem Auszug ist Frage 2 nicht sinnvoll beantwortbar, auf dem ganzen Jahr schon, aber auch dort hängt die Antwort von der Grundgesamtheit ab. Die Menge ist im Auszug überall 1; Stückzahl und Anzahl Positionen fallen hier zusammen, im Allgemeinen nicht.

### Schritt 5: Frage 3 präzisiert

«Wie hoch ist je Kunde die Summe aus Menge mal Einzelpreis aller Positionen, deren Bestellung zwischen dem 1.1. und dem 31.12.2025 eingegangen und nicht storniert ist? Retournierte Bestellungen zählen mit, Kunden mit ausschliesslich stornierten Bestellungen erscheinen mit 0.»

Andere Festlegungen sind vertretbar, etwa ohne retournierte Bestellungen. Entscheidend ist, dass alle vier Bestimmungen genannt sind.

### Typische Denkfehler

- Die Frage sofort in Code übersetzen und die Auslegung dem Code überlassen.
- Eine Mehrdeutigkeit stillschweigend auflösen, statt die Auslegungen mit ihren Folgen vorzulegen.
- «Am häufigsten» ohne Kennzahl: Positionen, Stück und Bestellungen sind verschiedene Zählungen.

Lösungs-Notebook: [uebung-1_frage-praezisieren_loesung.ipynb](uebung-1_frage-praezisieren_loesung.ipynb)

</details>
