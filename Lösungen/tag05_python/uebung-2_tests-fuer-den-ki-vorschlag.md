# Tests für einen KI-Vorschlag

Aufgabe: [tag05_python/uebung-2_tests-fuer-den-ki-vorschlag.ipynb](../../tag05_python/uebung-2_tests-fuer-den-ki-vorschlag.ipynb)

<details>
<summary><strong>Tipp 1</strong></summary>

Gehen Sie die fünf Positionen einzeln durch. Zählt die Bestellung? Welcher Betrag, welche Kategorie? Schreiben Sie das Ergebnis auf, bevor Sie die Funktion ausführen. Wer die Erwartung aus der Ausgabe der Funktion übernimmt, erhält Tests, die immer bestehen.

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Zur Kontrolle Ihrer Rechnung: Die Summe der Testdaten beträgt 115.00.

Schlägt ein Test fehl, vergleichen Sie die Zeilen des Ergebnisses mit Ihrer Tabelle. Welche Kategorie fehlt? `groupby` lässt Zeilen mit fehlendem Key weg. Für die Korrektur passt diese Zeile vor dem `groupby`:

```python
data["kategorie"] = data["kategorie"].fillna("Unbekannt")
```

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-Notebook: [uebung-2_tests-fuer-den-ki-vorschlag_loesung.ipynb](uebung-2_tests-fuer-den-ki-vorschlag_loesung.ipynb)

### Erwartung von Hand (Schritte 1 und 2)

| kategorie | revenue | Herleitung |
|---|---:|---|
| Jacken | 90.00 | B1 mit 1 × 30.00 und B4 mit 2 × 30.00 |
| Hosen | 20.00 | B1 mit 2 × 10.00, B2 ist storniert |
| Unbekannt | 5.00 | B3 ohne Status zählt mit, «5,00» wird zu 5.00, A3 hat keine Kategorie |

Das sind drei Zeilen mit der Summe 115.00. Anstelle der drei `TODO` stehen also 115.0, 3 und 20.0.

### Fehler und Korrektur (Schritt 3)

Mit dem Vorschlag der KI schlagen `test_total` (Summe 110.0) und `test_one_row_per_category` (2 Zeilen: Jacken, Hosen) fehl, `test_cancelled_not_counted` besteht.

Verletzt ist die Regel, dass Artikel ohne Kategorie als «Unbekannt» erscheinen. `groupby` lässt Zeilen mit fehlendem Key ohne Meldung weg, weil `dropna=True` der Default-Wert ist. Mit `data["kategorie"].fillna("Unbekannt")` vor dem `groupby` bestehen alle drei Tests. `groupby(..., dropna=False)` würde die Zeile auch behalten, aber mit einem fehlenden Wert statt mit «Unbekannt» beschriften.

### Das ganze Jahr (Schritt 4)

Die korrigierte Funktion liefert 27 Kategorien und die Summe 4'299'423.38, gleich dem Kontrollwert. Die grösste Kategorie ist Outerwear & Coats mit 524'416.14. Der Vorschlag der KI kam auf 26 Kategorien und 4'291'046.90. Es fehlten die 8'376.48 der Artikel ohne Kategorie, 0.2 % des Umsatzes und damit zu wenig, um beim Durchlesen aufzufallen.

Wären in den Testdaten alle Artikel einer Kategorie zugeordnet, hätte kein Test angeschlagen: Die fehlerhafte Fassung und die Rechnung von Hand ergäben beide 110.00 in zwei Zeilen. Zu jeder Regel gehört deshalb mindestens ein passender Fall in den Testdaten, hier Storno, fehlender Status, Dezimalkomma und fehlende Kategorie.

### Dieselben Tests mit pytest

Die Datei [test_revenue.py](test_revenue.py) enthält Funktion, Testdaten und Tests. Aufruf im Ordner des Repositorys:

```bash
uv run pytest Lösungen/tag05_python/test_revenue.py -q
```

Ohne die mit «Korrektur» markierte Zeile melden zwei Tests einen Fehler.

</details>
