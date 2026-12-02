# Bestellungen je Tag und Feiertage

Aufgabe: [tag05_python/uebung-2_bestellungen-je-tag.ipynb](../../tag05_python/uebung-2_bestellungen-je-tag.ipynb)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Zum 12.02.2025: Fehlen die Bestellungen oder fehlt die Datei? Die Positionsdatei desselben Tages gibt Auskunft. Zur Antwort: Die Feiertage liegen über das ganze Jahr verteilt. Was geschieht mit einem Mittelwertvergleich, wenn die Bestellungen über das Jahr stark steigen?

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

`fillna(0)` behauptet «an diesem Tag keine Bestellung»; ein fehlender Wert lässt in der Linie eine Lücke. Bausteine für die Abbildung:

```python
ax.set_title("Bestellungen je Tag 2025 und landesweite Feiertage")
ax.set_ylabel("Bestellungen je Tag (Anzahl)")
fig.text(0.01, 0.01, "Quelle: Kursstand 2025, daten/shop/bestellung; Feiertage: Nager.Date. Stand 31.12.2025.", fontsize=8)
```

Der Vergleich mit den sieben Tagen davor und danach hält die Jahreszeit fest.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Schritt 1

Ohne `timeout` wartet `requests` unbegrenzt; das Notebook hängt, statt auf die Datei auszuweichen. Abgefangen wird nur `requests.RequestException`, weil nur Netz- und HTTP-Fehler zum Fallback führen sollen; ein Programmierfehler würde sonst verdeckt, und das Notebook läse still die gesicherte Datei. Die Response hat 33 Einträge, landesweit gelten 4: Neujahr (1.1.), Auffahrt (29.5.), Bundesfeier (1.8.), Weihnachten (25.12.). Im Lösungs-Notebook war die API nicht erreichbar; es zeigt deshalb den Fallback auf `daten/referenz/feiertage_ch_2025.json`. Die Web-API v3 von Nager.Date wird laut Support-Tabelle des Anbieters bis 31.1.2027 unterstützt; danach greift der Fallback.

### Schritt 2

`per_day` hat 364 Einträge mit zusammen 58'110 Bestellungen; nach dem Auffüllen auf den Kalender 365, davon einer leer: der 12.02.2025. Die Lücke bleibt. Die Bestelldatei dieses Tages ist leer (0 Byte), die Positionsdatei enthält aber 124 Positionen mit 93 Bestellnummern. Bestellt wurde also; es fehlt die Lieferung. Eine 0 würde einen Einbruch zeigen, den es nicht gab (Nachbartage 107 und 100). Vertretbar ist auch, 92 als Schätzung aus den Positionen einzutragen, wenn die Abbildung das kennzeichnet: Eine der 93 Nummern beginnt mit B99, und solche Nummern gehören an keinem Tag zu einer Bestellung.

### Schritt 3

Titel mit Aussage, Achse mit Einheit, Quelle und Stand. Die Musterlösung beschriftet zusätzlich die Lücke am 12.02. Die Datei liegt unter `tag05_python/ausgabe/bestellungen_je_tag_2025.png`.

### Schritt 4

Der Mittelwertvergleich (171.25 an Feiertagen, 159.51 an den übrigen Tagen) mischt Jahreszeiten: Die Bestellungen steigen von 107.6 je Tag im Januar auf 259.0 im Dezember, und Weihnachten liegt im stärksten Monat. Zur Frage passt der Vergleich mit den Tagen davor und danach:

| Feiertag | Bestellungen | Umfeld ±7 Tage, Mittel | Spanne |
|---|---:|---:|---|
| 1.1. Neujahr | 117 | 99.6 | 96 bis 103 |
| 29.5. Auffahrt | 129 | 139.9 | 128 bis 154 |
| 1.8. Bundesfeier | 161 | 153.9 | 133 bis 191 |
| 25.12. Weihnachten | 278 | 273.3 | 254 bis 304 |

Antwort an die Leiterin Kundendienst: «2025 lagen die Bestellungen an keinem der vier landesweiten Feiertage unter der Spanne der sieben Tage davor und danach. Für die Einsatzplanung zählt vor allem der Anstieg über das Jahr, von rund 108 Bestellungen je Tag im Januar auf 259 im Dezember.»

Vier Feiertage sind wenige Beobachtungen; die Aussage gilt für diese Daten. Auch die Wochentage unterscheiden sich kaum (158.0 bis 161.4 im Mittel).

### Typische Denkfehler

- Den fehlenden Tag mit 0 füllen und den Einbruch als Befund lesen.
- Mittelwerte über das Jahr vergleichen, obwohl die Reihe steigt.
- Einen Titel ohne Aussage («Bestellungen») und eine Achse ohne Einheit.

Lösungs-Notebook: [uebung-2_bestellungen-je-tag_loesung.ipynb](uebung-2_bestellungen-je-tag_loesung.ipynb)

</details>
