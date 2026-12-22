# Ein abgeschlossenes Quartal

Aufgabe: [tag07_sql/uebung-5_abgeschlossenes-quartal.sql](../../tag07_sql/uebung-5_abgeschlossenes-quartal.sql)

<details>
<summary><strong>Tipp 1</strong></summary>

Trennen Sie zwei Entscheidungen. Die Lesart legt fest, welches Segment eine Bestellung trägt: das Segment am Bestelltag oder das heutige. Die Bauform legt fest, wann gerechnet wird: bei jedem Abruf, einmal je Nacht oder einmal beim Abschluss. Jede Lesart lässt sich mit jeder Bauform verbinden.

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Eine View speichert die Query, nicht das Ergebnis. Vergleichen Sie in Schritt 2 die Spalten `view_in_april` und `segment_on_order_day`. Wo sie sich unterscheiden, kam ein Kunde erst nach dem Abschluss in einen Abzug. Für das Dashboard helfen zwei Fragen: Wie oft wird abgefragt, und wie aktuell muss das Ergebnis sein?

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-SQL: [uebung-5_abgeschlossenes-quartal_loesung.sql](uebung-5_abgeschlossenes-quartal_loesung.sql)

Für die Prämien gilt das Segment am Bestelltag, festgehalten beim Abschluss im April. Die Summe des Quartals hat sich seither nicht geändert, nur ihre Verteilung auf die Segmente.

### Dasselbe Quartal, viermal gelesen (Schritte 1 und 2)

| Segment | View im April | View im August | View im Dezember | am Bestelltag |
|---|---:|---:|---:|---:|
| geschaeft | 132'791.05 | 197'812.28 | 221'187.79 | 132'791.05 |
| grosskunde | 5'311.04 | 6'795.32 | 7'196.68 | 5'311.04 |
| neu | 137'086.06 | 0.00 | 0.00 | 137'086.06 |
| privat | 462'105.47 | 534'279.79 | 510'502.92 | 463'699.24 |
| UNBEKANNT | 1'910.77 | 317.00 | 317.00 | 317.00 |
| Summe | 739'204.39 | 739'204.39 | 739'204.39 | 739'204.39 |

a) Die Summe bleibt. Alle Lesarten verteilen dieselben 12'393 Positionen mit 739'204.39 CHF.

b) Die 137'086.06 CHF von «neu» wandern in die Segmente, die das CRM den 1'565 Kunden im Juli gibt: 99'992.67 CHF zu «privat» (1'433 Kunden), 36'884.44 CHF zu «geschaeft» (130) und 208.95 CHF zu «grosskunde» (einer). Ein Kunde bleibt «neu», seine einzige Position im Quartal hat den Wert 0.00. Bis Dezember verliert «privat» nochmals 23'776.87 CHF, vor allem an «geschaeft». Falsch gerechnet hat die View im August also nicht. Sie zeigt, wie viel die Kunden des heutigen Segments im ersten Quartal kauften.

c) Auch das Segment am Bestelltag aus DIM_KUNDE ist seit April nicht ganz gleich geblieben. 24 Kunden wurden erst vom 15.3. bis 28.3. erfasst und fehlen im Abzug vom 15.3. Ihre 36 Positionen mit 1'593.77 CHF zählten im April zu «UNBEKANNT», in der View wie in einer Dimension mit dem Stand vom April. Seit dem Abzug vom 15.7. beginnt ihre erste Version am Tag der Erfassung, und die Positionen zählen rückwirkend zu «privat». Welches Segment sie im März hatten, hat kein Abzug festgehalten.

Die 317.00 CHF bei «UNBEKANNT» stammen von 2 Kunden, die in keinem Abzug stehen.

### Antwort an das Controlling (Schritt 3)

Zum Beispiel:

1. Der Bericht rechnet bei jedem Aufruf neu und ordnet jeden Kauf dem Segment zu, das der Kunde heute hat, nicht dem, das er beim Kauf hatte.
2. Seit April führt die Kundenverwaltung fast alle 1'565 Neukunden des ersten Quartals in einem anderen Segment, meist als Privatkunden; ihr Umsatz von 137'086.06 CHF zählt deshalb heute dort, die Summe von 739'204.39 CHF bleibt gleich.
3. Für die Prämien gilt die Zahl vom Abschluss im April; wir legen sie als festen Stand ab, damit sie sich nicht mehr verändert.

Vertretbar ist auch, die 1'593.77 CHF der 24 spät erfassten Kunden nachträglich den Privatkunden zuzurechnen. Das Controlling muss dann entscheiden, ob es einen abgeschlossenen Stand korrigiert.

### Die beiden Berichte (Schritt 4)

| Bericht | Lesart | Bauform | anders, wenn |
|---|---|---|---|
| Quartalsabschluss | Segment am Bestelltag, Stand des Abschlusses | eingefrorene Tabelle je Abschluss | Nachträge in die Prämie sollen |
| Quartalsabschluss | Segment am Bestelltag aus DIM_KUNDE | View auf FAKT_BESTELLUNG und DIM_KUNDE | sich das Quartal nachträglich ändern kann |
| Dashboard Vertrieb | Segment am Bestelltag | Tabelle aus dem nächtlichen Ladelauf | der Stand des laufenden Tages nötig wird |
| Dashboard Vertrieb | Segment heute | View | der Result Cache selten trifft |

Beim Quartalsabschluss schreibt die eingefrorene Tabelle die Zahl einmal fest, etwa mit einer Spalte `abschluss_am`. Sie bleibt, was immer später geladen wird, und ein Nachtrag kommt als eigener Stand dazu. Die View braucht keine Kopie und keinen zusätzlichen Lauf, weil die Fact Table mit `kunde_sid` die Version am Bestelltag festhält. Spät erfasste Kunden, nachträgliche Stornierungen oder ein Neuaufbau der Fact Table verändern sie aber weiterhin. Nicht vertretbar ist die bisherige View mit dem neuesten Abzug, denn sie verteilt die Prämien mit jedem Abzug neu.

Beim Dashboard kommt es auf die Frage des Vertriebs an. Will er wissen, wie viel Umsatz Neukunden je Monat brachten, passt das Segment am Bestelltag. 40 Personen lesen jeden Morgen dasselbe Ergebnis, und der Stand des Vortags genügt, es reicht also, einmal je Nacht zu rechnen. Eine Dynamic Table mit einem TARGET_LAG von etwa einer Stunde lohnt sich erst, wenn das Ergebnis tagsüber nachgeführt werden muss; jeder Refresh kostet Warehouse-Zeit.

Will der Vertrieb wissen, wie viel die heutigen Geschäftskunden im Lauf des Jahres kauften, passt das heutige Segment. Bei rund 72'000 Zeilen genügt eine View: Die erste Query des Morgens rechnet, gleich lautende danach liefert der Result Cache ohne Warehouse. Setzen die 40 Personen verschiedene Filter oder wächst die Fact Table über Jahre, wird die Tabelle aus dem Ladelauf günstiger. Auf dem Dashboard muss dann stehen, dass es das heutige Segment zeigt, sonst weicht es für das erste Quartal ohne Erklärung vom Abschluss ab.

### Fürs Plenum (10 Minuten)

Zwei Paare lesen ihre drei Sätze vor, ein drittes Paar zeigt seine Entscheidung für beide Berichte. Die übrigen ergänzen nur, wo sie anders entschieden haben.

1. Welche der vier Spalten aus Schritt 2 ist falsch?
2. Hält DIM_KUNDE den Abschluss fest, und wer entscheidet über die 1'593.77 CHF der 24 spät erfassten Kunden?
3. Unter welcher Bedingung bauen Sie das Dashboard anders, und was kostet die andere Bauform?

</details>
