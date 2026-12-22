# Bestellungen je Tag und Feiertage

Aufgabe: [tag05_python/uebung-2_bestellungen-je-tag.ipynb](../../tag05_python/uebung-2_bestellungen-je-tag.ipynb)

<details>
<summary><strong>Tipp 1</strong></summary>

Fehlen am 12.2.2025 die Bestellungen oder fehlt nur die Lieferung? Die Positionsdatei desselben Tages gibt Auskunft.

Für die Antwort an die Leiterin Kundendienst: Die Bestellungen nehmen über das Jahr stark zu. Was bedeutet das für einen Vergleich, der alle Feiertage mit allen übrigen Tagen mittelt?

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

`fillna(0)` behauptet, an diesem Tag habe niemand bestellt. Ein fehlender Wert lässt in der Linie eine Lücke. Für die Abbildung passen diese Zeilen:

```python
ax.set_title("Bestellungen je Tag 2025 und landesweite Feiertage")
ax.set_ylabel("Bestellungen je Tag (Anzahl)")
fig.text(0.01, 0.01, "Quelle: Datenbestand 2025, daten/shop/bestellung; Feiertage: Nager.Date. Stand 31.12.2025.", fontsize=8)
```

Den Titel ergänzen Sie um die Aussage, sobald Sie Schritt 4 gelöst haben. Beim Vergleich mit den sieben Tagen davor und danach spielt die Jahreszeit keine Rolle.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-Notebook: [uebung-2_bestellungen-je-tag_loesung.ipynb](uebung-2_bestellungen-je-tag_loesung.ipynb)

### Abruf der Feiertage (Schritt 1)

Ohne `timeout` wartet `requests` unbegrenzt, und das Notebook hängt, statt auf die Datei auszuweichen. Abgefangen wird nur `requests.RequestException`, also Netz- und HTTP-Fehler. Würde der Code jeden Fehler abfangen, bliebe auch ein Tippfehler im Namen verborgen, und das Notebook würde immer die gesicherte Datei lesen.

Die Response hat 33 Einträge. Landesweit gelten 4: Neujahr (1.1.), Auffahrt (29.5.), Bundesfeier (1.8.) und Weihnachten (25.12.).

### Der fehlende Tag (Schritt 2)

`per_day` hat 364 Einträge mit zusammen 58'110 Bestellungen, denn `groupby` bildet nur Gruppen für Tage, die in den Daten vorkommen. Nach dem Auffüllen auf den Kalender sind es 365, und der 12.2.2025 ist leer.

Die Lücke bleibt. Die Bestelldatei des Tages hat 0 Byte, die Positionsdatei aber 124 Positionen mit 93 Bestellnummern. Bestellt wurde also, nur die Lieferung fehlt. Eine 0 würde einen Einbruch zeigen, den es nicht gab (Nachbartage 107 und 100).

Vertretbar ist auch, 92 als Schätzung einzutragen und in der Abbildung zu kennzeichnen. 92 und nicht 93, weil eine der Nummern mit B99 beginnt und solche Nummern an keinem Tag zu einer Bestellung gehören.

### Abbildung (Schritt 3)

Ein Titel wie «Bestellungen je Tag 2025, kein Rückgang an landesweiten Feiertagen» sagt, was zu sehen ist; «Bestellungen» allein sagt das nicht. Dazu kommen die Einheit an der Achse sowie Quelle und Stand. Die Musterlösung beschriftet auch die Lücke am 12.2. Die Datei liegt danach unter `tag05_python/ausgabe/bestellungen_je_tag_2025.png`.

### Vergleich und Antwort (Schritt 4)

| Feiertag | Bestellungen | Mittel der Tage davor und danach | Spanne |
|---|---:|---:|---|
| 1.1. Neujahr | 117 | 99.6 | 96 bis 103 |
| 29.5. Auffahrt | 129 | 139.9 | 128 bis 154 |
| 1.8. Bundesfeier | 161 | 153.9 | 133 bis 191 |
| 25.12. Weihnachten | 278 | 273.3 | 254 bis 304 |

Zur Frage passt dieser Vergleich mit den Tagen davor und danach. Das Mittel aller Feiertage (171.25) liegt zwar über dem der übrigen Tage (159.51), aber darin stecken verschiedene Jahreszeiten: Im Januar gehen je Tag 107.6 Bestellungen ein, im Dezember 259.0, und Weihnachten liegt im stärksten Monat.

Die Antwort an die Leiterin Kundendienst: «2025 lagen die Bestellungen an keinem der vier landesweiten Feiertage unter der Spanne der sieben Tage davor und danach. Für die Einsatzplanung zählt vor allem der Anstieg über das Jahr, von rund 108 Bestellungen je Tag im Januar auf 259 im Dezember.»

Vier Feiertage sind wenige Beobachtungen, die Aussage gilt für 2025. Auch zwischen den Wochentagen gibt es kaum Unterschiede (158.0 bis 161.4 im Mittel).

</details>
