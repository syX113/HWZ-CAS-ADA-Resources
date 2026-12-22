# Jahreswerte aus Monatswerten

Aufgabe: [tag05_python/kurzuebung-1_jahreswerte-aus-monatswerten.ipynb](../../tag05_python/kurzuebung-1_jahreswerte-aus-monatswerten.ipynb)

<details>
<summary><strong>Tipp 1</strong></summary>

Lässt sich der Jahreswert allein aus den zwölf Monatswerten bilden, ohne in die Bestellungen zu schauen? Für ein Gegenbeispiel genügt meist eine Kundin oder ein Artikel, der in zwei Monaten vorkommt, oder ein Monat, der viel grösser ist als der andere.

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Bausteine für die Gegenbeispiele:

- Regel A: dieselbe Kundin bestellt im Januar und im Februar.
- Regel B: ein Monat mit einer einzigen, stornierten Bestellung und ein Monat mit neun Bestellungen ohne Storno.
- Regel C: ein Artikel, dessen Bestand sich zwei Monate lang nicht ändert.

Für Schritt 4 schreiben Sie die Jahresquote als Summe der stornierten Bestellungen geteilt durch die Summe aller Bestellungen. Was müsste in allen Monaten gleich sein, damit der Mittelwert der Monatsquoten dasselbe ergibt?

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-Notebook: [kurzuebung-1_jahreswerte-aus-monatswerten_loesung.ipynb](kurzuebung-1_jahreswerte-aus-monatswerten_loesung.ipynb)

Nur Regel D liefert einen richtigen Jahreswert.

| Regel | Kennzahl | 2025 nach der Regel | 2025 richtig | richtige Rechnung |
|---|---|---:|---:|---|
| A | Kundinnen und Kunden | 55'650 | 44'020 | verschiedene Kundennummern des ganzen Jahres zählen |
| B | Stornoquote | 15.01 % | 14.90 % | stornierte Bestellungen des Jahres durch alle Bestellungen des Jahres |
| C | Lagerbestand | 843'448 | 79'024 | Bestand am 31.12. |
| D | Umsatz | 4'299'423.38 | 4'299'423.38 | Summe der Monatswerte |

### Gegenbeispiele

- Regel A: Kundin K1 bestellt im Januar und im Februar. Nach der Regel sind das 2 Kundinnen, richtig ist 1.
- Regel B: Im Januar gibt es eine Bestellung, und sie ist storniert (100 %). Im Februar gibt es neun, keine davon storniert (0 %). Nach der Regel ergibt das 50 %, richtig ist 1 von 10, also 10 %.
- Regel C: Ein Artikel liegt Ende Januar und Ende Februar mit je 10 Stück an Lager. Nach der Regel sind das 20 Stück, vorhanden sind 10.

Regel D gilt, weil jede Position zu genau einem Monat gehört und die Monatssummen deshalb zusammen die Jahressumme ergeben. Das Beispiel in der Aufgabe allein wäre noch kein Beweis dafür.

### Abweichungen am Datenbestand

Regel A zählt 11'630 Kundinnen und Kunden zu viel, weil 9'430 von ihnen in mehr als einem Monat bestellt haben. Brauchbar ist die Summe 55'650 trotzdem, wenn sie richtig angeschrieben ist: Sie zählt Kundenmonate, also Paare aus Kundin und Monat mit mindestens einer Bestellung.

Regel C ergibt mehr als das Zehnfache des Bestands am Jahresende. Einen Bestand kann man über Artikel und Lager summieren, aber nicht über die Zeit. Welcher Jahreswert passt, hängt von der Frage ab:

| Jahreswert | Stück | Frage |
|---|---:|---|
| Bestand am 31.12. | 79'024 | Was liegt am Jahresende an Lager? |
| Mittel der Tagesbestände, 357 Tage mit Daten | 69'543.73 | Wie viel lag im Jahr durchschnittlich an Lager? |
| Mittel der zwölf Monatsendbestände | 70'287.33 | dasselbe, näherungsweise aus dem Monatsbericht |

### Regel B (Schritt 4)

Die Jahresquote ist der Mittelwert der Monatsquoten, gewichtet mit der Zahl der Bestellungen je Monat. Der einfache Mittelwert trifft sie sicher, wenn alle Monate gleich viele Bestellungen oder alle dieselbe Quote haben, sonst nur zufällig.

2025 hat der Dezember mit 8'030 Bestellungen die tiefste Quote (13.90 %), der Februar mit 3'044 Bestellungen eine hohe (15.05 %). Der einfache Mittelwert gibt beiden Monaten dasselbe Gewicht und liegt deshalb 0.11 Prozentpunkte zu hoch. Mit Rundung hat das nichts zu tun. In einem Jahr mit einem grossen Aktionsmonat und vielen Stornierungen kann die Abweichung viel grösser werden.

Regel A gilt genau dann, wenn niemand in zwei verschiedenen Monaten bestellt.

Die Quote zählt hier Bestellungen. Nach Umsatz gerechnet beträgt sie 2025 14.7 % (740'262.21 von 5'039'685.59 CHF). Welche der beiden gemeint ist, muss im Bericht stehen.

### Fürs Plenum (6 Minuten)

Zwei Paare zeigen je ein Gegenbeispiel, danach werden die Zahlen aus Schritt 3 verglichen.

1. Regel B liegt nur 0.11 Prozentpunkte daneben. Würden Sie sie in der Jahresübersicht trotzdem ersetzen, und wie erklären Sie das dem Kollegen?
2. Wie müsste die Zeile mit der Zahl 55'650 heissen, damit sie stimmt?
3. Woran erkennen Sie in einem fremden Bericht, ob sich eine Kennzahl über Monate addieren lässt?

</details>
