# Gegenbeispiele bauen

Aufgabe: [tag06_data_engineering/kurzuebung-2_gegenbeispiele-bauen.ipynb](../../tag06_data_engineering/kurzuebung-2_gegenbeispiele-bauen.ipynb)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Ein Gegenbeispiel erfüllt alle Voraussetzungen eines Satzes und verletzt trotzdem seine
Behauptung. Suchen Sie die Stelle, die das Verfahren nicht sieht, etwa einen Tag, der in
zwei Versionen liegt, einen Timestamp vor dem Watermark oder einen Zwischenstand
zwischen zwei Abzügen.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

- Satz 1: Lassen Sie Version 1 einige Tage später enden, als Version 2 beginnt.
- Satz 2: Prüfen Sie zuerst, ob Ihr Beispiel die vier Assertions erfüllt. Verletzt es
  eine, ist es kein Gegenbeispiel.
- Satz 3: Was geschieht mit einem Event, das erst mit Lauf 2 eintrifft, aber einen
  Timestamp vor dem Watermark hat?
- Satz 4: Ergänzen Sie in `history` einen zweiten Wechsel zwischen den beiden Abzügen.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

| Satz | Urteil | kleinstes Gegenbeispiel |
|---|---|---|
| 1 | widerlegt | Version 1 endet am 1.8., Version 2 beginnt am 15.7.; eine Bestellung vom 20.7. trifft beide |
| 2 | hält | keines; ein Versuch mit Lücke verletzt eine Assertion und erfüllt die Voraussetzung nicht |
| 3 | widerlegt | `e4` mit `2025-03-31 23:58:59` trifft erst mit Lauf 2 ein, der Watermark steht bei `23:59:21` |
| 4 | widerlegt | `neu`, ab 2.6. `privat`, ab 1.9. `geschaeft`; der Vergleich meldet eine Änderung, es waren zwei |

Die Zellen in Abschnitt 3 zählen die Fälle zu Satz 3 und Satz 4 im Datenbestand. Der
Watermark steht nach der Erstlieferung bei `2025-12-31T23:59:11Z`; ein Lauf liest danach
die drei Nachlieferungen zusammen.

| Zählung im Datenbestand | Anzahl |
|---|---:|
| neue Events in den drei Nachlieferungen | 10'050 |
| davon mit Timestamp vor dem Watermark, mit Satz 3 verloren | 9'800 |
| Kunden in allen drei Abzügen | 81'195 |
| Segment geändert, März direkt mit November verglichen | 19'955 |
| Segmentwechsel, über den Juli gezählt | 20'241 |
| Kunden mit zwei Wechseln, darunter K085130 | 286 |

### Begründung

#### Satz 1

Genau eine aktuelle Version ist eine von vier Assertions. Überschneiden sich zwei
Zeiträume, trifft eine Bestellung zwei Versionen, und der Join zählt ihren Umsatz
doppelt. Bleibt eine Lücke, trifft sie keine Version und fällt beim Join weg.
Korrigierte Fassung: «Die Historie ist in Ordnung, wenn alle vier Assertions erfüllt
sind.»

#### Satz 2

Der Satz hält. Die Zeiträume sind halboffen, es gilt `valid_from <= Tag < valid_to`.
«valid_from vor valid_to» schliesst leere und umgekehrte Zeiträume aus. «Ende gleich
Beginn der nächsten» lässt weder Lücke noch Überschneidung zu. «letzte Version offen»
reicht bis `9999-12-31`. Damit zerlegen die Zeiträume die Zeit ab dem ersten
`valid_from` lückenlos, und jeder Tag liegt in genau einem Zeitraum. Am Wechseltag gilt
die neue Version, weil `valid_to` der alten nicht mehr dazugehört. Über Bestellungen vor
der ersten Version sagt der Satz nichts.

#### Satz 3

`>=` statt `>` schützt die Grenze. Ein Event mit genau dem Timestamp des Watermarks wird
im nächsten Lauf noch gelesen, und die Deduplizierung über `event_id` verhindert, dass
die Events an der Grenze doppelt zählen. Ein Event, das später eintrifft, aber früher
stattfand, liegt unter dem Watermark und wird nie gelesen. Liest ein Lauf die drei
Nachlieferungen zusammen, sind das im Datenbestand alle 9'800 Late Events. Die übrigen
250 neuen Events liegen nach dem Ladeschnitt und kämen ohne eigenen Filter in den
Bestand. Mit einem Lauf je Nachlieferung hebt schon die erste den Watermark ins Jahr
2026; dann gehen auch 189 der 250 verloren.
Korrigierte Fassung: «`>=` und die Deduplizierung über `event_id` verhindern Verluste
und Dubletten an der Grenze. Late Events fängt erst ein Lookback Window oder ein
Watermark auf der Ankunftszeit.»

#### Satz 4

Ein Vollabzug zeigt den Stand an seinem Tag. Eine Änderung, die eine spätere Änderung
überdeckt oder die bis zum nächsten Abzug zurückgenommen wird, sieht der Vergleich
nicht. Der Hash-Vergleich arbeitet dabei richtig; er findet jeden Unterschied zwischen
den beiden Ständen. Zu viel verspricht nur «jede Änderung». Im Datenbestand meldet der
Vergleich von März und November 19'955 geänderte Kunden; mit dem Juli dazwischen sind es
20'241 Wechsel. Wie viele es tatsächlich waren, lässt sich aus Abzügen nicht feststellen.
Korrigierte Fassung: «Der Hash-Vergleich zweier Vollabzüge findet jeden Unterschied
zwischen den Ständen an den Tagen der beiden Abzüge. Änderungen dazwischen bleiben
unsichtbar, wenn ein späterer Wechsel sie überdeckt.»

### Typische Denkfehler

- «Ich habe kein Gegenbeispiel gefunden, also hält der Satz.» Ein Satz hält erst mit
  einer Begründung, die für alle Fälle gilt; bei Satz 2 ist es die lückenlose Zerlegung
  der Zeit.
- «Mein Beispiel mit Lücke widerlegt Satz 2.» Ein Gegenbeispiel muss die Voraussetzungen
  erfüllen. Die Historie mit Lücke verletzt eine Assertion; sie widerlegt Satz 1, nicht
  Satz 2.
- «`>=` löst das Problem der Late Events.» `>=` löst nur das Problem an der Grenze, bei
  Events mit genau dem Timestamp des Watermarks.
- «Zeigt der Hash-Vergleich keinen Unterschied, hat sich nichts geändert.» Ein Wechsel
  hin und zurück zwischen zwei Abzügen hinterlässt keinen Unterschied.
- «Mit mehr Abzügen sieht der Vergleich jede Änderung.» Mehr Abzüge verkleinern die
  Lücke, schliessen sie aber nicht; jede Änderung liefert erst Change Data Capture.

### Leitfragen für die Besprechung

Im Plenum zuerst je Satz Handzeichen für «hält» oder «widerlegt», dann je widerlegten
Satz das kleinste Gegenbeispiel an der Tafel, zuletzt die Begründung zu Satz 2.

1. Welches Gegenbeispiel war am kleinsten, und welche Voraussetzung des Satzes erfüllt
   es noch?
2. Wer hat zu Satz 2 ein Gegenbeispiel gefunden, und welche Assertion verletzt es?
3. Wie lauten die korrigierten Fassungen, damit die Betriebsdokumentation der Revision
   nicht mehr verspricht, als das Verfahren hält?
4. Welche Information bräuchte das Datenteam, um die 286 Kunden mit zwei Wechseln im
   Datenbestand ohne den Juli-Abzug zu erkennen?

Vollständiger Lösungsweg mit Ausgaben:
[kurzuebung-2_gegenbeispiele-bauen_loesung.ipynb](kurzuebung-2_gegenbeispiele-bauen_loesung.ipynb)

</details>
