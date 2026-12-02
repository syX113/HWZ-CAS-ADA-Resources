# Lagerbestand sortieren

Aufgabe: [tag03_computing_cloud/uebung-3_lagerbestand-sortieren.md](../../tag03_computing_cloud/uebung-3_lagerbestand-sortieren.md)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Das Werkzeug liest zuerst den Footer. Eine Row Group darf es nur überspringen,
wenn der gesuchte Wert sicher ausserhalb von kleinstem und grösstem Wert liegt.
Von den übrigen Row Groups liest es nur die Spalten, die die Abfrage braucht.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Q1 braucht `datum`, `lager_id` und `bestand`, Q2 braucht `datum`, `artikel_id`
und `bestand`. Zu Frage 3: Die Datei ist nach Datum sortiert. Wie oft steht
derselbe Wert direkt hintereinander, in `datum` und in `artikel_id`?

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

- Q1 liest nur Row Group 12 und darin die Spalten `datum`, `lager_id` und
  `bestand`. Q2 muss alle zwölf Row Groups lesen, je mit `datum`, `artikel_id`
  und `bestand`, also fast die ganze Datei.
- Empfehlung: Vorschlag B, eine zweite Kopie nach Artikel sortiert. Sie kostet
  zusätzlichen Storage, einen zweiten Schreiblauf und die Sorge, dass beide
  Kopien übereinstimmen. A verschiebt das Problem zu Q1, C erzeugt 4'993 kleine
  Dateien.
- `datum` ist klein, weil derselbe Wert 4'993-mal hintereinander steht.
  `artikel_id` wechselt in jeder Zeile. Mit Vorschlag A kehrt sich das um.

### Begründung

#### 1. Was die Abfragen lesen

| | Q1 Stichtag 31.12. | Q2 Verlauf A00005 |
|---|---|---|
| Row Groups | 12 | 1 bis 12 |
| Spalten | `datum`, `lager_id`, `bestand` | `datum`, `artikel_id`, `bestand` |
| gelesen | rund 190 KB, 3.6 % der Datei | rund 4'374 KB, 82.8 % der Datei |
| Ergebnis | 10 Zeilen | 357 Zeilen |

Die Mengen in KB zeigen nur die Grössenordnung; die Aufgabe verlangt sie nicht.

- Q1: Die Row Groups 1 bis 11 enden vor dem 31.12. Die Statistik von `datum`
  lässt sie weg (Predicate Pushdown), und `artikel_id` wird gar nicht gelesen
  (Column Pruning).
- Q2: A00005 liegt in jedem Bereich A00005 bis A29120, also kommt jede Row Group
  in Frage. Die Statistik von `artikel_id` nützt nichts, weil jede Row Group
  alle Artikel enthält. Gespart wird nur die Spalte `lager_id`.
- Der Einkauf stellt Q2 jeden Morgen für einige hundert Artikel. Jede dieser
  Abfragen liest fast die ganze Datei.

#### 2. Empfehlung

- **B, empfohlen**: Die Kopie nach Artikel fasst die Zeilen eines Artikels in
  einer Row Group zusammen. Q2 liest dann eine von zwölf Row Groups, Q1 liest
  weiterhin nur die Dezember-Row Group der bisherigen Datei. Der Preis:
  zusätzlicher Storage, ein zweiter Schreiblauf jede Nacht, und beide Kopien
  müssen aus demselben Lauf stammen, damit sie übereinstimmen. Wer abfragt, muss
  wissen, welche Kopie zu welcher Frage gehört.
- **A**: Nach Artikel sortiert enthält jede Row Group einen Bereich von Artikeln
  über das ganze Jahr. Q2 wird schnell, aber Q1 muss nun alle zwölf Row Groups
  lesen, weil jede alle Tage enthält. Das wäre vertretbar, wenn Q1 selten liefe.
  Hier laufen beide Abfragen jeden Morgen.
- **C**: 4'993 Dateien mit je 357 Zeilen sind viele kleine Dateien (Small
  Files). Q2 öffnet eine Datei, Q1 aber alle 4'993.

Eine Datei kann nur nach einer Reihenfolge sortiert sein. Brauchen zwei häufige
Abfragen verschiedene Reihenfolgen, hilft nur eine zweite Kopie oder ein Table
Format, das mehrere Spalten zusammen berücksichtigt (Clustering).

Zur Grössenordnung: Die Kopie nach Artikel ist mit rund 772 KB deutlich kleiner
als die Datei nach Datum mit 5'280 KB, weil dann auch `artikel_id`, `lager_id`
und `bestand` lange gleiche oder ähnliche Folgen bilden.

#### 3. Grösse der Spalten

Parquet speichert jede Ausprägung einmal in einem Dictionary und je Zeile nur
deren Nummer (Dictionary Encoding). Gleiche Nummern direkt hintereinander fasst
es zu einem Eintrag mit Wiederholungszahl zusammen (Run Length Encoding).

- `datum`: Die Datei ist nach Datum sortiert. Jedes Datum steht 4'993-mal
  hintereinander, je Row Group bleiben rund 30 Einträge.
- `artikel_id`: Der Wert wechselt in jeder Zeile, es gibt keine Wiederholungen
  hintereinander. Jede Zeile braucht ihre eigene Nummer.
- Mit Vorschlag A kehrt sich das um: Jeder Artikel steht 357-mal hintereinander,
  das Datum wechselt in jeder Zeile. `artikel_id` schrumpft dann auf rund 46 KB,
  `datum` wächst auf rund 480 KB.

### Typische Denkfehler

- «Parquet liest nur, was die Abfrage braucht.» Das gilt für Spalten. Ob Row
  Groups wegfallen, hängt an der Sortierung.
- Einen Filter für eine Ersparnis halten. Q2 filtert auf einen Artikel und liest
  trotzdem fast die ganze Datei.
- Nach jedem Merkmal partitionieren, nach dem gefiltert wird. Bei 4'993 Artikeln
  entstehen viele kleine Dateien.

</details>
