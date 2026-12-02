# Ein abgeschlossenes Quartal

Aufgabe: [tag07_sql/uebung-5_abgeschlossenes-quartal.sql](../../tag07_sql/uebung-5_abgeschlossenes-quartal.sql)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Trennen Sie zwei Entscheidungen. Die Lesart legt fest, welches Segment eine Bestellung trägt: das Segment am Bestelltag oder das heutige. Die Bauform legt fest, wann gerechnet wird: bei jedem Abruf, einmal je Nacht oder einmal beim Abschluss. Jede Lesart lässt sich mit jeder Bauform verbinden.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Eine View speichert die Query, nicht das Ergebnis. Vergleichen Sie in Schritt 2 die Spalten `view_in_april` und `segment_on_order_day`. Wo sie sich unterscheiden, kam ein Kunde erst nach dem Abschluss in einen Abzug. Für das Dashboard helfen zwei Fragen: Wie oft wird abgefragt, und wie aktuell muss das Ergebnis sein?

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-SQL: [uebung-5_abgeschlossenes-quartal_loesung.sql](uebung-5_abgeschlossenes-quartal_loesung.sql)

### Was die Daten zeigen

Zu den drei Fragen in Schritt 1:

- a) Die Summe ändert sich nicht. Alle Lesarten verteilen dieselben 12'393 Positionen mit 739'204.39 CHF; es ändert sich nur die Verteilung auf die Segmente.
- b) Die 137'086.06 CHF von «neu» wandern in die Segmente, die das CRM den 1'565 Kunden im Juli gibt. Am 15.7. sind 1'433 von ihnen «privat» mit 99'992.67 CHF, 130 «geschaeft» mit 36'884.44 CHF und einer «grosskunde» mit 208.95 CHF. Ein Kunde bleibt «neu»; seine einzige Position im Quartal hat den Wert 0.00. Bis Dezember verliert «privat» nochmals 23'776.87 CHF, vor allem an «geschaeft».
- c) Die Lesart aus DIM_KUNDE bleibt nicht ganz unverändert. Für alle Kunden aus dem Abzug vom 15.3. zeigt DIM_KUNDE dasselbe Segment wie die View im April, denn neue Versionen beginnen erst am 15.7. und am 15.11., nach dem Quartal. 24 Kunden wurden aber erst vom 15.3. bis 28.3. erfasst und fehlen im Abzug vom 15.3. Ihre 36 Positionen vom 19.3. bis 31.3. mit 1'593.77 CHF waren im April «UNBEKANNT», in der View wie in einer Dimension mit dem Stand vom April. Seit dem Abzug vom 15.7. beginnt ihre erste Version am Tag der Erfassung, und die Positionen zählen rückwirkend zu «privat». Welches Segment diese Kunden im März hatten, hat kein Abzug festgehalten.

| Segment | View im April | View im August | View im Dezember | am Bestelltag |
|---|---:|---:|---:|---:|
| geschaeft | 132'791.05 | 197'812.28 | 221'187.79 | 132'791.05 |
| grosskunde | 5'311.04 | 6'795.32 | 7'196.68 | 5'311.04 |
| neu | 137'086.06 | 0.00 | 0.00 | 137'086.06 |
| privat | 462'105.47 | 534'279.79 | 510'502.92 | 463'699.24 |
| UNBEKANNT | 1'910.77 | 317.00 | 317.00 | 317.00 |
| Summe | 739'204.39 | 739'204.39 | 739'204.39 | 739'204.39 |

Die 317.00 CHF bei «UNBEKANNT» stammen von 2 Kunden, die in keinem Abzug stehen. Die Spalte «am Bestelltag» entspricht dem April bis auf die 1'593.77 CHF der spät erfassten Kunden.

Drei Sätze an das Controlling, als Beispiel:

1. Der Bericht rechnet bei jedem Aufruf neu und ordnet jeden Kauf dem Segment zu, das der Kunde heute hat, nicht dem, das er beim Kauf hatte.
2. Seit April führt die Kundenverwaltung fast alle 1'565 Neukunden des ersten Quartals in einem anderen Segment, meist als Privatkunden; ihr Umsatz von 137'086.06 CHF zählt deshalb heute dort, die Summe von 739'204.39 CHF bleibt gleich.
3. Für die Prämien gilt die Zahl vom Abschluss im April; wir legen sie als festen Stand ab, damit sie sich nicht mehr verändert.

Vertretbar ist auch ein dritter Satz wie «Für die Prämien gilt das Segment am Kauftag; damit zählen 1'593.77 CHF von 24 spät erfassten Kunden nachträglich zu den Privatkunden.» Er verlangt einen Entscheid, ob ein abgeschlossener Stand korrigiert wird.

### Mögliche Lösungen

#### Quartalsabschluss

| Antwort | Lesart | Bauform | anders, wenn |
|---:|---|---|---|
| 1 | Segment am Bestelltag, Stand des Abschlusses | eingefrorene Tabelle je Abschluss | Nachträge in die Prämie sollen |
| 2 | Segment am Bestelltag aus DIM_KUNDE | View auf FAKT_BESTELLUNG und DIM_KUNDE | sich das Quartal nachträglich ändern kann |

Antwort 1 schreibt die Zahl einmal beim Abschluss in eine Tabelle, etwa mit einer Spalte `abschluss_am`, und liest sie danach nur noch. Die Zahl für die Prämien bleibt, was immer später geladen wird. Anders entscheiden würde man, wenn das Controlling Nachträge wie die 1'593.77 CHF der 24 spät erfassten Kunden in die Prämie aufnehmen will. Dann kommt ein Nachtrag als eigener Stand dazu, und der erste Stand bleibt.

Antwort 2 braucht keine Kopie und keinen zusätzlichen Lauf. Die Fact Table hält mit `kunde_sid` die Version am Bestelltag fest; ein neuer Abzug verschiebt das erste Quartal nicht mehr. Sie taugt nicht mehr, sobald sich das Quartal nach dem Abschluss noch ändern kann: spät erfasste Kunden, nachträgliche Stornierungen, ein Neuaufbau der Fact Table. Dann braucht es Antwort 1.

Nicht vertretbar ist die bisherige View mit dem neuesten Abzug. Sie verteilt die Prämien mit jedem Abzug neu, im Dezember anders als im August.

#### Dashboard Vertrieb

| Antwort | Lesart | Bauform | anders, wenn |
|---:|---|---|---|
| 1 | Segment am Bestelltag | Tabelle aus dem nächtlichen Ladelauf | der Stand des laufenden Tages nötig wird |
| 2 | Segment heute | View | der Result Cache selten trifft |

Antwort 1 passt, wenn der Vertrieb fragt, wie viel Umsatz Neukunden je Monat brachten. 40 Personen lesen jeden Morgen dasselbe Ergebnis, und der Stand des Vortags genügt; also einmal je Nacht rechnen und oft lesen. Braucht der Vertrieb den Stand des laufenden Tages, wird es eine Dynamic Table mit einem TARGET_LAG von etwa einer Stunde; jeder Refresh kostet Warehouse-Zeit.

Antwort 2 passt, wenn der Vertrieb fragt, wie viel die heutigen Geschäftskunden im Lauf des Jahres kauften. Die Fact Table hat rund 72'000 Zeilen. Die erste Query des Morgens rechnet, gleich lautende Queries danach liefert der Result Cache ohne Warehouse. Setzen die 40 Personen verschiedene Filter, trifft der Cache selten; wächst die Fact Table über Jahre, wird die Tabelle aus dem Ladelauf günstiger.

Lesart und Bauform sind unabhängig: Antwort 1 liesse sich auch als View bauen, Antwort 2 als Tabelle. Eine Dynamic Table ist für den Stand des Vortags nicht nötig; sie lohnt sich erst, wenn das Ergebnis laufend aktuell sein muss.

### Kriterien einer guten Antwort

- Die drei Sätze sagen ohne Begriffe wie View, Abzug oder Type 2, was der Bericht tut, warum sich die Zahl ändert und welche Zahl für die Prämien gilt.
- Lesart und Bauform sind getrennt begründet: die Lesart mit der Frage des Berichts, die Bauform mit Häufigkeit, Aktualität und der Pflicht, einen Stand festzuhalten.
- Die Bedingung für eine andere Entscheidung lässt sich prüfen, etwa «der Vertrieb braucht den Stand des laufenden Tages», nicht «wenn es zu teuer wird».
- Die Antwort sieht, dass sich auch das Segment am Bestelltag nachträglich bewegt, und nennt, wer über Nachträge zum Abschluss entscheidet.
- Zeigt das Dashboard das heutige Segment, steht das auf dem Dashboard. Sonst weicht es für das erste Quartal ohne Erklärung vom Abschluss ab.

### Typische Denkfehler

- Die Zahl vom August für falsch halten. Sie beantwortet eine andere Frage: wie viel die Kunden des heutigen Segments im ersten Quartal kauften.
- Annehmen, die Summe habe sich geändert. Sie bleibt bei 739'204.39 CHF; nur die Verteilung wandert.
- Type 2 für einen eingefrorenen Stand halten. DIM_KUNDE hält Versionen fest, aber spät erfasste Kunden, nachträgliche Stornierungen und ein Neuaufbau der Fact Table ändern das Ergebnis weiterhin.
- Eine View für einen Bericht mit festem Stand halten. Sie speichert nur die Query und rechnet bei jedem Abruf mit den Daten von heute.
- Für das Dashboard eine Dynamic Table wählen, weil sie sich selbst nachführt. Jeder Refresh kostet Warehouse-Zeit, und für den Stand des Vortags genügt der nächtliche Ladelauf.

### Leitfragen für die Besprechung

Zwei Paare lesen ihre drei Sätze vor, ein drittes Paar zeigt seine Entscheidung für beide Berichte. Die übrigen ergänzen nur, wo sie anders entschieden haben.

1. Welche der vier Spalten aus Schritt 2 ist falsch?
2. Hält DIM_KUNDE den Abschluss fest, und wer entscheidet über die 1'593.77 CHF der 24 spät erfassten Kunden?
3. Unter welcher Bedingung bauen Sie das Dashboard anders, und was kostet die andere Bauform?
4. Würde das Controlling Ihre drei Sätze ohne Rückfrage verstehen?

</details>
