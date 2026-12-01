# Nachlieferungen laden

<details>
<summary>Tipp 1</summary>

Was liegt nach einem Lauf von `write_append` im Tagesordner, was nach einem Lauf von
`write_replace`? Wie alt sind die Ereignisse der Nachlieferungen im Vergleich zum
neuesten Ereignis der Erstlieferung, also zum Watermark?

</details>

<details>
<summary>Tipp 2</summary>

`write_replace` schreibt einen Tag vollständig neu. Welche Ereignisse müssen dafür
vorliegen? Vergleichen Sie, welche Ereignisse Vorschlag A und Vorschlag B an
`write_replace` übergeben.

</details>

<details>
<summary>Lösung</summary>

**Ein Lauf zu viel.** Die 18 Mikro-Batches des ersten Quartals enthalten 157'571
Ereignisse. Nach zwei Läufen mit `write_append` liegen 315'142 Zeilen im Bestand, jedes
Ereignis doppelt, weil jeder Lauf eine weitere Datei in den Tagesordner legt. Mit
`write_replace` bleiben es 157'571, weil der zweite Lauf denselben Zustand erzeugt wie
der erste. Der Lauf ist idempotent.

**Inkrementell laden.** Nach der Erstlieferung steht der Watermark auf
`2025-12-31T23:59:11Z`, im Bestand liegen 818'607 Ereignisse. Aus den drei
Nachlieferungen mit zusammen 11'550 Ereignissen gelangt kein einziges in den Bestand.
Die Nachzügler sind älter als der Watermark, neuer sind nur Ereignisse nach dem
Ladeschnitt, und die gehören nicht ins Geschäftsjahr.

**Die zwei Vorschläge.** Die Nachlieferungen treffen alle 365 Tage des Jahres.

- Vorschlag A (Lookback von sieben Tagen) erfasst nur die letzten Tage des Jahres. Dazu
  ersetzt `write_replace` diese Tage durch die wenigen Ereignisse aus der Nachlieferung;
  die Ereignisse der Erstlieferung für diese Tage gehen verloren. Der Bestand schrumpft
  von 818'607 auf 794'873 Zeilen.
- Vorschlag B baut die betroffenen Tage aus allen Lieferungen neu auf, ohne Dubletten.
  Beide Läufe ergeben 828'407 Ereignisse, so viele, wie das Geschäftsjahr hat.

Vorschlag B ist richtig. Partitionsersetzung braucht den ganzen Inhalt eines Tages.
Weil der Zeitraum in der Signatur von `backfill` steht, lässt sich derselbe Lauf auch
für einen Monat oder einen einzelnen Tag wiederholen.

**Reihenfolge von Daten und Zustand.** `load_incremental` schreibt zuerst die Daten,
danach den Watermark. Bricht der Lauf dazwischen ab, lädt der nächste Lauf denselben
Ausschnitt noch einmal; dank `write_replace` ohne Dubletten. In umgekehrter Reihenfolge
wäre der Watermark schon vorgerückt, und der Ausschnitt fehlte für immer.

**Typische Denkfehler**

- «Ein längerer Lookback löst das Problem.» Er müsste ein ganzes Jahr umfassen, und mit
  Partitionsersetzung aus nur einer Lieferung gingen trotzdem Daten verloren.
- «Mit `write_append` gehen wenigstens keine Daten verloren.» Dafür liegen Dubletten im
  Bestand, und jeder wiederholte Lauf vermehrt sie.
- «Die Nachlieferung enthält nur neue Ereignisse.» Sie enthält auch Dubletten bereits
  gelieferter Ereignisse; ohne `drop_duplicates` stünden sie doppelt im Bestand.

Vollständiger Lösungsweg mit Ausgaben:
[uebung-2_nachlieferungen-laden_loesung.ipynb](uebung-2_nachlieferungen-laden_loesung.ipynb)

</details>
