# Nachlieferungen laden

Aufgabe: [tag06_data_engineering/uebung-2_nachlieferungen-laden.ipynb](../../tag06_data_engineering/uebung-2_nachlieferungen-laden.ipynb)

<details>
<summary><strong>Tipp 1</strong></summary>

Was liegt nach einem Lauf von `write_append` im Tagesordner, was nach einem Lauf von `write_replace`? Wie alt sind die Events der Nachlieferungen im Vergleich zum neuesten Event der Erstlieferung, also zum Watermark?

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

`write_replace` schreibt einen Tag vollständig neu. Welche Events müssen dafür vorliegen? Vergleichen Sie, welche Events Vorschlag A und Vorschlag B an `write_replace` übergeben.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-Notebook: [uebung-2_nachlieferungen-laden_loesung.ipynb](uebung-2_nachlieferungen-laden_loesung.ipynb)

Der Ladejob schreibt mit `write_replace` und holt die Late Events mit einem Backfill aus allen Lieferungen nach (Vorschlag B). Danach liegen 828'407 Events im Bestand, so viele, wie das Geschäftsjahr hat.

| Stand | Zeilen im Bestand |
|---|---:|
| erstes Quartal, zwei Läufe mit `write_append` | 315'142 |
| erstes Quartal, zwei Läufe mit `write_replace` | 157'571 |
| nach der Erstlieferung | 818'607 |
| nach den Nachlieferungen, Watermark-Lauf | 818'607 |
| Vorschlag A, Lookback Window von sieben Tagen | 794'873 |
| Vorschlag B, Backfill, nach beiden Läufen | 828'407 |

### Anhängen oder ersetzen (Frage 1)

`write_append` legt bei jedem Lauf eine weitere Datei in den Tagesordner. Nach dem zweiten Lauf steht jedes Event doppelt im Bestand, und so kamen die doppelten Zahlen in den Quartalsbericht. `write_replace` ersetzt den ganzen Tagesordner, der zweite Lauf erzeugt denselben Bestand wie der erste. Der Lauf ist idempotent.

### Der Watermark-Lauf (Frage 2)

Nach der Erstlieferung steht der Watermark auf `2025-12-31T23:59:11Z`. Die Late Events sind älter und fallen durch den Filter. Neuer sind nur Events nach dem Ladeschnitt, und die gehören nicht ins Geschäftsjahr. Von den 11'550 gelieferten Events gelangt deshalb keines in den Bestand.

### Vorschlag A (Frage 3)

Das Lookback Window erfasst nur die letzten sieben Tage, die Nachlieferungen treffen aber alle 365 Tage. Ausserdem ersetzt `write_replace` die Tage im Lookback Window durch die wenigen Events aus der Nachlieferung. Die Events der Erstlieferung gehen für diese Tage verloren, der Bestand schrumpft von 818'607 auf 794'873 Zeilen. Ein längeres Window behebt nur den ersten Mangel und verschlimmert den zweiten.

### Vorschlag B (Frage 4)

Wer einen Tag ersetzt, braucht dessen ganzen Inhalt, also die Events aus allen Lieferungen. `backfill` entfernt dabei die Dubletten, denn die Nachlieferungen enthalten auch Events, die schon geliefert waren. Weil der Zeitraum in der Signatur steht, lässt sich derselbe Lauf für einen Monat oder einen einzelnen Tag wiederholen.

### Zuerst die Daten, danach der State

`load_incremental` schreibt den Watermark erst, wenn die Daten liegen. Bricht der Lauf dazwischen ab, lädt der nächste denselben Ausschnitt noch einmal, dank `write_replace` ohne Dubletten. In umgekehrter Reihenfolge wäre der Watermark schon vorgerückt, und der Ausschnitt fehlte im Bestand, ohne dass es jemand merkt.

</details>
