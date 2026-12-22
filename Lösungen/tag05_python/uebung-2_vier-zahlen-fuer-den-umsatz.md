# Vier Zahlen für den Umsatz 2025

Aufgabe: [tag05_python/uebung-2_vier-zahlen-fuer-den-umsatz.ipynb](../../tag05_python/uebung-2_vier-zahlen-fuer-den-umsatz.ipynb)

<details>
<summary><strong>Tipp 1</strong></summary>

Vergleichen Sie jede Fassung Zeile für Zeile mit den anderen drei. Kommen durch die abweichende Zeile Positionen hinzu, oder gehen welche verloren? Eine zu hohe Zahl zählt etwas zusätzlich, eine zu tiefe verliert etwas.

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

- `how="left"` behält Positionen ohne passende Bestellung. Welchen Status haben sie nach dem Verbinden, und was ergibt `!= "storniert"` für sie?
- `errors="coerce"` macht aus einem unlesbaren Wert ohne Meldung `NaN`. Welche Preise sind unlesbar?
- Der Datentyp `"string"` stellt einen fehlenden Wert als `<NA>` dar. Vergleichen Sie `pd.Series(["storniert", None], dtype="string") != "storniert"` mit `pd.Series(["storniert", None]) != "storniert"`.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-Notebook: [uebung-2_vier-zahlen-fuer-den-umsatz_loesung.ipynb](uebung-2_vier-zahlen-fuer-den-umsatz_loesung.ipynb)

In den Bericht gehört 4'299'423.38, die Zahl aus Fassung C. Jede Abweichung davon erklärt sich durch genau eine Gruppe von Positionen:

| Fassung | Zahl | abweichende Zeile | betroffene Positionen | Differenz |
|---|---:|---|---|---:|
| A | 4'308'779.20 | `how="left"` | 141 ohne passende Bestellung, zusätzlich gezählt | +9'355.82 |
| B | 4'297'460.03 | `orders.astype({"status": "string"})` | 31 aus 25 Bestellungen ohne Status, verloren | −1'963.35 |
| C | 4'299'423.38 | keine | | 0.00 |
| D | 4'298'437.86 | `pd.to_numeric(..., errors="coerce")` | 10 mit Dezimalkomma, verloren | −985.52 |

### Fassung A

Positionen ohne Bestellung haben nach `how="left"` keinen Status. Seit pandas 3 liest `dtype=str` die Spalten in den Datentyp `str`, dessen fehlender Wert `NaN` ist. `NaN != "storniert"` ergibt `True`, die Positionen bleiben also im Filter.

### Fassung B

Sie wandelt den Status in den Datentyp `"string"` um, wie es beim Einlesen mit expliziten Typen oft geschieht. Dort ist ein fehlender Wert `<NA>`, der Vergleich ergibt wieder `<NA>`, und der Filter behandelt `<NA>` wie `False`. Die 25 Bestellungen ohne Status fallen weg. Derselbe Vergleich wirkt also je nach Datentyp verschieden.

### Fassung D

`errors="coerce"` macht aus einem Preis wie «180,00» ein `NaN`, und `sum()` übergeht `NaN`. Von den 12 Positionen mit Dezimalkomma gehören 10 zu nicht stornierten Bestellungen und fehlen in der Summe. Wer das Komma ersetzt, erhält die richtige Zahl.

### Welche Fassung ist vertretbar?

A und D sind Fehler. B wäre vertretbar, wenn die Regel «ohne Status zählt nicht» vereinbart ist und im Bericht steht. Näher liegt es, diese Bestellungen mitzuzählen: Als storniert sind sie nicht erfasst, und von ihren 31 Positionen trägt nur eine selbst den Status storniert (119.50). Positionen ohne Bestellung lassen sich dagegen weder einem Kunden noch einem Bestellstatus zuordnen.

### Antwort an die Leiterin Finanzen

«Der Umsatz 2025 ohne Stornierungen beträgt 4'299'423.38 CHF. Er enthält 25 Bestellungen ohne erfassten Status (1'963.35 CHF). Nicht enthalten sind 141 Positionen ohne Bestellung (9'355.82 CHF), davon 124 vom 12.2.2025, für den die Bestelldatei leer geliefert wurde.»

</details>
