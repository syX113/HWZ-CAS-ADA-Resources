# Lagerbestand in Chunks

Aufgabe: [tag06_data_engineering/zusatz_lagerbestand-in-chunks.ipynb](../../tag06_data_engineering/zusatz_lagerbestand-in-chunks.ipynb)

<details>
<summary><strong>Tipp 1</strong></summary>

Ein Artikel liegt an zwei aufeinanderfolgenden Tagen mit je 100 Stück im Lager. Wie viele Stück sind das? Und was ergibt die Summe über beide Tage?

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Ein Chunk endet nach `chunksize` Zeilen, auch mitten in einem Tag. Zählen Sie in Variante B die Zeilen für den Januar und die Tage, die doppelt vorkommen.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-Notebook: [zusatz_lagerbestand-in-chunks_loesung.ipynb](zusatz_lagerbestand-in-chunks_loesung.ipynb)

Am 31.12.2025 liegen 79'024 Stück im Lager. Der durchschnittliche Tagesbestand beträgt 69'543.73 Stück, gerechnet über die 357 Tage mit Daten.

### Die Summe des Kollegen (Abschnitt 1)

24'827'111 ist die Summe über 1'782'501 Zeilen und 357 Tage und hat keine fachliche Bedeutung. Dasselbe Stück zählt an jedem Tag erneut, an dem es im Lager liegt. Über Artikel und Lager darf man den Bestand summieren, über die Zeit nicht. Solche Kennzahlen heissen semi-additiv; über die Zeit sind nur ein Stichtag oder ein Durchschnitt sinnvoll.

### In Chunks lesen (Abschnitt 2)

Variante A ist richtig. In Variante B liefert jeder Tag, der über eine Chunk-Grenze reicht, zwei Teilsummen. Der Januar hat dann 34 statt 31 Zeilen, drei Tage kommen doppelt vor, und der Durchschnitt sinkt von 59'884.61 auf 54'600.68. Das zweite `groupby` in Variante A setzt die Teile eines Tages wieder zusammen.

Ob der Fehler auftritt, hängt von `chunksize` ab. Mit Testdaten, die in einen einzigen Chunk passen, bleibt er unentdeckt.

### Die fehlenden Tage (Abschnitt 3)

| Umgang mit den fehlenden Tagen | Durchschnitt |
|---|---:|
| nur Tage mit Daten (357) | 69'543.73 |
| Vortag übernehmen | 69'528.24 |
| fehlende Tage als 0 | 68'019.48 |

Es fehlen der 3. und 4. Februar, der 17. März, der 6. April, der 20. Juli, der 9. September, der 24. November und der 8. Dezember. Die ersten beiden Möglichkeiten sind vertretbar und liegen nah beieinander; welche gewählt wurde, gehört in die Angaben an die Versicherung. Sicher falsch ist «fehlende Tage als 0», denn ein fehlender Abzug heisst nicht, dass das Lager leer war.

### Nur lesen, was gebraucht wird (Abschnitt 4)

Für den Stichtag genügen die Dezemberdatei und zwei Spalten. Das braucht 4 MB statt 91 MB Arbeitsspeicher und ist rund zehnmal schneller. Die genauen Zeiten hängen vom Rechner ab.

### Zum Weiterdenken (Abschnitt 5)

1. Bei 50-mal so vielen Zeilen bräuchte das vollständige Einlesen rund 4.5 GB. Auf einem Laptop mit 8 GB wird das knapp, weil Betriebssystem und andere Programme mitlaufen. Das Lesen in Chunks braucht unabhängig von der Dateigrösse nur Platz für einen Chunk und eine Zeile je Tag.
2. Monatsdateien passen zu Fragen nach einem Zeitraum, etwa Stichtag oder Monatsdurchschnitt. Für die Frage nach einem Artikel über das ganze Jahr muss jede Datei gelesen werden. Wird diese Frage oft gestellt, lohnt sich eine Partitionierung nach Artikelgruppe oder ein spaltenorientiertes Format wie Parquet, das beim Lesen filtern kann.

</details>
