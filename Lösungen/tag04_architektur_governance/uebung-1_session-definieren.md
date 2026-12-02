# Session definieren

Aufgabe: [tag04_architektur_governance/uebung-1_session-definieren.md](../../tag04_architektur_governance/uebung-1_session-definieren.md)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Suchen Sie im ersten Ausschnitt die Pausen über 30 Minuten, im zweiten die verschiedenen sitzung_id. Für den Glossareintrag zählt, was die Geschäftsleitung mit der Zahl vergleichen will und wer die Berechnung nachvollziehen kann.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Ein Glossareintrag hat sieben Felder: Begriff, Definition, Abgrenzung, Berechnung, Zuständig, Systeme, Stand. Die Abgrenzung nennt, womit der Begriff verwechselt wird. Die Berechnung ist so genau, dass zwei Personen dieselbe Zahl erhalten, auch wenn morgen eine Nachlieferung kommt.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

#### Die beiden Ausschnitte

| Ausschnitt | 30-Minuten-Regel | sitzung_id |
|---|---:|---:|
| V51b9cd1f | 2 | 1 |
| V0015f087 | 1 | 2 |

Bei V51b9cd1f bleibt die sitzung_id bis zur Kasse offen, auch über einen Tag hinweg; nach der Regel ist die Kasse 24 Stunden später eine neue Session. Bei V0015f087 vergibt der Tracker nach knapp 10 Minuten Pause und einem Wechsel des Kanals eine neue sitzung_id; nach der Regel ist es dieselbe Session.

#### Glossareintrag

| Feld | Eintrag |
|---|---|
| Begriff | Session |
| Definition | zusammenhängende Folge von Events eines Besuchers im Webshop, ohne Pause von mehr als 30 Minuten |
| Abgrenzung | nicht die sitzung_id des Trackers (2025: 184'061); diese bleibt bis zur Kasse offen, auch über Tage, und beginnt teils innerhalb von 30 Minuten neu. Nicht Besucher (2025: 143'698). |
| Berechnung | Events nach event_id dedupliziert, nur Events vor dem 1.1.2026, 0.00 Uhr UTC; je besucher_id nach Zeitpunkt sortiert; neue Session, wenn der Abstand zum vorherigen Event mehr als 30 Minuten beträgt. 2025: 206'089 |
| Zuständig | Owner: Leitung E-Commerce; Steward: Web-Analyse |
| Systeme | Web-Tracking (Event Stream), Datenplattform (Berechnung), Monatsbericht an die Geschäftsleitung |
| Stand | Datum des Entscheids, Version 1.0 |

#### Geltungsebenen

| Festlegung | Ebene | Begründung |
|---|---|---|
| a) Definition «Session» im Monatsbericht | unternehmensweit | Die Geschäftsleitung, das Marketing und das Controlling müssen dieselbe Zahl verwenden. |
| b) Abgebrochener Warenkorb | domänenweit | Zwei Teams desselben Bereichs verwenden die Festlegung, ausserhalb des E-Commerce niemand; die Leitung E-Commerce entscheidet. |
| c) Farben im Dashboard | lokal | Nur ein Team ist betroffen, und keine Zahl ändert sich. |
| d) Search und Adwords als derselbe Kanal | unternehmensweit | Controlling und Marketing arbeiten mit dem Umsatz je Kanal; auf Search entfallen 40'947 von 58'110 Bestellungen (70.5 %). |

Zu b): Würde das Controlling die abgebrochenen Warenkörbe als Kennzahl im Monatsbericht führen, wäre auch diese Festlegung unternehmensweit.

### Begründung

Die beiden Ausschnitte stehen für zwei Muster im ganzen Jahr. 34'409 sitzung_id enthalten eine Pause von 24 bis 96 Stunden, und das Event nach der Pause ist immer eine Kasse; dort zählt die Regel eine Session mehr. Umgekehrt enthalten 10'141 Sessions nach der Regel mehrere sitzung_id, zusammen 12'381 zusätzliche, darunter 7'351 mit einem Wechsel des Kanals; dort zählt die Regel weniger. Die beiden Muster erklären die ganze Differenz von 22'028 Sessions: Zu den 184'061 sitzung_id kommen 34'409 Sessions hinzu, 12'381 fallen weg, und es bleiben 206'089.

Für den Bericht an die Geschäftsleitung empfiehlt sich die 30-Minuten-Regel. Sie ist in der Web-Analyse üblich und damit mit externen Zahlen vergleichbar. Sie lässt sich aus dem Event Stream nachrechnen und hängt nicht von einer undokumentierten Regel des Trackers ab, die sich mit dem nächsten Update ändern kann.

Die Berechnung nennt die Deduplizierung nach event_id und die Grenze des Jahres. Sonst zählen die 1'500 doppelt gelieferten Events doppelt, und die Events aus dem Januar 2026 landen im Jahr 2025.

Wer die sitzung_id wählt, ist nicht falsch, muss aber die Abgrenzung umgekehrt formulieren. Falsch ist nur, beide Zahlen ohne Definition nebeneinander zu berichten.

Folge einer zu tief gewählten Ebene, am Beispiel a): Legt jedes Team die Session selbst fest, erreichen 206'089 und 184'061 dieselbe Geschäftsleitung. Sie diskutiert dann die Differenz statt der Entwicklung.

### Typische Denkfehler

- Eine der beiden Zahlen für falsch halten. Beide sind korrekt berechnet, nach verschiedenen Definitionen.
- Die Berechnung ohne Deduplizierung und ohne Grenze des Jahres angeben. Dann ergibt jede Nachlieferung eine andere Zahl.
- Den abgebrochenen Warenkorb lokal einstufen, weil er nur im E-Commerce vorkommt. Zwei Teams verwenden ihn, also entscheidet die Leitung des Bereichs.

</details>
