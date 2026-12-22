# Lagerbestand plausibilisieren

Aufgabe: [tag07_sql/uebung-3_lagerbestand.sql](../../tag07_sql/uebung-3_lagerbestand.sql)

<details>
<summary><strong>Tipp 1</strong></summary>

Ein Bestand beschreibt einen Zustand an einem Tag. Wenn am Montag 80 Stück im Lager liegen und am Dienstag dieselben 80, wie viele Stück lagen dann «Montag plus Dienstag» im Lager?

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Über Artikel und Lager darf man summieren, über die Zeit nicht (semi-additive Kennzahl). Verdichten Sie zuerst je Tag (CTE `daily_stock`). Danach wählen Sie einen Stichtag (`WHERE datum = DATE '2025-12-31'`) oder mitteln über die Tage (`AVG(stock)`).

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-SQL: [uebung-3_lagerbestand_loesung.sql](uebung-3_lagerbestand_loesung.sql)

24'827'111 ist die Summe von 357 Tagesbeständen und zählt jedes Stück so oft, wie es Tage im Lager lag. Auf die Kachel gehört der Bestand am Jahresende, 79'024 Stück, oder der durchschnittliche Tagesbestand, 69'543.73 Stück.

### Grain (Schritt 1)

LAGER.RAW.BESTAND hat eine Zeile je Tag, Artikel und Lager: 1'782'501 Zeilen und ebenso viele Kombinationen, über 357 Tage und 4'993 Artikel.

### Kachelzahl (Schritt 2)

24'827'111 geteilt durch 357 ergibt 69'543.73, den durchschnittlichen Tagesbestand. Das passt zur Mail des Leiters Logistik: Der höchste Tagesbestand des Jahres liegt bei 79'235 Stück.

### Zwei zulässige Kennzahlen (Schritt 3)

In die Lücken gehören `DATE '2025-12-31'` und `AVG(stock)`.

| Kennzahl | Wert | beantwortet |
|---|---:|---|
| Bestand am 31.12.2025 | 79'024 | Wie viel liegt am Jahresende im Lager? |
| durchschnittlicher Tagesbestand | 69'543.73 | Wie viel lag 2025 an einem typischen Tag im Lager? |

Auch Minimum und Maximum über die Tage sind zulässig. `AVG(bestand)` direkt auf der Raw-Tabelle mittelt dagegen über Artikel und Lager und ergibt rund 14 Stück je Artikel. An den Quartalsenden lagen 64'080, 69'261, 74'839 und 79'024 Stück im Lager, der Bestand ist über das Jahr also gewachsen. Der Durchschnitt allein zeigt das nicht.

### Tage ohne Daten (Schritt 4)

Es fehlen der 3.2., 4.2., 17.3., 6.4., 20.7., 9.9., 24.11. und 8.12.2025. An diesen Tagen hat die Tabelle keine Zeile, weil die Lieferung fehlt; leer war das Lager nicht. Eine Kachel «Bestand am Tag» zeigt dann «keine Daten» oder den letzten gelieferten Stand mit einem Hinweis darauf, aber keine 0. Aus demselben Grund teilt der Durchschnitt durch die 357 Tage mit Daten. Durch 365 geteilt wäre er rund 2 Prozent zu klein.

</details>
