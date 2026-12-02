# Lagerbestand plausibilisieren

Aufgabe: [tag07_sql/uebung-3_lagerbestand.sql](../../tag07_sql/uebung-3_lagerbestand.sql)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Ein Bestand beschreibt einen Zustand an einem Tag. Wenn am Montag 80 Stück im Lager liegen und am Dienstag dieselben 80, wie viele Stück lagen dann «Montag plus Dienstag»?

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Über Artikel und Lager darf man summieren, über die Zeit nicht (semi-additive Kennzahl). Verdichten Sie zuerst je Tag (CTE `daily_stock`). Danach wählen Sie einen Stichtag (`WHERE datum = DATE '2025-12-31'`) oder mitteln über die Tage (`AVG(stock)`).

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-SQL: [uebung-3_lagerbestand_loesung.sql](uebung-3_lagerbestand_loesung.sql)

### Schritt 1: Grain

1'782'501 Zeilen und ebenso viele Kombinationen aus Tag, Artikel und Lager: eine Zeile je Tag, Artikel und Lager. Die Tabelle umfasst 357 Tage und 4'993 Artikel.

### Schritt 2: Die Kachelzahl

24'827'111 ist die Summe der 357 Tagesbestände. Geteilt durch 357 ergibt sich 69'543.73, der durchschnittliche Tagesbestand. Die Kachel zählt jedes Stück so oft, wie es Tage im Lager lag. Das passt zur Aussage des Leiters Logistik: Die Verteilzentren halten nie mehr als rund 80'000 Stück.

### Schritt 3: Zwei zulässige Kennzahlen

Lücken: `DATE '2025-12-31'` und `AVG(stock)`.

| Kennzahl | Wert | Frage, die sie beantwortet |
|---|---:|---|
| Bestand am 31.12.2025 | 79'024 | Wie viel liegt am Jahresende im Lager? |
| durchschnittlicher Tagesbestand | 69'543.73 | Wie viel lag 2025 an einem typischen Tag im Lager? |

Zum Vergleich die Quartalsenden: 64'080, 69'261, 74'839, 79'024. Der Bestand wächst über das Jahr.

### Schritt 4: Tage ohne Daten

Es fehlen 8 Tage: 3.2., 4.2., 17.3., 6.4., 20.7., 9.9., 24.11. und 8.12.2025. An diesen Tagen hat die Tabelle keine Zeile. Eine Kachel «Bestand am Tag» darf dort nicht 0 zeigen, denn das Lager war nicht leer, sondern die Lieferung fehlt. Sie zeigt «keine Daten» oder den letzten gelieferten Stand mit Kennzeichnung. Der Durchschnitt oben teilt durch die 357 Tage mit Daten, nicht durch 365.

### Typische Denkfehler

- SUM über die Zeit für eine Bestandsgrösse. Zulässig sind Stichtag, Durchschnitt, Minimum und Maximum.
- `AVG(bestand)` direkt auf der Raw-Tabelle: Das mittelt über Artikel und Lager und ergibt einen Bestand je Artikel und Lager, nicht je Tag.
- Fehlende Tage als 0 einrechnen. Der Durchschnitt über 365 Tage wäre um rund 2 Prozent zu klein.

</details>
