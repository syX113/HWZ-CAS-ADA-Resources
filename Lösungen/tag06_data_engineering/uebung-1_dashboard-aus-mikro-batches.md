# Ein Dashboard aus Mikro-Batches

<details>
<summary>Tipp 1</summary>

Der Watermark rückt erst nach einem ganzen Mikro-Batch vor. Was bedeutet das für die
Reihenfolge der Ereignisse innerhalb eines Mikro-Batches? Und wie alt sind die Ereignisse
einer Nachlieferung im Vergleich zum neuesten Ereignis im Strom?

</details>

<details>
<summary>Tipp 2</summary>

Stellen Sie in der Tabelle aus Abschnitt 3 die Spalten `late_events` und `delay_days`
einander gegenüber. Was gewinnt das Marketing mit 30 Tagen Toleranz, was verliert es?
Verfolgen Sie für die Fehlersuche eine Dublette, deren Tag schon geschrieben ist, durch
beide Reihenfolgen der Prüfungen.

</details>

<details>
<summary>Lösung</summary>

**Beobachtungen.** Innerhalb eines Mikro-Batches sind die Ereignisse nicht nach Event
Time sortiert. Jeder Mikro-Batch deckt fünf Tage ab, ohne Überschneidung mit dem
nächsten. Eine Nachlieferung reicht über das ganze Jahr und enthält auch Ereignisse bis
zum 11. Januar 2026.

**Vorhersage und Ergebnis bei einem Tag Toleranz.** Die Erstlieferung erzeugt kein
verspätetes Ereignis. Mit den Nachlieferungen landen 9'931 Ereignisse im Protokoll, davon
9'772 aus dem Jahr 2025; 1'500 Dubletten werden verworfen.

| Toleranz | Ereignisse 2025 in Fenstern | im Protokoll | Tage bis zur Anzeige |
|---|---|---|---|
| 0 Stunden | 818'624 | 9'783 | 3.0 |
| 1 Tag | 818'635 | 9'772 | 4.0 |
| 7 Tage | 818'731 | 9'676 | 10.1 |
| 30 Tage | 819'546 | 8'861 | 32.4 |

**Empfehlung.** Null bis ein Tag Toleranz. Der Mikro-Batch puffert die Unordnung selbst,
weil der Watermark erst nach dem ganzen Batch vorrückt. Würde er nach jedem einzelnen
Ereignis nachgeführt, wären bei einem Tag Toleranz 654'535 der 818'607 Ereignisse der
Erstlieferung verspätet. Eine grössere Toleranz fängt nur Nachzügler aus den letzten
Wochen des Jahres. 30 Tage verkleinern das Protokoll um 911 Ereignisse, verzögern aber
jeden Tag im Dashboard um einen Monat.

**Strom und Batch.** Bei jeder Toleranz ergeben Fenster plus Protokoll genau 828'407
Ereignisse, den Wert des Batch-Laufs. Ein Korrekturlauf in der Nacht trägt die
Nachzügler nach. Diese Arbeitsteilung zwischen schnellem Strom und vollständigem Batch
entspricht der Lambda-Architektur.

**Fehlersuche.** Prüft die Kollegin zuerst auf «Fenster geschrieben», landen Dubletten
geschriebener Tage im Protokoll. Das Protokoll wächst um 1'493 Ereignisse, Fenster plus
Protokoll ergeben 829'900. Wer das Protokoll später nachträgt, zählt diese Ereignisse
doppelt. Die Deduplizierung gehört an den Anfang, weil eine Dublette kein neues
Ereignis ist.

**Vergleichstabelle für das Plenum**

| Kriterium | ETL | ELT | Streaming |
|---|---|---|---|
| Was liegt im Ziel? | nur das Ergebnis, 8'873 Zeilen | Rohschicht mit 142'420 Zeilen und Ergebnis | Tagesfenster und Verspätungsprotokoll |
| Wann ist ein Ergebnis sichtbar? | nach dem Lauf | nach dem Lauf | 3 bis 4 Tage nach Tagesende |
| Ergebnis vollständig? | ja, bis zum Ladeschnitt | ja, bis zum Ladeschnitt | nein, Nachzügler stehen im Protokoll |
| Regeländerung: Aufwand | Daten neu beschaffen, soweit vorhanden | ein Schritt auf der Rohschicht | nur für künftige Ereignisse |
| Rückwirkende Korrektur möglich? | nur mit den Quelldateien | ja | über Protokoll und Korrekturlauf |
| Was muss die Verarbeitung sich merken? | nichts | nichts | offene Fenster, gesehene `event_id`, Watermark |

**Typische Denkfehler**

- «Je grösser die Toleranz, desto besser.» Jeder Tag Toleranz verzögert jedes Fenster
  um einen Tag. Der Nutzen hängt davon ab, wie spät die Nachzügler tatsächlich kommen.
- «Was im Protokoll steht, ist verloren.» Das Protokoll ist der Eingang für den
  Korrekturlauf.
- «Der Watermark ist die Uhrzeit.» Er wird aus den Event Times im Strom abgeleitet,
  nicht aus der Uhr des Rechners.

Vollständiger Lösungsweg mit Ausgaben:
[uebung-1_dashboard-aus-mikro-batches_loesung.ipynb](uebung-1_dashboard-aus-mikro-batches_loesung.ipynb)

</details>
