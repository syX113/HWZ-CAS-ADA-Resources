# Ein Dashboard aus Micro-Batches

Aufgabe: [tag06_data_engineering/uebung-1_dashboard-aus-micro-batches.ipynb](../../tag06_data_engineering/uebung-1_dashboard-aus-micro-batches.ipynb)

<details>
<summary><strong>Tipp 1</strong></summary>

Der Watermark rückt erst nach einem ganzen Micro-Batch vor. Was bedeutet das für die Reihenfolge der Events innerhalb eines Micro-Batches? Und wie alt sind die Events einer Nachlieferung im Vergleich zum neuesten Event im Stream?

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Stellen Sie in der Tabelle aus Abschnitt 3 die Spalten `late_events` und `delay_days` einander gegenüber. Was gewinnt das Marketing mit 30 Tagen Toleranz, was verliert es?

Verfolgen Sie für die Fehlersuche eine Dublette, deren Tag schon geschrieben ist, durch beide Reihenfolgen der Prüfungen.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-Notebook: [uebung-1_dashboard-aus-micro-batches_loesung.ipynb](uebung-1_dashboard-aus-micro-batches_loesung.ipynb)

Zu empfehlen ist eine Toleranz von null bis einem Tag. Das Marketing sieht einen Tag dann im Mittel drei bis vier Tage nach Tagesende. Was später eintrifft, steht im Late Event Log und wird für die Abrechnung nachgetragen.

### Was der Stream liefert (Abschnitte 1 und 2)

Innerhalb eines Micro-Batches sind die Events nicht nach Event Time sortiert. Jeder Micro-Batch deckt fünf Tage ab und überschneidet sich nicht mit dem nächsten. Eine Nachlieferung reicht dagegen über das ganze Jahr und enthält auch Events bis zum 11. Januar 2026.

Bei einem Tag Toleranz erzeugt die Erstlieferung kein einziges Late Event. Mit den Nachlieferungen landen 9'931 Events im Late Event Log, davon 9'772 aus dem Jahr 2025; 1'500 Dubletten werden verworfen.

Dass die unsortierte Erstlieferung keine Late Events erzeugt, liegt am Watermark. Er rückt erst nach dem ganzen Micro-Batch vor, die Reihenfolge innerhalb eines Batches spielt deshalb keine Rolle. Würde er nach jedem Event nachgeführt, wären bei einem Tag Toleranz 490'997 der 818'607 Events der Erstlieferung Late Events (Zusatzzelle im Lösungs-Notebook).

### Die Toleranz (Abschnitt 3)

| Toleranz | Events 2025 in Windows | im Late Event Log | Tage bis zur Anzeige |
|---|---:|---:|---:|
| 0 Stunden | 818'624 | 9'783 | 3.0 |
| 1 Tag | 818'635 | 9'772 | 4.0 |
| 7 Tage | 818'731 | 9'676 | 10.1 |
| 30 Tage | 819'546 | 8'861 | 32.4 |

Jeder Tag Toleranz verzögert jedes Window um rund einen Tag. Der Nutzen ist klein, weil die Late Events Wochen bis Monate alt sind. 30 Tage verkleinern das Late Event Log um 911 Events aus den letzten Wochen des Jahres, dafür erscheint jeder Tag erst nach einem Monat im Dashboard. Für Kampagnen, die noch in derselben Woche angepasst werden sollen, ist das zu spät.

### Stream und Batch (Abschnitt 4)

Bei jeder Toleranz ergeben Windows und Late Event Log zusammen 828'407 Events, genau den Wert des Batch-Laufs. Das Log ist der Eingang für einen nächtlichen Korrekturlauf, der die Late Events in ihre Tage nachträgt. Diese Arbeitsteilung zwischen schnellem Stream und vollständigem Batch entspricht der Lambda-Architektur.

### Fehlersuche (Abschnitt 5)

Prüft die Kollegin zuerst auf «Window geschrieben», landen Dubletten geschriebener Tage im Late Event Log, statt verworfen zu werden. Das Log wächst um 1'493 Events, Windows und Log ergeben zusammen 829'900. Der Korrekturlauf würde diese Events doppelt zählen. Die Deduplizierung gehört deshalb an den Anfang.

### Vergleichstabelle für das Plenum (Abschnitt 6)

| Kriterium | ETL | ELT | Streaming |
|---|---|---|---|
| Was liegt im Ziel? | nur das Ergebnis, 8'873 Zeilen | Raw Layer mit 142'420 Zeilen und Ergebnis | Tages-Windows und Late Event Log |
| Wann ist ein Ergebnis sichtbar? | nach dem Lauf | nach dem Lauf | 3 bis 4 Tage nach Tagesende |
| Ergebnis vollständig? | ja, bis zum Ladeschnitt | ja, bis zum Ladeschnitt | nein, Late Events stehen im Log |
| Aufwand bei einer Regeländerung | Daten neu beschaffen, soweit vorhanden | ein Schritt auf dem Raw Layer | wirkt nur auf künftige Events |
| Rückwirkende Korrektur möglich? | nur mit den Quelldateien | ja | über Late Event Log und Korrekturlauf |
| Was muss die Verarbeitung sich merken? | nichts | nichts | offene Windows, gesehene `event_id`, Watermark |

</details>
