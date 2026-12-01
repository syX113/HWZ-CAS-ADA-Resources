# Leseweg vorhersagen

<details>
<summary>Tipp 1</summary>

Das Werkzeug liest zuerst den Footer. Eine Row Group darf es nur
überspringen, wenn der gesuchte Wert sicher ausserhalb von kleinstem und
grösstem Wert liegt. Von den übrigen Row Groups liest es nur die Spalten,
die die Abfrage braucht.

</details>

<details>
<summary>Tipp 2</summary>

Q1 braucht `datum`, `lager_id` und `bestand`. Q2 braucht `datum`,
`artikel_id` und `bestand`. Zu Frage 3: Die Datei ist nach Datum sortiert.
Wie oft steht derselbe Wert direkt hintereinander, in `datum` und in
`artikel_id`?

</details>

<details>
<summary>Lösung</summary>

**1. Lesewege**

| | Q1 Stichtag 31.12. | Q2 Verlauf A00005 |
|---|---|---|
| Row Groups | nur 12; die anderen enden vor dem 31.12. | alle 12; A00005 liegt in jedem Bereich A00005 bis A29120 |
| Column Chunks | `datum`, `lager_id`, `bestand` | `datum`, `artikel_id`, `bestand` |
| Menge | 0.7 + 75.7 + 113.3 ≈ 190 KB | 8.6 + 3'172.8 + 1'192.5 ≈ 4'374 KB |
| Anteil an 5'280 KB | 3.6 % | 82.8 % |
| bisherige CSV-Ablage | ganze Dezemberdatei: 652 KB übertragen, 3'735 KB entpacken und zerlegen | alle zwölf Dateien: 7'691 KB übertragen, 44'299 KB entpacken und zerlegen |
| Ergebnis | 10 Zeilen, zusammen 79'024 Stück | 357 Zeilen, eine je Tag mit Daten |

Dazu kommt bei beiden der Footer mit 5.5 KB. Q1 profitiert doppelt: Die
Statistik von `datum` lässt 11 Row Groups weg (Predicate Pushdown), und
`artikel_id` wird nicht gelesen (Column Pruning). Bei Q2 hilft nur das
Weglassen von `lager_id`. Die Statistik von `artikel_id` nützt nichts,
weil jede Row Group alle Artikel enthält.

**2. Parallele Leseaufträge**

Die Row Group ist die Einheit paralleler Leseaufträge. Q1: einer. Q2: bis
zu zwölf.

**3. Grösse der Column Chunks**

Parquet speichert jede Ausprägung einmal in einem Wörterbuch und je Zeile
nur deren Nummer (Dictionary Encoding). Gleiche Nummern direkt
hintereinander fasst es zu einem Eintrag zusammen (Run Length Encoding).

- `datum`: Die Datei ist nach Datum sortiert. Jedes Datum steht 4'993-mal
  hintereinander. Je Row Group bleiben rund 30 Einträge mit Wert und
  Wiederholungszahl, unter 1 KB.
- `artikel_id`: Der Wert wechselt in jeder Zeile, es gibt keine
  Wiederholungen hintereinander. Für 4'993 verschiedene Artikel braucht jede
  Nummer 13 Bit: 154'783 Zeilen × 13 Bit ≈ 250 KB, dazu das Wörterbuch.
- Zur Kontrolle `lager_id`: 10 Werte, 4 Bit je Zeile, 154'783 × 4 Bit
  ≈ 77 KB. Im Footer stehen 78.2 KB.

**4. Abhilfe für Q2**

- Eine zweite Kopie, nach `artikel_id` sortiert. Dann liegt A00005 in einer
  einzigen Row Group, Q2 liest rund ein Zwölftel. Preis: doppelter
  Speicher, ein zweiter Schreiblauf, zwei Kopien müssen übereinstimmen.
- Oder die eine Datei nach Artikel sortieren. Preis: Dann enthält jede Row
  Group alle Tage, und Q1 liest alles. Eine Datei kann nur nach einer
  Reihenfolge sortiert sein; die häufigste Abfrage entscheidet.
- Nicht nach Artikel partitionieren: 4'993 Dateien mit je 357 Zeilen,
  viele kleine Dateien.

**Typische Denkfehler**

- «Parquet liest nur, was die Abfrage braucht.» Das gilt für Spalten.
  Ob Row Groups wegfallen, hängt an der Sortierung.
- Einen Filter für eine Ersparnis halten. Q2 filtert auf einen Artikel und
  liest trotzdem 82.8 % der Datei.
- Die Datei für das Mass nehmen. Gelesen werden Column Chunks, nicht
  Dateien.

</details>
