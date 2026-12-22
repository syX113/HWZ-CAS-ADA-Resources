# Anhalten oder warnen

Aufgabe: [tag05_python/kurzuebung-3_anhalten-oder-warnen.ipynb](../../tag05_python/kurzuebung-3_anhalten-oder-warnen.ipynb)

<details>
<summary><strong>Tipp 1</strong></summary>

Überlegen Sie bei jeder Auffälligkeit zuerst, was sie mit der Zahl in der Übersicht macht. Fehlt ein ganzer Tag, fehlt ein Teil, oder verschiebt sich der Umsatz um Rappen? Rechnen Sie dagegen, was Anhalten kostet: Die Geschäftsleitung sieht dann den Stand des Vortags.

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Lässt sich der Wert eindeutig korrigieren, wie beim Dezimalkomma, oder fehlt Information, wie bei einer leeren Datei oder einer Position ohne Bestellung? Und wie viele Zeilen eines Tages sind betroffen?

Zur Regel in Schritt 2: Die Bestellungen je Tag steigen von Januar bis Dezember auf mehr als das Doppelte. Eine feste Untergrenze passt deshalb nur zu einem Teil des Jahres, ein Vergleich mit den Vortagen wächst mit.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-Notebook: [kurzuebung-3_anhalten-oder-warnen_loesung.ipynb](kurzuebung-3_anhalten-oder-warnen_loesung.ipynb)

### Drei vertretbare Varianten (Schritt 1)

Die Varianten unterscheiden sich darin, was der Übersicht wichtiger ist. A hält sie möglichst aktuell, B schützt den Monatsabschluss, C hält nie an.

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

Variante A steht im Lösungs-Notebook. Die Pipeline hält nur an, wenn ein Tag ganz oder zu einem grossen Teil fehlt, 2025 also einzig am 12.2. Einzelfälle ändern den Tagesumsatz kaum: Positionen ohne Bestellung betrafen ausser am 12.2. höchstens 0.72 % der Positionen eines Tages, Bestellungen ohne Status höchstens zwei an einem Tag.

Variante B passt, wenn die Zahlen in den Monatsabschluss gehen, wo jede Position einer Bestellung zugeordnet sein und jede Bestellung einen Status haben muss. Dafür zeigt die Übersicht an 42 Tagen, etwa jedem neunten, den Stand des Vortags.

Variante C ist vertretbar, wenn die Übersicht der Orientierung dient. Der Hinweis muss dann neben der betroffenen Zahl stehen, und ein Tag ohne Bestelldatei erscheint als unvollständig, nicht mit einem Umsatz von 0. Bei 42 Hinweisen im Jahr ist die Gefahr gross, dass der eine wichtige darunter übersehen wird.

Bei jeder Auffälligkeit anzuhalten, auch bei Dezimalkomma und Menge 0, brächte wenig. Die Übersicht stünde 2025 an 57 Tagen still, an 15 davon wegen eines Werts, der sich eindeutig korrigieren lässt oder den Umsatz nicht ändert.

### Regel für «deutlich weniger Bestellungen» (Schritt 2)

| Regel | Tage 2025 | davon ohne Grund |
|---|---:|---:|
| weniger als 80 Bestellungen | 1 | 0 |
| weniger als 100 Bestellungen | 11 | 10 |
| weniger als das Jahresmittel von 159.6 | 217 | 216 |
| weniger als 0.6 mal das Mittel der sieben Vortage | 1 | 0 |
| weniger als 0.75 mal das Mittel der sieben Vortage | 1 | 0 |
| weniger als 0.8 mal das Mittel der sieben Vortage | 4 | 3 |

Die feste Untergrenze 80 liegt knapp unter dem tiefsten Tag im Januar (83 Bestellungen). Im Dezember mit im Mittel 259.0 Bestellungen je Tag liesse sie eine Lieferung durch, der mehr als zwei Drittel fehlen. Das Jahresmittel schlägt umgekehrt von Januar bis Mai an jedem Tag an.

Der Anteil am Mittel der Vortage wächst mit. Mit 0.75 trifft er 2025 nur den 12.2., aber der 29.3., ein gewöhnlicher Tag, lag mit 75.3 % nur knapp darüber. 0.6 lässt mehr Abstand und übersieht dafür eine Lieferung, der ein Drittel der Bestellungen fehlt. Beide Werte sind vertretbar. Ausgangspunkt ist die Frage, welcher Ausfall die Zahlen spürbar verfälscht. Eine Schwelle, die nur so lange verschoben wird, bis sie 2025 genau den 12.2. trifft, sagt über das nächste Jahr wenig aus.

### Wann die Entscheidung wechselt (Schritt 3)

- Positionen ohne Bestellung: anhalten statt warnen, sobald mehr als 5 % der Positionen eines Tages betroffen sind oder die Zahlen in den Monatsabschluss gehen.
- Bestellung ohne Status: anhalten, wenn an einem Tag ein grosser Teil der Bestellungen betroffen ist, zum Beispiel mehr als 5 %. Dann stimmt auch die Stornoquote nicht mehr.
- Preis mit Dezimalkomma: anhalten, sobald ein Preis Punkt und Komma zugleich enthält, etwa `1.234,50`, denn dann ist die Korrektur nicht mehr eindeutig.

Die Bedingung muss sich prüfen lassen. «Wenn es viele sind» genügt nicht.

### Drei Sätze für die Leiterin Finanzen (Schritt 4)

«Jede Tageslieferung wird geprüft, bevor die Übersicht neu berechnet wird. Fehlt die Bestelldatei eines Tages oder kommen deutlich weniger Bestellungen als an den Vortagen, bleibt die Übersicht auf dem Stand des Vortags, bis die Lieferung geklärt ist, und ein Hinweis nennt den Grund. Kleinere Mängel wie eine Bestellung ohne Status betrafen 2025 zusammen weniger als ein Promille des Umsatzes; sie werden vermerkt, und die Übersicht erscheint wie gewohnt.»

Die Sätze sagen, was sie sieht und was es für ihre Zahlen bedeutet. Wörter wie Test, Pipeline oder DataFrame kommen nicht vor.

### Fürs Plenum (8 Minuten)

Zwei Gruppen mit verschiedenen Entscheidungen zeigen ihre Tabellen nebeneinander, danach liest eine dritte Gruppe ihre drei Sätze vor.

1. Bei welcher Auffälligkeit gingen die Entscheidungen auseinander, und welches Argument hat den Ausschlag gegeben?
2. Ab wie vielen Hinweisen im Jahr schaut niemand mehr hin?
3. Welche Bedingung aus Schritt 3 lässt sich als Data Test schreiben, und wie lautet sie?

</details>
