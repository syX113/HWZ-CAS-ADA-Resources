# Bestellungen je Tag und Feiertage

Aufgabe: [tag05_python/uebung-2_bestellungen-je-tag.ipynb](../../tag05_python/uebung-2_bestellungen-je-tag.ipynb)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Fehlen am 12.2.2025 die Bestellungen oder fehlt die Datei? Die Positionsdatei desselben Tages gibt Auskunft. Für die Antwort hilft ein Blick auf die Lage der Feiertage. Sie liegen über das ganze Jahr verteilt. Was geschieht mit einem Vergleich von Mittelwerten, wenn die Bestellungen über das Jahr stark steigen?

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

`fillna(0)` behauptet «an diesem Tag keine Bestellung», ein fehlender Wert lässt in der Linie eine Lücke. Für die Abbildung passen diese Zeilen:

```python
ax.set_title("Bestellungen je Tag 2025 und landesweite Feiertage")
ax.set_ylabel("Bestellungen je Tag (Anzahl)")
fig.text(0.01, 0.01, "Quelle: Datenbestand 2025, daten/shop/bestellung; Feiertage: Nager.Date. Stand 31.12.2025.", fontsize=8)
```

Der Vergleich mit den sieben Tagen davor und danach hält die Jahreszeit fest.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-Notebook: [uebung-2_bestellungen-je-tag_loesung.ipynb](uebung-2_bestellungen-je-tag_loesung.ipynb)

### Ergebnis

Ohne `timeout` wartet `requests` unbegrenzt, und das Notebook hängt, statt auf die Datei auszuweichen. Abgefangen wird nur `requests.RequestException`, weil nur Netz- und HTTP-Fehler zum Fallback führen sollen. Die Response hat 33 Einträge, landesweit gelten 4: Neujahr (1.1.), Auffahrt (29.5.), Bundesfeier (1.8.) und Weihnachten (25.12.).

`per_day` hat 364 Einträge mit zusammen 58'110 Bestellungen, nach dem Auffüllen auf den Kalender 365. Leer ist der 12.2.2025. Die Lücke bleibt.

Die Abbildung hat einen Titel mit Aussage, eine Achse mit Einheit sowie Quelle und Stand. Die Musterlösung beschriftet zusätzlich die Lücke am 12.2. Die Datei liegt unter `tag05_python/ausgabe/bestellungen_je_tag_2025.png`.

| Feiertag | Bestellungen | Mittel der Tage davor und danach | Spanne |
|---|---:|---:|---|
| 1.1. Neujahr | 117 | 99.6 | 96 bis 103 |
| 29.5. Auffahrt | 129 | 139.9 | 128 bis 154 |
| 1.8. Bundesfeier | 161 | 153.9 | 133 bis 191 |
| 25.12. Weihnachten | 278 | 273.3 | 254 bis 304 |

Die Antwort an die Leiterin Kundendienst: «2025 lagen die Bestellungen an keinem der vier landesweiten Feiertage unter der Spanne der sieben Tage davor und danach. Für die Einsatzplanung zählt vor allem der Anstieg über das Jahr, von rund 108 Bestellungen je Tag im Januar auf 259 im Dezember.»

### Begründung

Ein Programmierfehler, etwa ein Tippfehler im Namen, würde verdeckt, wenn der Code jeden Fehler abfinge. Das Notebook läse dann still die gesicherte Datei. Ist die API nicht erreichbar, meldet die Zelle das und liest `daten/referenz/feiertage_ch_2025.json`. Die Web-API v3 von Nager.Date wird laut Support-Tabelle des Anbieters bis 31.1.2027 unterstützt, danach greift der Fallback.

Am 12.2.2025 ist die Bestelldatei leer (0 Byte), die Positionsdatei enthält aber 124 Positionen mit 93 Bestellnummern. Bestellt wurde also, es fehlt die Lieferung. Eine 0 würde einen Einbruch zeigen, den es nicht gab (Nachbartage 107 und 100). Vertretbar ist auch, 92 als Schätzung aus den Positionen einzutragen, wenn die Abbildung das kennzeichnet. Eine der 93 Nummern beginnt mit B99, und solche Nummern gehören an keinem Tag zu einer Bestellung.

Der Vergleich der Mittelwerte (171.25 an Feiertagen, 159.51 an den übrigen Tagen) mischt Jahreszeiten. Die Bestellungen steigen von 107.6 je Tag im Januar auf 259.0 im Dezember, und Weihnachten liegt im stärksten Monat. Zur Frage passt deshalb der Vergleich mit den Tagen davor und danach. Vier Feiertage sind wenige Beobachtungen, die Aussage gilt für diese Daten. Auch die Wochentage unterscheiden sich kaum (158.0 bis 161.4 im Mittel).

### Typische Denkfehler

- Der fehlende Tag wird mit 0 gefüllt, und der Einbruch erscheint als Ergebnis.
- Mittelwerte über das ganze Jahr werden verglichen, obwohl die Reihe steigt.
- Der Titel sagt nichts aus («Bestellungen»), und die Achse hat keine Einheit.

</details>
