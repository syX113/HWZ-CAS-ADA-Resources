# Pfund in Franken

Aufgabe: [tag06_data_engineering/uebung-1_pfund-in-franken.ipynb](../../tag06_data_engineering/uebung-1_pfund-in-franken.ipynb)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Schätzen Sie zuerst die Grössenordnung, also Umsatz in GBP mal tiefster und höchster
Kurs. Liegt das Ergebnis des Praktikanten in diesem Bereich? Prüfen Sie danach, ob jede
Rechnungszeile einen Kurs erhält.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Der Baustein in Abschnitt 4 zeigt, wie `reindex` und `ffill` fehlende Tage auffüllen.
Achten Sie darauf, wo der Kalender beginnt; der 1. Januar ist ein Feiertag. Wie der
Kurs zu lesen ist, steht in `rates["base"]`.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

Der korrigierte Umsatz beträgt 10'892'588.71 CHF, im Durchschnitt 1.0886 CHF je GBP.
Der Praktikant meldet 8'248'889.86 CHF. Keiner der drei Fehler erzeugt eine Fehlermeldung:

| Fehler | Folge |
|---|---|
| Artikelcodes mit `encoding_errors="replace"` gelesen (Vorschlag B) | aus «£100.00» wird «�100.00» |
| kein Kurs an Sonntagen und Feiertagen | 76'521 Rechnungszeilen ohne Umsatz |
| Kurs dividiert statt multipliziert | Umsatz in CHF zu tief |

### Begründung

#### Artikelcodes

`artikelcode.csv` ist in Latin-1 geschrieben. Das Byte `0xA3` ist dort das
Pfundzeichen, in UTF-8 ist es ungültig. Vorschlag A (`encoding="latin-1"`) liest die
Datei so, wie sie geschrieben wurde. Vorschlag B (`encoding_errors="replace"`) liest
ohne Meldung und macht aus «£100.00» «�100.00»; betroffen sind sechs Gutscheinartikel.
In den Raw Layer gehört A, mit einem Vermerk zum Encoding der Quelle.

#### Grössenordnung

Der Umsatz ohne Gutschriften beträgt 10'005'767.74 GBP. Die Tageskurse liegen zwischen
1.0383 und 1.1452 CHF je GBP, der Umsatz in CHF also zwischen etwa 10.4 und 11.5
Millionen. Der Praktikant meldet 8'248'889.86 CHF.

#### Die zwei Fehler im Code

1. Der Dienst liefert Kurse nur für Handelstage. An Sonntagen und Feiertagen findet
   `map` keinen Kurs. Das betrifft 76'521 Rechnungszeilen an 55 Tagen. `sum()`
   überspringt fehlende Werte stillschweigend.
2. Die Basis ist GBP, der Kurs nennt CHF je GBP. Beträge in GBP werden mit dem Kurs
   multipliziert, nicht dividiert.

#### Korrektur

```python
def rate_per_line(invoices, rates):
    chf_per_day = pd.Series({day: values["CHF"] for day, values in rates["rates"].items()})
    calendar = pd.date_range(rates["start_date"], rates["end_date"], freq="D").strftime("%Y-%m-%d")
    chf_per_day = chf_per_day.reindex(calendar).ffill()
    return invoices["InvoiceDate"].str[:10].map(chf_per_day)

# in revenue_in_chf:
amount_chf = invoices["amount_gbp"] * rate
```

Damit ergeben sich 10'892'588.71 CHF, im Durchschnitt 1.0886 CHF je GBP. Die Prüfzelle
meldet keine Zeile ohne Kurs mehr.

#### Falle bei der Korrektur

Auch sie erzeugt keine Fehlermeldung; erst die Prüfzelle meldet Zeilen ohne Kurs.
Wer den Kalender am 1.1.2025 beginnen lässt, verliert beim `reindex` den Kurs vom
31.12.2024. Der 1. Januar bleibt ohne Kurs, 3'108 Zeilen fallen weg, der Umsatz liegt
mit 10'825'662.31 CHF um 66'926.40 CHF zu tief. Deshalb liefert der Dienst `start_date`
mit.

### Typische Denkfehler

- «Fehlende Kurse mit `dropna()` entfernen.» Dann fehlen die Umsätze dieser Tage, genau
  wie beim Praktikanten.
- «Mit einem Jahresdurchschnittskurs rechnen.» Das ist eine andere Rechnung mit anderem
  Ergebnis und muss mit dem Controlling vereinbart sein.
- «Das Encoding reparieren, indem man unlesbare Zeichen ignoriert.» Damit verschwinden
  Zeichen aus den Daten, ohne dass es jemand merkt.

Vollständiger Lösungsweg mit Ausgaben:
[uebung-1_pfund-in-franken_loesung.ipynb](uebung-1_pfund-in-franken_loesung.ipynb)

</details>
