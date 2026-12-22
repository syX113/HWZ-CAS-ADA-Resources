# Lagerbestand sortieren

Aufgabe: [tag03_computing_cloud/uebung-3_lagerbestand-sortieren.md](../../tag03_computing_cloud/uebung-3_lagerbestand-sortieren.md)

<details>
<summary><strong>Tipp 1</strong></summary>

Das Werkzeug liest zuerst den Footer. Eine Row Group darf es nur überspringen,
wenn der gesuchte Wert sicher ausserhalb von kleinstem und grösstem Wert liegt.
Von den übrigen Row Groups liest es nur die Spalten, die die Abfrage braucht.

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Q1 braucht `datum`, `lager_id` und `bestand`, Q2 braucht `datum`, `artikel_id`
und `bestand`. Zu Frage 3: Die Datei ist nach Datum sortiert. Wie oft steht
derselbe Wert direkt hintereinander, in `datum` und in `artikel_id`?

</details>

<details>
<summary><strong>Lösung</strong></summary>

### 1. Was die beiden Abfragen lesen

| | Q1 Stichtag 31.12. | Q2 Verlauf A00005 |
|---|---|---|
| Row Groups | 12 | 1 bis 12 |
| Spalten | `datum`, `lager_id`, `bestand` | `datum`, `artikel_id`, `bestand` |
| gelesen | rund 190 KB, 3.6 % der Datei | rund 4'374 KB, 82.8 % der Datei |
| Ergebnis | 10 Zeilen | 357 Zeilen |

Die Mengen in KB sind nur zur Einordnung angegeben, die Aufgabe verlangt sie nicht.

Für Q1 passt die Sortierung. Die Row Groups 1 bis 11 enden vor dem 31.12. und
fallen über die Statistik von `datum` weg (Predicate Pushdown). `artikel_id` kommt
in der Abfrage nicht vor und wird nicht gelesen (Column Pruning).

Für Q2 nützt sie nichts. Jede Row Group enthält alle Artikel, A00005 liegt also in
jedem Bereich A00005 bis A29120, und das Werkzeug muss alle zwölf lesen, obwohl die
Abfrage auf einen einzigen Artikel filtert. Gespart wird nur die Spalte
`lager_id`. Der Einkauf stellt diese Abfrage jeden Morgen für einige hundert
Artikel, und jede liest fast die ganze Datei.

### 2. Empfehlung: Vorschlag B

In der Kopie nach Artikel stehen die Zeilen eines Artikels in einer Row Group. Q2
liest dann eine von zwölf Row Groups, Q1 weiterhin nur den Dezember der bisherigen
Datei. Dafür braucht es zusätzlichen Storage und einen zweiten Schreiblauf jede
Nacht. Beide Kopien müssen aus demselben Lauf stammen, damit sie übereinstimmen,
und wer abfragt, muss wissen, welche Kopie zu welcher Frage gehört. Der Storage
fällt kaum ins Gewicht: Die Kopie ist mit rund 772 KB deutlich kleiner als die
Datei nach Datum mit 5'280 KB, weil dann auch `artikel_id`, `lager_id` und
`bestand` lange gleiche oder ähnliche Folgen bilden.

Mit Vorschlag A wird Q2 schnell, aber Q1 muss alle zwölf Row Groups lesen, weil
nun jede alle Tage enthält. Das wäre vertretbar, wenn Q1 selten liefe. Hier laufen
beide jeden Morgen.

Vorschlag C ergibt 4'993 Dateien mit je 357 Zeilen (Small Files). Q2 öffnet davon
eine, Q1 alle 4'993.

Eine Datei kann nur nach einer Reihenfolge sortiert sein. Brauchen zwei häufige
Abfragen verschiedene Reihenfolgen, bleibt eine zweite Kopie oder ein Table
Format, das mehrere Spalten zusammen berücksichtigt (Clustering).

### 3. Grösse der Spalten

Parquet speichert jede Ausprägung einmal in einem Dictionary und je Zeile nur
deren Nummer (Dictionary Encoding). Gleiche Nummern direkt hintereinander fasst
es zu einem Eintrag mit Wiederholungszahl zusammen (Run Length Encoding).

Weil die Datei nach Datum sortiert ist, steht jedes Datum 4'993-mal
hintereinander. Je Row Group bleiben davon rund 30 Einträge. `artikel_id` wechselt
dagegen in jeder Zeile, und jede Zeile braucht ihre eigene Nummer.

Mit Vorschlag A kehrt sich das um: Jeder Artikel steht 357-mal hintereinander, das
Datum wechselt in jeder Zeile. `artikel_id` schrumpft auf rund 46 KB, `datum`
wächst auf rund 480 KB.

</details>
