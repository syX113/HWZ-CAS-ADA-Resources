# Reflexion 1: Grain beurteilen

Aufgabe: [tag08_datenplattform/reflexion-1_grain-beurteilen.md](../../tag08_datenplattform/reflexion-1_grain-beurteilen.md)

<details>
<summary><strong>Tipp 1</strong></summary>

Gehen Sie von den vier Fragen aus: Welche Spalte muss eine Zeile tragen, damit sich die Frage beantworten lässt? Was im Grain fehlt, lässt sich später aus der Fact Table nicht mehr zurückgewinnen.

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Variante T hat 575 Zeilen weniger als B. Wie viele Besucher stehen hinter einer Zeile von T, und wie viele müssten es nach der Regel aus Tag 4 sein, damit eine Zelle als ausreichend verdichtet gilt? Verschiedene Besucher lassen sich nicht über Zeilen summieren: Wer an zwei Tagen kommt, steht in zwei Zeilen.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Vertretbar sind B, E oder B mit einem zusätzlichen Aggregat. T beantwortet nur eine der vier Fragen und spart weder Platz noch Einstufung.

### Vier Fragen, drei Varianten (Aufgabe 1)

| Mögliche Frage an Tag 15 | E | B | T |
|---|---|---|---|
| Ansichten nach Kundensegment | ja | ja | nein |
| Ansichten je Stunde des Tages | ja | nein | nein |
| Ansichten je Monat und Kategorie | ja | ja | ja |
| verschiedene Besucher je Monat und Kategorie | ja | ja | nein |

Das Segment kommt über `kunde_sid` aus `dim_kunde`, in der Version am Tag der Ansicht, und T führt keinen `kunde_sid`. Ein Segment gibt es allerdings nur für angemeldete Besucher: 38.4 % der Ansichten (99'571 von 259'269) hängen am Platzhalter `-2`. Für die Stunde des Tages braucht es die Uhrzeit, die nur E führt.

Verschiedene Besucher zählt eine Query mit `COUNT(DISTINCT besucher_id)`, und diese Spalte fehlt in T. Teilsummen helfen dabei nicht weiter. Im Dezember hat Outerwear & Coats 999 verschiedene Besucher, die Summe der Tageswerte ergäbe 1'006. Im ganzen Jahr sind es 143'640, die Summe der Monatswerte ergäbe 155'338.

### Die Begründungen für Variante T (Aufgabe 2)

«Viel kleiner» stimmt nicht. T spart 575 Zeilen, 0.3 % von B. Fast jede Kombination aus Tag, Artikel und Kanal gehört schon zu einem einzigen Besucher: 183'198 der 183'767 Zeilen von T haben genau einen Besucher, keine hat mehr als drei. Ein gröberer Grain spart erst dann viel Platz, wenn viele Zeilen zusammenfallen.

«Nur noch intern» stimmt auch nicht. Nach dem Maximumprinzip erbt T die Einstufung von `core.event`, also vertraulich. Tiefer eingestuft wird nur nach einer benannten Regel, etwa mindestens fünf Personen je Zelle (Tag 4, angewandt in Aufgabe 6.3), und keine Zeile von T erfüllt sie. Hinter einer typischen Zeile steht weiterhin eine einzelne Person, nur ohne Kennung. Erst die Verdichtung auf Monat und Kategorie erfüllt die Regel: 336 Zellen, die kleinste mit 9 Besuchern.

### Empfehlung (Aufgabe 3)

| Empfehlung | spricht dafür | anders entscheiden, wenn |
|---|---|---|
| B behalten | B beantwortet drei der vier Fragen, und der beschlossene Grain gilt weiter, ohne Änderung am Data Contract. | das Dashboard an Tag 15 nach Tageszeit, Reihenfolge oder Sessions fragt. Dann fehlt die Uhrzeit. |
| zu E wechseln | E beantwortet alle vier Fragen. Late Events werden neue Zeilen, bei der dritten Nachlieferung 967; in B sind es 589 neue und 377 geänderte. | keine Frage die Uhrzeit braucht und die Datenminimierung dagegen spricht, sie zu speichern, oder das Volumen um ein Vielfaches wächst. E hat 41 % mehr Zeilen als B. |
| B behalten, dazu ein Aggregat je Monat und Kategorie | B bleibt für interne Fragen. Das Aggregat führt die Zahl der Besucher je Zelle, erfüllt die Regel aus Tag 4 und darf intern werden. | eine Zelle unter fünf Besucher fällt, etwa bei einer neuen, kleinen Kategorie. |

Ein feinerer Grain beantwortet mehr Fragen, kostet aber Zeilen und speichert Angaben über Personen, die vielleicht keine Frage braucht. Zur Empfehlung gehört auch, was eine spätere Änderung kostet. Nach Sprint 3 ist ein anderer Grain ein Breaking Change: `contract_version` von `fakt_ansicht` steigt auf 2.0, die Fact Table wird neu aufgebaut, und die Query aus Aufgabe 6.1 muss angepasst werden.

### Prüfung in Snowflake

Nach Sprint 2a, im Core Layer. Erwartet werden nach allen drei Nachlieferungen 259'269, 184'342 und 183'767, vor der dritten 258'302, 183'753 und 183'203. Die zweite Query liefert 183'767 Zellen, davon 0 mit fünf oder mehr Besuchern, höchstens 3.

```sql
SELECT COUNT(*)                                              AS rows_per_view,
       COUNT(DISTINCT datum, besucher_id, artikel_id, kanal) AS rows_current_grain,
       COUNT(DISTINCT datum, artikel_id, kanal)              AS rows_without_visitor
FROM core.event
WHERE typ = 'ansicht' AND ist_vor_ladeschnitt;

SELECT COUNT(*)                       AS cells,
       SUM(IFF(visitors >= 5, 1, 0))  AS cells_with_five_or_more,
       MAX(visitors)                  AS max_visitors
FROM (SELECT datum, artikel_id, kanal, COUNT(DISTINCT besucher_id) AS visitors
      FROM core.event
      WHERE typ = 'ansicht' AND ist_vor_ladeschnitt
      GROUP BY datum, artikel_id, kanal);
```

### Fürs Plenum

Zwei Paare mit verschiedenen Empfehlungen stellen vor, die anderen sagen, welches Kriterium sie anders gewichten.

1. Was gibt jede Empfehlung auf?
2. Bei welchen Daten würde T viel Platz sparen?
3. Was kostet dieselbe Änderung nach Sprint 3, und wen trifft sie?

</details>
