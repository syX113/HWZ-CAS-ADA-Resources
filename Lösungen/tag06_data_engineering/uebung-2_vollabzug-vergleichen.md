# Vollabzug vergleichen

<details>
<summary>Tipp 1</summary>

Welche Spalte unterscheidet sich zwischen zwei Abzügen bei jedem Kunden, auch wenn sich
am Kunden selbst nichts geändert hat?

</details>

<details>
<summary>Tipp 2</summary>

`HASH_COLUMNS` soll nur Spalten enthalten, die den Kunden beschreiben, nicht die
Lieferung. Eine Liste wie
`[column for column in march.columns if column not in (KEY, "abzug")]` erfüllt das.

</details>

<details>
<summary>Lösung</summary>

**Ergebnis.** Zwischen dem 15. März und dem 15. Juli 2025 sind 6'331 Kunden eingefügt,
10'782 geändert und 0 gelöscht.

**Fehlerquelle 1, Herkunftsangabe in der Prüfsumme.** Die Spalte `abzug` nennt das Datum
des Abzugs und ist in jedem Abzug anders. Mit ihr unterscheidet sich die Prüfsumme bei
allen 81'195 gemeinsamen Kunden. Herkunftsangaben beschreiben die Lieferung, nicht den
Kunden, und gehören nie in die Prüfsumme.

**Fehlerquelle 2, doppelte Kundennummern.** Im März stehen 37, im Juli 38 Kunden doppelt
im Abzug, die zweite Zeile jeweils mit dem Namen in Grossbuchstaben. Ohne eindeutigen
Business Key lässt sich keine Zeile ihrem Gegenstück zuordnen; `compare` bricht deshalb
mit einer Meldung ab. Behalten wird die erste Zeile, weil die zweite eine fehlerhafte
Kopie ist.

**Was sich geändert hat.** Die geänderten Kunden unterscheiden sich im Segment (10'665)
und im Ort (132). Diese beiden Attribute historisiert die Übung «Umsatz mit Neukunden».

**Gelöschte Kunden.** Ein Vollabzug enthält alle bis dahin angelegten Kunden. Fehlt ein
Kunde, ist das entweder eine Löschung in der Quelle oder ein unvollständiger Abzug. Die
Kernschicht sollte ihn nicht löschen, sondern als «nicht mehr geliefert» markieren und
den Fall klären. Löschungen erkennt nur der Vergleich von Vollabzügen; eine
Änderungslieferung enthält gelöschte Sätze nicht.

**Typische Denkfehler**

- «Eine Prüfsumme über alle Spalten ist am sichersten.» Sie meldet dann jede technische
  Änderung als fachliche.
- «`drop_duplicates` löst das.» Erst nach einem Blick auf die Dubletten ist klar, welche
  Zeile bleiben soll.
- «0 gelöscht heisst, es wird nie gelöscht.» Es heisst nur, dass in diesem Zeitraum
  niemand gefehlt hat.

Vollständiger Lösungsweg mit Ausgaben:
[uebung-2_vollabzug-vergleichen_loesung.ipynb](uebung-2_vollabzug-vergleichen_loesung.ipynb)

</details>
