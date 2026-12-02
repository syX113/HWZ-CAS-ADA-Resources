# Jahreswerte aus Monatswerten

Aufgabe: [tag05_python/kurzuebung-1_jahreswerte-aus-monatswerten.ipynb](../../tag05_python/kurzuebung-1_jahreswerte-aus-monatswerten.ipynb)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Fragen Sie bei jeder Kennzahl, ob sich der Jahreswert aus den zwölf Monatswerten allein zusammensetzen lässt, ohne in die Bestellungen zu schauen. Eine Kennzahl, bei der das gelingt, heisst additiv. Ein Gegenbeispiel braucht meist nur ein einziges Element, das in zwei Monaten vorkommt, oder einen Monat, der viel grösser ist als der andere.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Für die Gegenbeispiele genügen kleine Bausteine. Bei Regel A dieselbe Kundin im Januar und im Februar. Bei Regel B ein Monat mit einer einzigen Bestellung, die storniert ist, und ein Monat mit neun Bestellungen ohne Storno. Bei Regel C ein Artikel, dessen Bestand sich zwei Monate lang nicht ändert. Für Schritt 4 schreiben Sie die Jahresquote als Summe der stornierten Bestellungen geteilt durch die Summe aller Bestellungen. Was müsste in allen Monaten gleich sein, damit der Mittelwert der Monatsquoten dasselbe ergibt?

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-Notebook: [kurzuebung-1_jahreswerte-aus-monatswerten_loesung.ipynb](kurzuebung-1_jahreswerte-aus-monatswerten_loesung.ipynb)

### Ergebnis

| Regel | Kennzahl | Urteil | 2025 nach der Regel | 2025 richtig |
|---|---|---|---:|---:|
| A | Kundinnen und Kunden | gilt nicht | 55'650 | 44'020 |
| B | Stornoquote | gilt nicht | 15.01 % | 14.90 % |
| C | Lagerbestand | gilt nicht | 843'448 | 79'024 am 31.12. |
| D | Umsatz | gilt | 4'299'423.38 | 4'299'423.38 |

So rechnet man den Jahreswert richtig:

- A: die verschiedenen Kundennummern des ganzen Jahres zählen.
- B: stornierte Bestellungen des Jahres geteilt durch alle Bestellungen des Jahres.
- C: Bestand am Stichtag 31.12. oder Mittel der Tagesbestände, je nach Frage.
- D: Summe der Monatswerte, wie vorgeschlagen.

### Gegenbeispiele

- Regel A: Kundin K1 bestellt im Januar und im Februar. Nach der Regel ergibt das 1 + 1 = 2, richtig ist 1.
- Regel B: Im Januar gibt es eine Bestellung, und sie ist storniert (100 %). Im Februar gibt es neun, keine davon storniert (0 %). Nach der Regel ergibt das 50 %, richtig ist 1 von 10, also 10 %.
- Regel C: Ein Artikel liegt Ende Januar und Ende Februar mit je 10 Stück an Lager. Nach der Regel sind das 20 Stück, vorhanden sind 10.

Ein einziges Gegenbeispiel widerlegt eine Regel. Ein Beispiel, bei dem eine Regel stimmt, beweist dagegen nichts. Für Regel D braucht es eine Begründung: Jede Position gehört zu genau einem Monat, also ergeben die Monatssummen zusammen die Jahressumme.

### Begründung

Am Datenbestand zählt Regel A 11'630 Kundinnen und Kunden zu viel, weil 9'430 von ihnen in mehr als einem Monat bestellt haben. Regel B liegt 0.11 Prozentpunkte über der Jahresquote. Regel C ergibt mehr als das Zehnfache des Bestands am Jahresende.

Regel B gilt sicher, wenn alle Monate gleich viele Bestellungen haben oder alle dieselbe Quote. Sonst gilt sie nur, wenn sich die Abweichungen zufällig aufheben. Die Jahresquote ist der Mittelwert der Monatsquoten, gewichtet mit der Zahl der Bestellungen je Monat. 2025 hat der Dezember mit 8'030 Bestellungen die tiefste Quote (13.90 %), der Februar mit 3'044 Bestellungen eine hohe (15.05 %). Der ungewichtete Mittelwert gibt beiden Monaten dasselbe Gewicht und liegt deshalb über der Jahresquote. Gross wird die Abweichung, wenn ein Monat mit vielen Bestellungen eine ganz andere Quote hat als die übrigen, etwa ein Aktionsmonat mit vielen Stornierungen. Regel A gilt genau dann, wenn niemand in zwei verschiedenen Monaten bestellt.

Die Folie «Merkmal, Kennzahl und Additivität» nennt für 2025 eine Stornoquote von 14.7 %. Dort ist der stornierte Umsatz durch den Umsatz aller Bestellungen geteilt, hier zählt die Quote Bestellungen. Auch das gehört zur Definition einer Kennzahl.

### Mehrere vertretbare Jahreswerte für den Lagerbestand

| Jahreswert | Stück | Frage, die er beantwortet |
|---|---:|---|
| Bestand am 31.12. | 79'024 | Was liegt am Jahresende an Lager? |
| Mittel der Tagesbestände, 357 Tage mit Daten | 69'543.73 | Wie viel lag im Jahr durchschnittlich an Lager? |
| Mittel der zwölf Monatsendbestände | 70'287.33 | Näherung für den mittleren Bestand |
| Summe der zwölf Monatsendbestände | 843'448 | keine |

Jede der drei ersten Zahlen ist richtig, wenn die Frage dazu genannt ist. Ein Bestand lässt sich über Artikel und Lager summieren, aber nicht über die Zeit.

### Typische Denkfehler

- Wenn die Summe falsch ist, nehmen viele den Mittelwert. Bei Regel B ist gerade der Mittelwert die falsche Regel.
- 0.11 Prozentpunkte gelten als Rundung. Die Abweichung ist aber systematisch. Sie folgt aus der ungleichen Verteilung der Bestellungen auf die Monate und kann in einem anderen Jahr viel grösser sein.
- Die Summe der Monatskunden gilt als sinnlos. Sie beantwortet eine andere Frage: 55'650 Kundenmonate, also Paare aus Kundin und Monat mit mindestens einer Bestellung. Falsch wird die Zahl erst mit der Bezeichnung «Kundinnen und Kunden».
- Das Beispiel in der Aufgabe scheint Regel D zu bestätigen. Ein Beispiel, bei dem eine Regel stimmt, beweist aber nichts.

### Leitfragen für die Besprechung

Im Plenum, 6 Minuten. Zwei Paare zeigen je ein Gegenbeispiel, danach werden die Zahlen aus Schritt 3 verglichen.

1. Welche Regel haben Sie in Schritt 1 falsch eingeschätzt, und welches Gegenbeispiel hat Sie umgestimmt?
2. Regel B liegt am Datenbestand nur 0.11 Prozentpunkte daneben. Würden Sie sie in der Jahresübersicht trotzdem ersetzen, und wie erklären Sie das dem Kollegen?
3. Welche Frage beantwortet die Summe 55'650, und wie müsste die Zeile in der Übersicht heissen, damit sie stimmt?
4. Woran erkennen Sie in einem fremden Bericht, ob sich eine Kennzahl über Monate addieren lässt?

</details>
