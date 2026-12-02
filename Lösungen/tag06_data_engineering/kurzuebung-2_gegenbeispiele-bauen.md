# Gegenbeispiele bauen

Aufgabe: [tag06_data_engineering/kurzuebung-2_gegenbeispiele-bauen.ipynb](../../tag06_data_engineering/kurzuebung-2_gegenbeispiele-bauen.ipynb)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Ein Gegenbeispiel erfüllt alle Voraussetzungen eines Satzes und verletzt trotzdem seine
Behauptung. Suchen Sie die Stelle, die das Verfahren nicht sieht: einen Timestamp vor
dem Watermark, einen Zwischenstand zwischen zwei Abzügen, einen Tag, der in zwei
Versionen liegt.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

- Satz 1: Was geschieht mit einem Event, das erst mit Lauf 2 eintrifft, aber einen
  Timestamp vor dem Watermark trägt?
- Satz 2: Ergänzen Sie in `history` einen zweiten Wechsel zwischen den beiden Abzügen.
- Satz 3: Lassen Sie Version 1 einige Tage später enden, als Version 2 beginnt.
- Satz 4: Prüfen Sie zuerst, ob Ihr Beispiel die vier Assertions erfüllt. Verletzt es
  eine, ist es kein Gegenbeispiel.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

| Satz | Urteil | kleinstes Gegenbeispiel |
|---|---|---|
| 1 | widerlegt | `e4` mit `2025-03-31 23:58:59` trifft erst mit Lauf 2 ein, der Watermark steht bei `23:59:21` |
| 2 | widerlegt | `neu`, ab 2.6. `privat`, ab 1.9. `geschaeft`: Der Vergleich meldet eine Änderung, es waren zwei |
| 3 | widerlegt | Version 1 endet am 1.8., Version 2 beginnt am 15.7.: Eine Bestellung vom 20.7. trifft beide |
| 4 | hält | keines; ein Versuch mit Lücke verletzt eine Assertion und erfüllt die Voraussetzung nicht |

Die Zellen in Abschnitt 3 zählen dieselben Fälle im Kursstand. Der Watermark steht nach
der Erstlieferung bei `2025-12-31T23:59:11Z`; ein Lauf liest danach die drei
Nachlieferungen zusammen.

| Befund | Anzahl |
|---|---:|
| neue Events in den drei Nachlieferungen | 10'050 |
| davon mit Timestamp vor dem Watermark, mit Satz 1 verloren | 9'800 |
| Kunden in allen drei Abzügen | 81'195 |
| Segment geändert, März direkt mit November verglichen | 19'955 |
| Segmentwechsel, über den Juli gezählt | 20'241 |
| Kunden mit zwei Wechseln, darunter K085130 | 286 |

### Begründung

#### Satz 1

`>=` statt `>` schützt die Grenze: Ein Event mit genau dem Timestamp des
Watermarks wird im nächsten Lauf noch gelesen, und die Deduplizierung über `event_id`
verhindert, dass die Events an der Grenze doppelt zählen. Ein Event, das später eintrifft,
aber früher stattfand, liegt unter dem Watermark und wird nie gelesen. Liest ein Lauf die
drei Nachlieferungen zusammen, sind das im Kursstand alle 9'800 Late Events. Die übrigen
250 neuen Events liegen nach dem Ladeschnitt und kämen ohne eigenen Filter in den
Bestand. Mit einem Lauf je Nachlieferung hebt schon die erste den Watermark ins Jahr
2026; dann gehen auch 189 der 250 verloren.
Korrigierte Fassung: «`>=` und die Deduplizierung über `event_id` verhindern Verluste
und Dubletten an der Grenze. Late Events fängt erst ein Lookback Window oder ein
Watermark auf der Ankunftszeit.»

#### Satz 2

Ein Vollabzug zeigt den Stand an seinem Tag. Eine Änderung, die eine
spätere Änderung überdeckt oder die bis zum nächsten Abzug zurückgenommen wird, sieht der
Vergleich nicht. Der Hash-Vergleich arbeitet dabei richtig: Er findet jeden Unterschied
zwischen den beiden Ständen. Zu viel verspricht nur «jede Änderung». Im Kursstand
meldet der Vergleich von März und November 19'955 geänderte Kunden; mit dem Juli
dazwischen sind es 20'241 Wechsel. Wie viele es tatsächlich waren, lässt sich aus
Abzügen nicht feststellen.
Korrigierte Fassung: «Der Hash-Vergleich zweier Vollabzüge findet jeden Unterschied
zwischen den Ständen an den Tagen der beiden Abzüge. Änderungen dazwischen bleiben
unsichtbar, wenn ein späterer Wechsel sie überdeckt.»

#### Satz 3

Genau eine aktuelle Version ist eine von vier Assertions. Überschneiden sich
zwei Zeiträume, trifft eine Bestellung zwei Versionen, und der Join zählt ihren Umsatz
doppelt. Bleibt eine Lücke, trifft sie keine Version und fällt beim Join weg.
Korrigierte Fassung: «Die Historie ist in Ordnung, wenn alle vier Assertions erfüllt
sind.»

#### Satz 4

Der Satz hält. Die Zeiträume sind halboffen: `valid_from <= Tag < valid_to`.
«valid_from vor valid_to» schliesst leere und umgekehrte Zeiträume aus. «Ende gleich
Beginn der nächsten» lässt weder Lücke noch Überschneidung zu. «letzte Version offen»
reicht bis `9999-12-31`. Damit zerlegen die Zeiträume die Zeit ab dem ersten
`valid_from` lückenlos, und jeder Tag liegt in genau einem Zeitraum. Am Wechseltag gilt
die neue Version, weil `valid_to` der alten nicht mehr dazugehört. Über Bestellungen vor
der ersten Version sagt der Satz nichts.

### Typische Denkfehler

- «Ich habe kein Gegenbeispiel gefunden, also hält der Satz.» Ein Satz hält erst mit
  einer Begründung, die für alle Fälle gilt; bei Satz 4 ist es die lückenlose Zerlegung
  der Zeit.
- «Mein Beispiel mit Lücke widerlegt Satz 4.» Ein Gegenbeispiel muss die Voraussetzungen
  erfüllen. Die Historie mit Lücke verletzt eine Assertion; sie widerlegt Satz 3, nicht
  Satz 4.
- «`>=` löst das Problem der Late Events.» `>=` löst nur das Problem an der Grenze, bei
  Events mit genau dem Timestamp des Watermarks.
- «Zeigt der Hash-Vergleich keinen Unterschied, hat sich nichts geändert.» Ein Wechsel
  hin und zurück zwischen zwei Abzügen hinterlässt keinen Unterschied.
- «Mit mehr Abzügen sieht der Vergleich jede Änderung.» Mehr Abzüge verkleinern die
  Lücke, schliessen sie aber nicht; jede Änderung liefert erst Change Data Capture.

### Leitfragen für die Besprechung

Ablauf: je Satz Handzeichen «hält» oder «widerlegt», dann je widerlegten Satz das
kleinste Gegenbeispiel an der Tafel, zuletzt die Begründung zu Satz 4.

1. Welches Gegenbeispiel war am kleinsten, und welche Voraussetzung des Satzes erfüllt
   es noch?
2. Wer hat zu Satz 4 ein Gegenbeispiel gefunden, und welche Assertion verletzt es?
3. Wie lauten die korrigierten Fassungen, damit die Betriebsdokumentation nicht mehr
   verspricht, als das Verfahren hält?
4. Welche Information bräuchte das Team, um die 286 Kunden mit zwei Wechseln im
   Kursstand ohne den Juli-Abzug zu erkennen?

Vollständiger Lösungsweg mit Ausgaben:
[kurzuebung-2_gegenbeispiele-bauen_loesung.ipynb](kurzuebung-2_gegenbeispiele-bauen_loesung.ipynb)

</details>
