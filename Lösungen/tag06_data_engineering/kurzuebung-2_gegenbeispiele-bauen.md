# Gegenbeispiele bauen

Aufgabe: [tag06_data_engineering/kurzuebung-2_gegenbeispiele-bauen.ipynb](../../tag06_data_engineering/kurzuebung-2_gegenbeispiele-bauen.ipynb)

<details>
<summary><strong>Tipp 1</strong></summary>

Ein Gegenbeispiel erfüllt alle Voraussetzungen eines Satzes und verletzt trotzdem seine Behauptung. Suchen Sie die Stelle, die das Verfahren nicht sieht, etwa einen Tag, der in zwei Versionen liegt, einen Timestamp vor dem Watermark oder einen Zwischenstand zwischen zwei Abzügen.

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

- Satz 1: Lassen Sie Version 1 einige Tage nach dem Beginn von Version 2 enden.
- Satz 2: Prüfen Sie zuerst, ob Ihr Beispiel die vier Assertions erfüllt. Sonst ist es kein Gegenbeispiel.
- Satz 3: Was geschieht mit einem Event, das erst mit Lauf 2 eintrifft, aber einen Timestamp vor dem Watermark hat?
- Satz 4: Ergänzen Sie in `history` einen zweiten Wechsel zwischen den beiden Abzügen.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-Notebook: [kurzuebung-2_gegenbeispiele-bauen_loesung.ipynb](kurzuebung-2_gegenbeispiele-bauen_loesung.ipynb)

Satz 2 hält, die anderen drei sind widerlegt.

| Satz | Gegenbeispiel | korrigierte Fassung |
|---|---|---|
| 1 | Version 1 endet am 1.8., Version 2 beginnt am 15.7.; eine Bestellung vom 20.7. trifft beide | «Die Historie ist in Ordnung, wenn alle vier Assertions erfüllt sind.» |
| 2 | keines | unverändert |
| 3 | `e4` mit `2025-03-31 23:58:59` trifft erst mit Lauf 2 ein, der Watermark steht bei `23:59:21` | «`>=` und die Deduplizierung über `event_id` verhindern Verluste und Dubletten an der Grenze. Late Events fängt erst ein Lookback Window oder ein Watermark auf der Ankunftszeit.» |
| 4 | `neu`, ab 2.6. `privat`, ab 1.9. `geschaeft`; der Vergleich meldet eine Änderung, es waren zwei | «Der Hash-Vergleich findet jeden Unterschied zwischen den Ständen an den Tagen der beiden Abzüge. Änderungen dazwischen bleiben unsichtbar, wenn ein späterer Wechsel sie überdeckt.» |

### Satz 1: Genau eine aktuelle Version

Das ist nur eine der vier Assertions. Überschneiden sich zwei Zeiträume, trifft eine Bestellung zwei Versionen, und der Join zählt ihren Umsatz doppelt. Bei einer Lücke trifft sie keine Version und fällt beim Join weg.

### Satz 2: Halboffene Zeiträume

Dass man kein Gegenbeispiel findet, beweist den Satz noch nicht. Es braucht eine Begründung, die für alle Fälle gilt:

- «valid_from vor valid_to» schliesst leere und umgekehrte Zeiträume aus.
- «Ende gleich Beginn der nächsten» lässt weder Lücke noch Überschneidung zu.
- «letzte Version offen» reicht bis `9999-12-31`.

Damit liegt jeder Tag ab dem ersten `valid_from` in genau einem Zeitraum. Weil `valid_from <= Tag < valid_to` gilt, trifft eine Bestellung am Wechseltag die neue Version. Über Bestellungen vor der ersten Version sagt der Satz nichts.

Ein Beispiel mit einer Lücke widerlegt Satz 1, für Satz 2 zählt es nicht, weil es eine Assertion verletzt.

### Satz 3: Watermark mit `>=`

`>=` löst das Problem an der Grenze. Ein Event mit genau dem Timestamp des Watermarks wird im nächsten Lauf noch gelesen, und die Deduplizierung verhindert, dass es doppelt zählt. Ein Event, das später eintrifft, aber früher stattfand, liegt unter dem Watermark und wird nie gelesen.

Im Datenbestand steht der Watermark nach der Erstlieferung bei `2025-12-31T23:59:11Z`. Von den 10'050 neuen Events in den Nachlieferungen haben 9'800 einen früheren Timestamp und gingen alle verloren. Die übrigen 250 liegen nach dem Ladeschnitt und kämen ohne eigenen Filter in den Bestand. Lädt der Job jede Nachlieferung in einem eigenen Lauf, hebt schon die erste den Watermark ins Jahr 2026; dann gehen auch von diesen 250 noch 189 verloren.

### Satz 4: Hash-Vergleich

Der Vergleich arbeitet richtig und findet jeden Unterschied zwischen zwei Ständen. Zu viel verspricht der Satz mit «jede Änderung, die geschehen ist». Ein Wechsel, den ein späterer überdeckt oder der bis zum nächsten Abzug zurückgenommen wird, hinterlässt keine Spur.

| Zählung im Datenbestand | Kunden oder Wechsel |
|---|---:|
| Kunden in allen drei Abzügen | 81'195 |
| Segment geändert, März direkt mit November verglichen | 19'955 |
| Segmentwechsel, über den Juli gezählt | 20'241 |
| Kunden mit zwei Wechseln, darunter K085130 | 286 |

Wie viele Wechsel es tatsächlich gab, lässt sich aus Abzügen nicht feststellen. Mehr Abzüge verkleinern die Lücke; jede einzelne Änderung liefert erst Change Data Capture.

### Fürs Plenum (8 Minuten)

Zuerst je Satz Handzeichen für «hält» oder «widerlegt», dann zu jedem widerlegten Satz das kleinste Gegenbeispiel an die Tafel, zuletzt die Begründung zu Satz 2.

1. Welche Voraussetzung des Satzes erfüllt Ihr Gegenbeispiel noch?
2. Wer hat zu Satz 2 ein Gegenbeispiel gefunden, und welche Assertion verletzt es?
3. Welche korrigierte Fassung lässt sich am System nachprüfen, wie es die Revision verlangt?

</details>
