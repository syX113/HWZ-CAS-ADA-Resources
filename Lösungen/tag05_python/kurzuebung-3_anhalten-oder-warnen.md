# Anhalten oder warnen

Aufgabe: [tag05_python/kurzuebung-3_anhalten-oder-warnen.ipynb](../../tag05_python/kurzuebung-3_anhalten-oder-warnen.ipynb)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Fragen Sie bei jeder Auffälligkeit zuerst, was sie mit der Zahl in der Übersicht macht. Fehlt ein ganzer Tag, fehlt ein Teil, oder verschiebt sich der Umsatz um Rappen? Halten Sie daneben fest, was Anhalten kostet: Die Geschäftsleitung sieht dann den Stand des Vortags.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Zwei Fragen trennen die Auffälligkeiten. Lässt sich der Wert eindeutig korrigieren, wie beim Dezimalkomma, oder fehlt Information, wie bei einer leeren Datei oder einer Position ohne Bestellung? Und wie gross ist der Umfang, gemessen an einem Tag? Für die Regel in Schritt 2 hilft ein Blick auf das Wachstum. Die Bestellungen je Tag steigen von Januar bis Dezember auf mehr als das Doppelte. Eine feste Untergrenze passt deshalb nie für das ganze Jahr, ein Vergleich mit den Vortagen wächst mit.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-Notebook: [kurzuebung-3_anhalten-oder-warnen_loesung.ipynb](kurzuebung-3_anhalten-oder-warnen_loesung.ipynb)

### Mögliche Lösungen

Es gibt mehrere vertretbare Lösungen. Sie unterscheiden sich darin, was der Übersicht wichtiger ist: aktuell zu sein oder vollständig. Variante A setzt auf eine aktuelle Übersicht, Variante B auf einen sauberen Monatsabschluss, Variante C hält nie an.

| Auffälligkeit | Variante A | Variante B | Variante C |
|---|---|---|---|
| Bestelldatei leer | anhalten | anhalten | warnen, Tag als unvollständig markiert |
| Positionen ohne Bestellung | warnen, ab 5 % anhalten | anhalten | warnen |
| Bestellung ohne Status | warnen | anhalten | warnen |
| Preis mit Dezimalkomma | ins Log schreiben | ins Log schreiben | ins Log schreiben |
| Menge 0 | ins Log schreiben | ins Log schreiben | ins Log schreiben |
| deutlich weniger Bestellungen | anhalten | anhalten | warnen |

| Folge 2025 | A | B | C |
|---|---:|---:|---:|
| Tage angehalten | 1 | 42 | 0 |
| Tage mit Hinweis | 41 | 0 | 42 |

Variante A steht im Lösungs-Notebook. Die Pipeline hält nur an, wenn ein Tag ganz oder zu einem grossen Teil fehlt. 2025 war das einzig am 12.2. der Fall. Einzelfälle ändern den Tagesumsatz kaum: Positionen ohne Bestellung betrafen ausser am 12.2. höchstens 0.72 % der Positionen eines Tages, Bestellungen ohne Status höchstens zwei an einem Tag.

Variante B passt, wenn die Zahlen in den Monatsabschluss gehen. Dort muss jede Position einer Bestellung zugeordnet sein und jede Bestellung einen Status haben. Lieber einen Tag später als eine Zahl, die nachträglich korrigiert werden muss. Dafür zeigt die Übersicht an 42 Tagen, also etwa jedem neunten, den Stand des Vortags.

Variante C ist vertretbar, wenn die Übersicht der Orientierung dient und die übrigen Zahlen des Tages wichtiger sind als ein fehlender Teil. Dann muss der Hinweis neben der betroffenen Zahl stehen, und ein Tag ohne Bestelldatei erscheint als unvollständig, nicht mit einem Umsatz von 0.

#### Regel für «deutlich weniger Bestellungen»

| Regel | Tage 2025 | davon ohne Grund |
|---|---:|---:|
| weniger als 80 Bestellungen | 1 | 0 |
| weniger als 100 Bestellungen | 11 | 10 |
| weniger als das Jahresmittel von 159.6 | 217 | 216 |
| weniger als 0.6 mal das Mittel der sieben Vortage | 1 | 0 |
| weniger als 0.75 mal das Mittel der sieben Vortage | 1 | 0 |
| weniger als 0.8 mal das Mittel der sieben Vortage | 4 | 3 |

Eine feste Untergrenze passt nur zu einem Teil des Jahres. 80 liegt knapp unter dem tiefsten Tag im Januar (83 Bestellungen) und lässt im Dezember, bei im Mittel 259.0 Bestellungen je Tag, eine Lieferung mit weniger als einem Drittel der üblichen Bestellungen durch. Das Jahresmittel als Untergrenze schlägt an jedem Tag von Januar bis Mai an.

Der Anteil am Mittel der Vortage wächst mit. Mit 0.75 trifft er 2025 nur den 12.2. Der knappste gewöhnliche Tag, der 29.3., lag mit 75.3 % aber nur wenig darüber. 0.6 lässt mehr Abstand und übersieht dafür eine Lieferung, der ein Drittel der Bestellungen fehlt. Beide Werte sind vertretbar, wenn die Begründung das nennt.

#### Bedingungen, unter denen die Entscheidung wechselt

- Positionen ohne Bestellung: warnen, solange es Einzelfälle sind, und anhalten ab 5 % der Positionen eines Tages oder sobald die Zahlen in den Monatsabschluss gehen.
- Bestellung ohne Status: warnen, solange es Einzelfälle sind, und anhalten, wenn an einem Tag ein grosser Teil der Bestellungen ohne Status kommt, weil dann auch die Stornoquote nicht mehr stimmt.
- Preis mit Dezimalkomma: ins Log schreiben, solange die Korrektur eindeutig ist, und anhalten, sobald ein Preis Punkt und Komma zugleich enthält, etwa `1.234,50`.

#### Woran man eine gute Antwort erkennt

- Die Entscheidung folgt aus der Wirkung auf die Zahl, die jemand liest, nicht aus der Art des Fehlers.
- Korrigierbare Auffälligkeiten werden anders behandelt als fehlende Information.
- Jede Schwelle ist eine Zahl und an den Daten 2025 geprüft: wie oft sie angeschlagen hätte, wie oft ohne Grund und wie knapp gewöhnliche Tage lagen.
- Die Bedingung für einen Wechsel lässt sich prüfen. «Wenn es viele sind» genügt nicht.
- Die drei Sätze sagen, was die Leserin sieht und was es für ihre Zahlen bedeutet, ohne Wörter wie Test, Pipeline oder DataFrame.

Drei Sätze, die das erfüllen: «Jede Tageslieferung wird geprüft, bevor die Übersicht neu berechnet wird. Fehlt die Bestelldatei eines Tages oder kommen deutlich weniger Bestellungen als an den Vortagen, bleibt die Übersicht auf dem Stand des Vortags, bis die Lieferung geklärt ist, und ein Hinweis nennt den Grund. Kleinere Mängel wie eine Bestellung ohne Status betrafen 2025 zusammen weniger als ein Promille des Umsatzes; sie werden vermerkt, und die Übersicht erscheint wie gewohnt.»

### Typische Denkfehler

- Jede Auffälligkeit gilt als Fehler, also wird angehalten. Die Pipeline hätte 2025 an 57 Tagen den Stand des Vortags gezeigt, an 15 davon nur wegen eines Dezimalkommas oder einer Menge 0.
- Ein Hinweis scheint immer zu genügen. Wer an 42 Tagen im Jahr einen Hinweis sieht, liest ihn bald nicht mehr, auch nicht am Tag, an dem eine ganze Bestelldatei fehlt.
- Die Schwelle wird angepasst, bis 2025 genau der 12.2. anschlägt. Die Schwelle folgt aber aus der Frage, welcher Ausfall die Zahlen spürbar verfälscht. Die Daten 2025 zeigen danach, wie oft sie ohne Grund angeschlagen hätte.
- Das Dezimalkomma gilt als Datenfehler, also wird angehalten. Der Wert ist aber eindeutig, die Pipeline korrigiert ihn und zählt die Fälle.

### Leitfragen für die Besprechung

Im Plenum, 8 Minuten. Zwei Gruppen mit verschiedenen Entscheidungen zeigen ihre Tabellen nebeneinander, danach liest eine dritte Gruppe ihre drei Sätze vor.

1. Bei welcher Auffälligkeit gingen die Entscheidungen auseinander, und welches Argument hat in Ihrer Gruppe entschieden?
2. An wie vielen Tagen 2025 hätte Ihre Regel angeschlagen, und an wie vielen davon ohne Grund? Ab wie vielen Hinweisen im Jahr schaut niemand mehr hin?
3. Welche Bedingung für einen Wechsel lässt sich als Data Test schreiben, und wie lautet sie?
4. Versteht die Leiterin Finanzen Ihre drei Sätze ohne Rückfrage?

</details>
