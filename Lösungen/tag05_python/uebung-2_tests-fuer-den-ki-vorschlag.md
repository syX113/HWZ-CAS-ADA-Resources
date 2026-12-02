# Tests für einen KI-Vorschlag

Aufgabe: [tag05_python/uebung-2_tests-fuer-den-ki-vorschlag.ipynb](../../tag05_python/uebung-2_tests-fuer-den-ki-vorschlag.ipynb)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Gehen Sie die fünf Positionen einzeln durch: Zählt die Bestellung? Welcher Betrag, welche Kategorie? Schreiben Sie das Ergebnis auf, bevor Sie die Funktion ausführen. Wer die Erwartung aus der Ausgabe der Funktion abschreibt, prüft nur, was die Funktion ohnehin liefert.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Zur Kontrolle Ihrer Handrechnung: Die Summe der Testdaten beträgt 115.00. Schlägt ein Test fehl, vergleichen Sie die Zeilen des Ergebnisses mit Ihrer Tabelle: Welche Kategorie fehlt? `groupby` lässt Zeilen mit fehlendem Key weg. Baustein für die Korrektur, vor dem `groupby`:

```python
data["kategorie"] = data["kategorie"].fillna("Unbekannt")
```

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Erwartung von Hand

| kategorie | revenue | Herleitung |
|---|---:|---|
| Jacken | 90.00 | B1: 1 × 30.00, B4: 2 × 30.00 |
| Hosen | 20.00 | B1: 2 × 10.00; B2 ist storniert |
| Unbekannt | 5.00 | B3 ohne Status zählt mit, «5,00» wird zu 5.00, A3 hat keine Kategorie |

Summe 115.00, drei Zeilen. Die Tests erhalten die Werte 115.0, 3 und 20.0.

### Befund

Gegen den Vorschlag der KI schlagen `test_total` (Summe 110.0) und `test_one_row_per_category` (2 Zeilen: Jacken, Hosen) fehl; `test_cancelled_not_counted` besteht. Die Funktion verletzt die Regel «Artikel ohne Kategorie erscheinen als Unbekannt»: `groupby` lässt Zeilen mit fehlendem Key ohne Meldung weg (Default-Wert `dropna=True`). Mit `fillna("Unbekannt")` vor dem `groupby` bestehen alle drei Tests. `groupby(..., dropna=False)` behält die Zeile ebenfalls, beschriftet sie aber mit einem fehlenden Wert statt mit «Unbekannt».

### Jahresbestand

Nach der Korrektur 27 Kategorien und die Summe 4'299'423.38, gleich dem Kontrollwert; grösste Kategorie ist Outerwear & Coats mit 524'416.14. Der Vorschlag der KI lieferte 26 Kategorien und 4'291'046.90: Es fehlten 8'376.48 der Artikel ohne Kategorie, ein Unterschied von 0.2 %, der ohne Test kaum auffällt.

### Letzte Frage

Ohne Artikel ohne Kategorie in den Testdaten hätte kein Test angeschlagen: Fehlerhafte Fassung und Erwartung von Hand ergäben dann beide 110.00 in zwei Zeilen. Testdaten müssen jeden Edge Case enthalten, den eine Regel nennt: Storno, fehlender Status, Dezimalkomma, fehlende Kategorie.

### Typische Denkfehler

- Erwartete Werte aus der Ausgabe der Funktion übernehmen.
- Nur prüfen, dass «etwas» herauskommt, etwa `len(result) > 0`.
- Den Test anpassen, bis er besteht, statt die Funktion.

Lösungs-Notebook: [uebung-2_tests-fuer-den-ki-vorschlag_loesung.ipynb](uebung-2_tests-fuer-den-ki-vorschlag_loesung.ipynb)

Dieselben Tests als Datei für pytest: [test_revenue.py](test_revenue.py). Aufruf im Ordner des Repositorys mit `uv run pytest Lösungen/tag05_python/test_revenue.py -q`; ohne die mit «Korrektur» markierte Zeile melden zwei Tests einen Fehler.

</details>
