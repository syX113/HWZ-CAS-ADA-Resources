# Ein Dashboard aus Micro-Batches

Aufgabe: [tag06_data_engineering/uebung-1_dashboard-aus-micro-batches.ipynb](../../tag06_data_engineering/uebung-1_dashboard-aus-micro-batches.ipynb)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Der Watermark rückt erst nach einem ganzen Micro-Batch vor. Was bedeutet das für die
Reihenfolge der Events innerhalb eines Micro-Batches? Und wie alt sind die Events
einer Nachlieferung im Vergleich zum neuesten Event im Stream?

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Stellen Sie in der Tabelle aus Abschnitt 3 die Spalten `late_events` und `delay_days`
einander gegenüber. Was gewinnt das Marketing mit 30 Tagen Toleranz, was verliert es?
Verfolgen Sie für die Fehlersuche eine Dublette, deren Tag schon geschrieben ist, durch
beide Reihenfolgen der Prüfungen.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

Die Empfehlung lautet null bis ein Tag Toleranz. Bei jeder Toleranz ergeben Windows und
Late Event Log zusammen genau 828'407 Events, den Wert des Batch-Laufs.

| Toleranz | Events 2025 in Windows | im Late Event Log | Tage bis zur Anzeige |
|---|---:|---:|---:|
| 0 Stunden | 818'624 | 9'783 | 3.0 |
| 1 Tag | 818'635 | 9'772 | 4.0 |
| 7 Tage | 818'731 | 9'676 | 10.1 |
| 30 Tage | 819'546 | 8'861 | 32.4 |

### Begründung

#### Beobachtungen

Innerhalb eines Micro-Batches sind die Events nicht nach Event Time sortiert. Jeder
Micro-Batch deckt fünf Tage ab, ohne Überschneidung mit dem nächsten. Eine
Nachlieferung reicht über das ganze Jahr und enthält auch Events bis zum
11. Januar 2026.

#### Late Events bei einem Tag Toleranz

Die Erstlieferung erzeugt kein Late Event. Mit den Nachlieferungen landen 9'931 Events
im Late Event Log, davon 9'772 aus dem Jahr 2025; 1'500 Dubletten werden verworfen.

#### Empfehlung

Null bis ein Tag Toleranz. So sieht das Marketing jeden Tag drei bis vier Tage nach
Tagesende. Der Micro-Batch puffert die Unordnung selbst, weil der Watermark erst nach
dem ganzen Batch vorrückt. Würde er nach jedem einzelnen Event
nachgeführt, wären bei einem Tag Toleranz 490'997 der 818'607 Events der Erstlieferung
Late Events. Eine grössere Toleranz fängt nur Late Events aus den letzten Wochen des
Jahres. 30 Tage verkleinern das Late Event Log um 911 Events, verzögern aber jeden Tag
im Dashboard um einen Monat.

#### Stream und Batch

Bei jeder Toleranz ergeben Windows plus Late Event Log genau 828'407 Events, den Wert
des Batch-Laufs. Ein Korrekturlauf in der Nacht trägt die Late Events nach, und für die
Abrechnung der Kampagne liegen so vollständige Zahlen vor. Diese
Arbeitsteilung zwischen schnellem Stream und vollständigem Batch entspricht der
Lambda-Architektur.

#### Fehlersuche

Prüft die Kollegin zuerst auf «Window geschrieben», landen Dubletten geschriebener Tage
im Late Event Log. Das Log wächst um 1'493 Events, Windows plus Log ergeben 829'900.
Wer das Log später nachträgt, zählt diese Events doppelt. Die Deduplizierung gehört an
den Anfang, weil eine Dublette kein neues Event ist.

#### Vergleichstabelle für das Plenum

| Kriterium | ETL | ELT | Streaming |
|---|---|---|---|
| Was liegt im Ziel? | nur das Ergebnis, 8'873 Zeilen | Raw Layer mit 142'420 Zeilen und Ergebnis | Tages-Windows und Late Event Log |
| Wann ist ein Ergebnis sichtbar? | nach dem Lauf | nach dem Lauf | 3 bis 4 Tage nach Tagesende |
| Ergebnis vollständig? | ja, bis zum Ladeschnitt | ja, bis zum Ladeschnitt | nein, Late Events stehen im Log |
| Aufwand bei einer Regeländerung | Daten neu beschaffen, soweit vorhanden | ein Schritt auf dem Raw Layer | nur für künftige Events |
| Rückwirkende Korrektur möglich? | nur mit den Quelldateien | ja | über Late Event Log und Korrekturlauf |
| Was muss die Verarbeitung sich merken? | nichts | nichts | offene Windows, gesehene `event_id`, Watermark |

### Typische Denkfehler

- «Je grösser die Toleranz, desto besser.» Jeder Tag Toleranz verzögert jedes Window
  um einen Tag. Der Nutzen hängt davon ab, wie spät die Late Events tatsächlich kommen.
- «Was im Late Event Log steht, ist verloren.» Das Log ist der Eingang für den
  Korrekturlauf.
- «Der Watermark ist die Uhrzeit.» Er wird aus den Event Times im Stream abgeleitet,
  nicht aus der Uhr des Rechners.

Vollständiger Lösungsweg mit Ausgaben:
[uebung-1_dashboard-aus-micro-batches_loesung.ipynb](uebung-1_dashboard-aus-micro-batches_loesung.ipynb)

</details>
