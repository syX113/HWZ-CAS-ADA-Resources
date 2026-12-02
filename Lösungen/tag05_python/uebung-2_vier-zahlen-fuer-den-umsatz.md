# Vier Zahlen für den Umsatz 2025

Aufgabe: [tag05_python/uebung-2_vier-zahlen-fuer-den-umsatz.ipynb](../../tag05_python/uebung-2_vier-zahlen-fuer-den-umsatz.ipynb)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Vergleichen Sie jede Fassung Zeile für Zeile mit den anderen drei. Fragen Sie bei der abweichenden Zeile: Kommen dadurch Positionen hinzu, oder gehen Positionen verloren? Eine höhere Zahl zählt etwas zusätzlich, eine tiefere verliert etwas.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Drei Stellen verdienen einen zweiten Blick:

- `how="left"` behält Positionen ohne passende Bestellung. Welchen Status haben sie nach dem Verbinden, und was ergibt `!= "storniert"` für sie?
- `errors="coerce"` macht aus einem unlesbaren Wert ohne Meldung `NaN`. Welche Preise sind unlesbar?
- Der Datentyp `"string"` stellt einen fehlenden Wert als `<NA>` dar. Probieren Sie aus, was `pd.Series(["storniert", None], dtype="string") != "storniert"` ergibt, und vergleichen Sie mit `pd.Series(["storniert", None]) != "storniert"`.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Zuordnung

| Fassung | Zahl | abweichende Zeile | betroffene Positionen | Differenz |
|---|---:|---|---|---:|
| A | 4'308'779.20 | `how="left"` | 141 ohne passende Bestellung, zusätzlich | +9'355.82 |
| B | 4'297'460.03 | `orders.astype({"status": "string"})` | 31 aus 25 Bestellungen ohne Status, verloren | −1'963.35 |
| C | 4'299'423.38 | keine | Referenz | 0.00 |
| D | 4'298'437.86 | `pd.to_numeric(..., errors="coerce")` | 10 mit Dezimalkomma, verloren | −985.52 |

### Warum A und B abweichen

Nach `how="left"` haben Positionen ohne Bestellung keinen Status. Seit pandas 3 liest `dtype=str` die Spalten in den Datentyp `str`, dessen fehlender Wert `NaN` ist; der Vergleich `NaN != "storniert"` ergibt `True`, die Positionen bleiben im Filter. Fassung B wandelt den Status in den Datentyp `"string"` um, wie es beim expliziten Einlesen oft geschieht. Dort ist ein fehlender Wert `<NA>`, der Vergleich ergibt `<NA>`, und der Filter behandelt `<NA>` wie `False`: Die 25 Bestellungen ohne Status fallen weg. Derselbe Vergleich verhält sich also je nach Datentyp verschieden, ohne Meldung.

### Warum D abweicht

Von den 12 Positionen mit Dezimalkomma gehören 10 zu nicht stornierten Bestellungen. `errors="coerce"` macht sie zu `NaN`, und `sum()` übergeht `NaN`. Korrigiert statt verworfen ergibt sich der Kontrollwert.

### Beleg

Jede Abweichung ist durch genau eine Gruppe erklärt, auf den Rappen: Die Beträge der drei Gruppen in Schritt 3 sind 9'355.82, 985.52 und 1'963.35.

### Entscheidung

In den Bericht gehört 4'299'423.38. Satz für die Finanzleiterin: «Der Umsatz 2025 ohne Stornierungen beträgt 4'299'423.38 CHF; er enthält 25 Bestellungen ohne erfassten Status (1'963.35 CHF), nicht enthalten sind 141 Positionen ohne Bestellung (9'355.82 CHF), davon 124 aus dem 12.02.2025, für den die Bestelldatei leer geliefert wurde.»

Begründung: Bestellungen ohne Status sind nicht als storniert erfasst, und ihre Positionen tragen fast alle einen gültigen Status; nur eine der 31 ist storniert (119.50). Positionen ohne Bestellung lassen sich weder einem Kunden noch einem Bestellstatus zuordnen. Fassung B ist vertretbar, wenn die Regel «ohne Status zählt nicht» ausdrücklich gilt; dann gehört sie in den Bericht. A und D sind Fehler, keine Auslegungen.

### Typische Denkfehler

- Die Zahl wählen, die die Mehrheit ähnlich hat, oder die grösste, weil sie «vollständiger» sei.
- Kleine Abweichungen als Rundung abtun. Eine Abweichung ist erst erklärt, wenn eine Gruppe von Zeilen sie genau ergibt.
- Nur auf Fehlermeldungen achten: Keine der vier Fassungen meldet etwas.

Lösungs-Notebook: [uebung-2_vier-zahlen-fuer-den-umsatz_loesung.ipynb](uebung-2_vier-zahlen-fuer-den-umsatz_loesung.ipynb)

</details>
