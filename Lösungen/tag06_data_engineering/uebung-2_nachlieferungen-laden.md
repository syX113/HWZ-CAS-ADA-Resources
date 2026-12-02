# Nachlieferungen laden

Aufgabe: [tag06_data_engineering/uebung-2_nachlieferungen-laden.ipynb](../../tag06_data_engineering/uebung-2_nachlieferungen-laden.ipynb)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Was liegt nach einem Lauf von `write_append` im Tagesordner, was nach einem Lauf von
`write_replace`? Wie alt sind die Events der Nachlieferungen im Vergleich zum neuesten
Event der Erstlieferung, also zum Watermark?

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

`write_replace` schreibt einen Tag vollständig neu. Welche Events müssen dafür
vorliegen? Vergleichen Sie, welche Events Vorschlag A und Vorschlag B an
`write_replace` übergeben.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

Der Ladejob braucht `write_replace` und für die Late Events einen Backfill aus allen
Lieferungen, also Vorschlag B.

| Stand | Zeilen im Bestand |
|---|---:|
| erstes Quartal, zwei Läufe mit `write_append` | 315'142 |
| erstes Quartal, zwei Läufe mit `write_replace` | 157'571 |
| nach der Erstlieferung, Watermark-Lauf | 818'607 |
| nach den Nachlieferungen, Watermark-Lauf | 818'607 |
| Vorschlag A, Lookback Window von sieben Tagen | 794'873 |
| Vorschlag B, Backfill, beide Läufe | 828'407 |

### Begründung

#### Ein Lauf zu viel

Die 18 Micro-Batches des ersten Quartals enthalten 157'571 Events. Nach zwei Läufen mit
`write_append` liegen 315'142 Zeilen im Bestand, jedes Event doppelt, weil jeder Lauf
eine weitere Datei in den Tagesordner legt. Mit `write_replace` bleiben es 157'571,
weil der zweite Lauf denselben Bestand erzeugt wie der erste. Der Lauf ist idempotent.
Die doppelten Zahlen im Quartalsbericht des Marketings entstehen genau so; mit
`write_replace` hätte der Lauf nach dem Absturz nichts verdoppelt.

#### Inkrementell laden

Nach der Erstlieferung steht der Watermark auf `2025-12-31T23:59:11Z`, im Bestand liegen
818'607 Events. Aus den drei Nachlieferungen mit zusammen 11'550 Events gelangt kein
einziges in den Bestand. Die Late Events sind älter als der Watermark, neuer sind nur
Events nach dem Ladeschnitt, und die gehören nicht ins Geschäftsjahr.

#### Die zwei Vorschläge

Die Nachlieferungen treffen alle 365 Tage des Jahres.

- Vorschlag A (Lookback Window von sieben Tagen) erfasst nur die letzten Tage des
  Jahres. Dazu ersetzt `write_replace` diese Tage durch die wenigen Events aus der
  Nachlieferung; die Events der Erstlieferung für diese Tage gehen verloren. Der Bestand
  schrumpft von 818'607 auf 794'873 Zeilen.
- Vorschlag B baut die betroffenen Tage aus allen Lieferungen neu auf, ohne Dubletten.
  Beide Läufe ergeben 828'407 Events, so viele, wie das Geschäftsjahr hat.

Vorschlag B ist richtig. Partitionsersetzung braucht den ganzen Inhalt eines Tages.
Weil der Zeitraum in der Signatur von `backfill` steht, lässt sich derselbe Lauf auch
für einen Monat oder einen einzelnen Tag wiederholen.

#### Reihenfolge von Daten und State

`load_incremental` schreibt zuerst die Daten, danach den Watermark. Bricht der Lauf
dazwischen ab, lädt der nächste Lauf denselben Ausschnitt noch einmal; dank
`write_replace` ohne Dubletten. In umgekehrter Reihenfolge wäre der Watermark schon
vorgerückt, und der Ausschnitt fehlte für immer.

### Typische Denkfehler

- «Ein längeres Lookback Window löst das Problem.» Es müsste ein ganzes Jahr umfassen,
  und mit Partitionsersetzung aus nur einer Lieferung gingen trotzdem Daten verloren.
- «Mit `write_append` gehen wenigstens keine Daten verloren.» Dafür liegen Dubletten im
  Bestand, und jeder wiederholte Lauf vermehrt sie.
- «Die Nachlieferung enthält nur neue Events.» Sie enthält auch Dubletten bereits
  gelieferter Events; ohne `drop_duplicates` stünden sie doppelt im Bestand.

Vollständiger Lösungsweg mit Ausgaben:
[uebung-2_nachlieferungen-laden_loesung.ipynb](uebung-2_nachlieferungen-laden_loesung.ipynb)

</details>
