# Anhalten oder warnen

Aufgabe: [tag05_python/kurzuebung-3_anhalten-oder-warnen.ipynb](../../tag05_python/kurzuebung-3_anhalten-oder-warnen.ipynb)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Fragen Sie je Befund zuerst, was er mit der Zahl in der Übersicht macht: Fehlt ein ganzer Tag, fehlt ein Teil, oder verschiebt sich der Umsatz um Rappen? Halten Sie daneben fest, was Anhalten kostet: Die Geschäftsleitung sieht dann den Stand des Vortags.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Zwei Fragen trennen die Befunde. Lässt sich der Wert eindeutig korrigieren, wie beim Dezimalkomma, oder fehlt Information, wie bei einer leeren Datei oder einer Position ohne Bestellung? Und wie gross ist der Umfang, gemessen an einem Tag? Für die Regel in Schritt 2: Die Bestellungen je Tag wachsen von Januar bis Dezember auf mehr als das Doppelte. Eine feste Untergrenze passt deshalb nie für das ganze Jahr, ein Vergleich mit den Vortagen wächst mit.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Mögliche Lösungen

Es gibt mehrere vertretbare Lösungen. Sie unterscheiden sich darin, was der Übersicht wichtiger ist: aktuell zu sein oder vollständig.

| Befund | A · aktuelle Übersicht | B · Monatsabschluss | C · nie anhalten |
|---|---|---|---|
| Bestelldatei leer | anhalten | anhalten | warnen, Tag unvollständig |
| Positionen ohne Bestellung | warnen; ab 5 % anhalten | anhalten | warnen |
| Bestellung ohne Status | warnen | anhalten | warnen |
| Preis mit Dezimalkomma | ins Log schreiben | ins Log schreiben | ins Log schreiben |
| Menge 0 | ins Log schreiben | ins Log schreiben | ins Log schreiben |
| deutlich weniger Bestellungen | anhalten | anhalten | warnen |

| Folge 2025 | A | B | C |
|---|---:|---:|---:|
| Tage angehalten | 1 | 42 | 0 |
| Tage mit Hinweis | 41 | 0 | 42 |

- **A** ist die Lösung im Notebook. Die Pipeline hält nur an, wenn ein Tag ganz oder zu einem grossen Teil fehlt; 2025 war das einzig der 12.02. Einzelfälle ändern den Tagesumsatz kaum: Positionen ohne Bestellung betrafen ausser am 12.02. höchstens 0.72 % der Positionen eines Tages, Bestellungen ohne Status höchstens zwei an einem Tag.
- **B** passt, wenn die Zahlen in den Monatsabschluss gehen. Dort muss jede Position einer Bestellung zugeordnet sein und jede Bestellung einen Status haben; lieber einen Tag später als eine Zahl, die nachträglich korrigiert wird. Der Preis: An 42 Tagen, also etwa jedem neunten, zeigt die Übersicht den Stand des Vortags.
- **C** ist vertretbar, wenn die Übersicht der Orientierung dient und die übrigen Zahlen des Tages wichtiger sind als ein fehlender Teil. Dann muss der Hinweis neben der betroffenen Zahl stehen, und ein Tag ohne Bestelldatei erscheint als unvollständig, nicht mit einem Umsatz von 0.

### Regel für «deutlich weniger Bestellungen»

| Regel | Tage 2025 | davon ohne Grund |
|---|---:|---:|
| weniger als 80 Bestellungen | 1 | 0 |
| weniger als 100 Bestellungen | 11 | 10 |
| weniger als das Jahresmittel von 159.6 | 217 | 216 |
| weniger als 0.6 mal das Mittel der sieben Vortage | 1 | 0 |
| weniger als 0.75 mal das Mittel der sieben Vortage | 1 | 0 |
| weniger als 0.8 mal das Mittel der sieben Vortage | 4 | 3 |

Eine feste Untergrenze passt nur zu einem Teil des Jahres. 80 liegt knapp unter dem tiefsten Tag im Januar (83 Bestellungen) und lässt im Dezember, bei im Mittel 259.0 Bestellungen je Tag, eine Lieferung mit weniger als einem Drittel der üblichen Bestellungen durch. Das Jahresmittel als Untergrenze schlägt an jedem Tag von Januar bis Mai an.

Der Anteil am Mittel der Vortage wächst mit. Mit 0.75 trifft er 2025 nur den 12.02.; der knappste gewöhnliche Tag, der 29.03., lag mit 75.3 % aber nur knapp darüber. 0.6 lässt mehr Abstand und übersieht dafür eine Lieferung, der ein Drittel der Bestellungen fehlt. Beide Werte sind vertretbar, wenn die Begründung das nennt.

### Kipppunkte, die sich prüfen lassen

- Positionen ohne Bestellung: warnen, solange es Einzelfälle sind; anhalten ab 5 % der Positionen eines Tages, oder sobald die Zahlen in den Monatsabschluss gehen.
- Bestellung ohne Status: warnen, solange es Einzelfälle sind; anhalten, wenn an einem Tag ein grosser Teil der Bestellungen ohne Status kommt, weil dann auch die Stornoquote nicht mehr stimmt.
- Preis mit Dezimalkomma: ins Log schreiben, solange die Korrektur eindeutig ist; anhalten, sobald ein Preis Punkt und Komma zugleich enthält, etwa `1.234,50`.

### Kriterien einer guten Antwort

- Die Entscheidung folgt aus der Wirkung auf die Zahl, die jemand liest, nicht aus der Art des Fehlers.
- Korrigierbare Befunde werden anders behandelt als fehlende Information.
- Jede Schwelle ist eine Zahl und an den Daten 2025 geprüft: wie oft angeschlagen, wie oft ohne Grund, wie knapp gewöhnliche Tage lagen.
- Der Kipppunkt ist eine prüfbare Bedingung, nicht «wenn es viele sind».
- Die drei Sätze sagen, was die Leserin sieht und was es für ihre Zahlen bedeutet, ohne Wörter wie Test, Pipeline oder DataFrame.

Drei Sätze, die diese Kriterien erfüllen: Jede Tageslieferung wird geprüft, bevor die Übersicht neu berechnet wird. Fehlt die Bestelldatei eines Tages oder kommen deutlich weniger Bestellungen als an den Vortagen, bleibt die Übersicht auf dem Stand des Vortags, bis die Lieferung geklärt ist, und ein Hinweis nennt den Grund. Kleinere Mängel wie eine Bestellung ohne Status betrafen 2025 zusammen weniger als ein Promille des Umsatzes; sie werden vermerkt, und die Übersicht erscheint wie gewohnt.

### Typische Denkfehler

- «Jeder Befund ist ein Fehler, also anhalten.» Die Pipeline hätte 2025 an 57 Tagen den Stand des Vortags gezeigt, an 15 davon nur wegen eines Dezimalkommas oder einer Menge 0.
- «Ein Hinweis genügt immer.» Wer an 42 Tagen im Jahr einen Hinweis sieht, liest ihn bald nicht mehr, auch nicht am Tag, an dem eine ganze Bestelldatei fehlt.
- «Die Schwelle wird angepasst, bis 2025 genau der 12.02. anschlägt.» Die Schwelle folgt aus der Frage, welcher Ausfall die Zahlen spürbar verfälscht; die Daten 2025 zeigen danach, wie oft sie ohne Grund angeschlagen hätte.
- «Das Dezimalkomma ist ein Datenfehler, also wird angehalten.» Der Wert ist eindeutig; die Pipeline korrigiert ihn und zählt die Fälle.

### Leitfragen für die Besprechung

Besprechung im Plenum, 8 Minuten. Zwei Gruppen mit verschiedenen Entscheidungen zeigen ihre Tabellen nebeneinander; danach liest eine dritte Gruppe ihre drei Sätze vor.

1. Bei welchem Befund gingen die Entscheidungen auseinander, und welches Argument hat in Ihrer Gruppe entschieden?
2. An wie vielen Tagen 2025 hätte Ihre Regel angeschlagen, und an wie vielen davon ohne Grund? Ab wie vielen Hinweisen im Jahr liest niemand mehr hin?
3. Welcher Kipppunkt lässt sich als Data Test schreiben, und wie lautet die Bedingung?
4. Versteht die Leiterin Finanzen Ihre drei Sätze ohne Rückfrage?

Lösungs-Notebook: [kurzuebung-3_anhalten-oder-warnen_loesung.ipynb](kurzuebung-3_anhalten-oder-warnen_loesung.ipynb)

</details>
