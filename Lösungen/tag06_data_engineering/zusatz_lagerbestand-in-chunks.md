# Lagerbestand in Chunks

Aufgabe: [tag06_data_engineering/zusatz_lagerbestand-in-chunks.ipynb](../../tag06_data_engineering/zusatz_lagerbestand-in-chunks.ipynb)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Ein Artikel liegt an zwei aufeinanderfolgenden Tagen mit je 100 Stück im Lager. Wie
viele Stück sind das? Und was ergibt die Summe über beide Tage?

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Ein Chunk endet nach `chunksize` Zeilen, nicht am Ende eines Tages. Zählen Sie in
Variante A die Zeilen für den Januar und die Tage, die doppelt vorkommen.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

Der Bestand am 31. Dezember 2025 beträgt 79'024 Stück. Für den Durchschnitt fehlen
acht Tage:

| Umgang mit den fehlenden Tagen | Durchschnitt |
|---|---:|
| nur Tage mit Daten (357) | 69'543.73 |
| Vortag übernehmen | 69'528.24 |
| fehlende Tage als 0 | 68'019.48 |

Vertretbar sind die ersten beiden; sie liegen nah beieinander. Die Wahl gehört in den
Bericht. Falsch ist «fehlende Tage als 0», denn ein fehlender Abzug heisst nicht, dass
das Lager leer war.

### Begründung

#### Die Summe des Kollegen

24'827'111 ist die Summe über 1'782'501 Zeilen und 357 Tage. Sie hat keine fachliche
Bedeutung. Der Bestand ist ein Stand an einem Tag; über Artikel und Lager darf man
summieren, über die Zeit nicht (semi-additive Kennzahl). Über die Zeit sind nur ein
Stichtag oder ein Durchschnitt sinnvoll.

#### In Chunks lesen

Variante B ist richtig. In Variante A liefert jeder Tag, der über eine Chunk-Grenze
reicht, zwei Teilsummen. Der Januar hat dann 34 statt 31 Zeilen, drei Tage kommen
doppelt vor, der Durchschnitt sinkt von 59'884.61 auf 54'600.68. Das zweite `groupby`
in Variante B fügt die Teile wieder zusammen. Ob der Fehler auftritt, hängt von
`chunksize` ab; mit kleinen Testdaten bleibt er unentdeckt.

#### Die fehlenden Tage

Acht Tage haben keine Daten: 3. und 4. Februar, 17. März, 6. April, 20. Juli,
9. September, 24. November und 8. Dezember.

#### Nur lesen, was gebraucht wird

Für den Stichtag genügen die Dezemberdatei und zwei Spalten. Das braucht 4 MB statt
91 MB Arbeitsspeicher und ist rund zehnmal schneller. Die genauen Zeiten hängen vom
Rechner ab.

#### Hochrechnung

Bei 50-mal so vielen Zeilen bräuchte das vollständige Einlesen rund 4.5 GB. Das Lesen in
Chunks braucht unabhängig von der Dateigrösse nur Platz für einen Chunk und eine Zeile
je Tag.

#### Aufteilung der Dateien

Monatsdateien passen zu Fragen nach einem Zeitraum. Für die Frage nach einem Artikel
über das ganze Jahr muss jede Datei gelesen werden; dafür lohnt eine Partitionierung
nach Artikelgruppe oder ein spaltenorientiertes Format wie Parquet, das beim Lesen
filtern kann.

### Typische Denkfehler

- «Mehr Zeilen, mehr Bestand.» Die Zahl der Zeilen wächst mit jedem Tag, der Bestand
  nicht.
- «In Chunks lesen heisst, je Chunk ein Ergebnis.» Teilergebnisse müssen am Schluss
  je Tag noch einmal zusammengesetzt werden.

Vollständiger Lösungsweg mit Ausgaben:
[zusatz_lagerbestand-in-chunks_loesung.ipynb](zusatz_lagerbestand-in-chunks_loesung.ipynb)

</details>
