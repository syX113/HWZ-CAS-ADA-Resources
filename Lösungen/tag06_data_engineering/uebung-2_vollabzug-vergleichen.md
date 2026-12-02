# Vollabzug vergleichen

Aufgabe: [tag06_data_engineering/uebung-2_vollabzug-vergleichen.ipynb](../../tag06_data_engineering/uebung-2_vollabzug-vergleichen.ipynb)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Welche Spalte unterscheidet sich zwischen zwei Abzügen bei jedem Kunden, auch wenn sich
am Kunden selbst nichts geändert hat?

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

`HASH_COLUMNS` soll nur Spalten enthalten, die den Kunden beschreiben, nicht die
Lieferung. Eine Liste wie
`[column for column in march.columns if column not in (KEY, "abzug")]` erfüllt das.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

Zwischen dem 15.3. und dem 15.7.2025:

| Änderung | Kunden |
|---|---:|
| eingefügt | 6'331 |
| geändert | 10'782 |
| gelöscht | 0 |

### Begründung

#### Fehlerquelle 1: Herkunftsangabe im Hash

Die Spalte `abzug` nennt das Datum des Abzugs und ist in jedem Abzug anders. Mit ihr
unterscheidet sich der Hash bei allen 81'195 gemeinsamen Kunden. Herkunftsangaben
beschreiben die Lieferung, nicht den Kunden, und gehören nie in den Hash.

#### Fehlerquelle 2: doppelte Kundennummern

Im März stehen 37, im Juli 38 Kunden doppelt im Abzug, die zweite Zeile jeweils mit dem
Namen in Grossbuchstaben. Ohne eindeutigen Business Key lässt sich keine Zeile ihrem
Gegenstück zuordnen; `compare` bricht deshalb mit einer Meldung ab. Behalten wird nach
der Survivorship-Regel aus Teil 3 der Satz mit regulärer Schreibweise. `keep="first"`
trifft ihn hier nur, weil jede Kopie am Ende der Datei steht; eine Regel auf dem Namen
hängt nicht von dieser Reihenfolge ab.

#### Was sich geändert hat

Die geänderten Kunden unterscheiden sich im Segment (10'665) und im Ort (132). Für die
Herbstkampagne des CRM-Teams zählen vor allem die Segmentwechsel. Beide Attribute
historisiert die Übung «Umsatz mit Neukunden». Die 132 Änderungen im
Ort sind allerdings keine Umzüge: Jedes Mal ist der Ort in einem der beiden Abzüge
leer. Der Hash meldet jede Abweichung; ob sie fachlich eine Änderung ist, zeigt erst
der Blick auf die Werte. Tag 7 historisiert den Ort deshalb nicht.

#### Gelöschte Kunden

Ein Vollabzug enthält alle bis dahin angelegten Kunden. Fehlt ein Kunde, ist das
entweder eine Löschung in der Quelle oder ein unvollständiger Abzug. Der Core Layer
sollte ihn nicht löschen, sondern als «nicht mehr geliefert» markieren und den Fall
klären. Unter den Abzügen erkennt nur der Vergleich von Vollabzügen Löschungen; ein
inkrementeller Abzug enthält gelöschte Sätze nicht. Change Data Capture liefert
Löschungen als eigene Einträge.

### Typische Denkfehler

- «Ein Hash über alle Spalten ist am sichersten.» Er meldet dann jede technische
  Änderung als fachliche.
- «`drop_duplicates` löst das.» Erst nach einem Blick auf die Dubletten ist klar, welche
  Zeile bleiben soll.
- «0 gelöscht heisst, es wird nie gelöscht.» Es heisst nur, dass in diesem Zeitraum
  niemand gefehlt hat.

Vollständiger Lösungsweg mit Ausgaben:
[uebung-2_vollabzug-vergleichen_loesung.ipynb](uebung-2_vollabzug-vergleichen_loesung.ipynb)

</details>
