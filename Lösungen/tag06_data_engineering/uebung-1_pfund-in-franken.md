# Pfund in Franken

Aufgabe: [tag06_data_engineering/uebung-1_pfund-in-franken.ipynb](../../tag06_data_engineering/uebung-1_pfund-in-franken.ipynb)

<details>
<summary><strong>Tipp 1</strong></summary>

Schätzen Sie zuerst die Grössenordnung, also Umsatz in GBP mal tiefster und höchster Kurs. Liegt das Ergebnis des Praktikanten in diesem Bereich? Prüfen Sie danach, ob jede Rechnungszeile einen Kurs erhält.

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Der Baustein in Abschnitt 4 zeigt, wie `reindex` und `ffill` fehlende Tage auffüllen. Achten Sie darauf, wo der Kalender beginnt; der 1. Januar ist ein Feiertag. Wie der Kurs zu lesen ist, steht in `rates["base"]`.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-Notebook: [uebung-1_pfund-in-franken_loesung.ipynb](uebung-1_pfund-in-franken_loesung.ipynb)

Der Umsatz 2025 beträgt 10'892'588.71 CHF, im Durchschnitt 1.0886 CHF je GBP. Der Praktikant meldet 8'248'889.86 CHF.

### Artikelcodes lesen (Abschnitt 1)

In den Raw Layer gehört Vorschlag A, zusammen mit einem Vermerk zum Encoding der Quelle. `artikelcode.csv` ist in Latin-1 geschrieben. Das Byte `0xA3` ist dort das Pfundzeichen, in UTF-8 ist es an dieser Stelle ungültig. Vorschlag B ersetzt es ohne Meldung durch ein Ersatzzeichen und macht aus «£100.00» «�100.00». Betroffen sind sechs Gutscheinartikel, und nach dem Laden lässt sich das Zeichen nicht mehr herstellen.

### Grössenordnung (Abschnitt 2)

Der Umsatz ohne Gutschriften beträgt 10'005'767.74 GBP, die Tageskurse liegen zwischen 1.0383 und 1.1452 CHF je GBP. Der Umsatz in CHF muss also zwischen etwa 10.4 und 11.5 Millionen liegen. Das Ergebnis des Praktikanten liegt deutlich darunter.

### Die zwei Fehler im Code (Abschnitte 3 und 4)

1. An Sonntagen und Feiertagen gibt es keinen Kurs, weil der Dienst nur Handelstage liefert. `map` findet dann nichts, und das betrifft 76'521 Rechnungszeilen an 55 Tagen. Es fällt nicht auf, weil `sum()` fehlende Werte ohne Meldung überspringt.
2. Der Code dividiert durch den Kurs statt zu multiplizieren. Die Basis ist GBP, der Kurs nennt CHF je GBP. Es fällt nicht auf, weil auch die Division eine Zahl in plausibler Grösse ergibt; erst der Vergleich mit dem geschätzten Bereich zeigt den Fehler.

### Korrektur (Abschnitt 5)

```python
def rate_per_line(invoices, rates):
    chf_per_day = pd.Series({day: values["CHF"] for day, values in rates["rates"].items()})
    calendar = pd.date_range(rates["start_date"], rates["end_date"], freq="D").strftime("%Y-%m-%d")
    chf_per_day = chf_per_day.reindex(calendar).ffill()
    return invoices["InvoiceDate"].str[:10].map(chf_per_day)

# in revenue_in_chf:
amount_chf = invoices["amount_gbp"] * rate
```

An Tagen ohne Kurs gilt der letzte bekannte weiter. Die betroffenen Zeilen mit `dropna()` zu entfernen, liesse dieselben Umsätze weg wie der Code des Praktikanten. Ein Jahresdurchschnittskurs ergibt eine andere Zahl und müsste mit dem Controlling vereinbart sein.

Beginnt der Kalender am 1.1.2025, meldet die Prüfzelle 3'108 Zeilen ohne Kurs. Der 1. Januar ist ein Feiertag, und der letzte Kurs davor, der vom 31.12.2024, fällt beim `reindex` weg. Der Umsatz läge mit 10'825'662.31 CHF um 66'926.40 CHF zu tief. Der Dienst liefert deshalb `start_date` mit.

</details>
