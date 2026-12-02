# Session definieren

Aufgabe: [tag04_architektur_governance/uebung-1_session-definieren.md](../../tag04_architektur_governance/uebung-1_session-definieren.md)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Zählen Sie im ersten Ausschnitt die Pausen über 30 Minuten, im zweiten die verschiedenen sitzung_id. Für den Glossareintrag zählt, was die Geschäftsleitung mit der Zahl vergleichen will und wer die Berechnung nachvollziehen kann.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Ein Glossareintrag hat sieben Felder: Begriff, Definition, Abgrenzung, Berechnung, Zuständig, Systeme, Stand. Die Abgrenzung nennt, womit der Begriff verwechselt wird. Die Berechnung ist so genau, dass zwei Personen dieselbe Zahl erhalten.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

#### Zählung der Ausschnitte

| Ausschnitt | 30-Minuten-Regel | sitzung_id |
|---|---:|---:|
| V51b9cd1f | 2 | 1 |
| V0015f087 | 1 | 2 |

Bei V51b9cd1f ist die Kasse 24 Stunden später nach der Regel eine neue Session. Bei V0015f087 dauert die Pause knapp 10 Minuten.

#### Glossareintrag

| Feld | Eintrag |
|---|---|
| Begriff | Session |
| Definition | zusammenhängende Folge von Events eines Besuchers im Webshop, ohne Pause von mehr als 30 Minuten |
| Abgrenzung | nicht die sitzung_id des Trackers (2025: 184'061); diese bleibt bis zur Kasse offen, auch über Tage, und beginnt teils innerhalb von 30 Minuten neu. Nicht Besucher (2025: 143'698). |
| Berechnung | Events nach event_id dedupliziert, nur vor dem Ladeschnitt 1.1.2026 00:00 UTC; je besucher_id nach Zeitpunkt sortiert; neue Session, wenn der Abstand zum vorherigen Event mehr als 30 Minuten beträgt. Ein Bot-Filter wird hier mit Schwelle genannt, falls er gilt. 2025: 206'089 |
| Zuständig | Data Owner: Leitung E-Commerce; Pflege: Data Steward Web-Analyse |
| Systeme | Web-Tracking (Event Stream), Datenplattform (Berechnung), Monatsbericht an die Geschäftsleitung |
| Stand | Datum des Entscheids, Version 1.0 |

#### Geltungsebenen

| Festlegung | Ebene | Begründung |
|---|---|---|
| a) Definition «Session» im Monatsbericht | unternehmensweit | Geschäftsleitung, Marketing und Controlling verwenden dieselbe Zahl |
| b) Schwelle für Bot-Traffic | lokal | nur die Web-Analyse nutzt die gefilterte Zahl |
| c) Search und Adwords als derselbe Kanal | unternehmensweit | Controlling berichtet Umsatz je Kanal, Marketing steuert Kampagnen damit; Search trägt 40'947 von 58'110 Bestellungen (70.5 %) |
| d) Farben im Dashboard | lokal | nur ein Team betroffen, keine Zahl ändert sich |

Zu b): Die Schwelle bleibt lokal, solange nur die Web-Analyse die gefilterte Zahl nutzt. Sie wird domänenweit, sobald das Marketing gefilterte Sessions berichtet. Fliesst der Filter in a) ein, gehört die Schwelle zur unternehmensweiten Definition.

### Begründung

Die beiden Ausschnitte stehen für zwei Muster im ganzen Jahr:

- 34'409 sitzung_id enthalten eine Pause von 24 bis 96 Stunden. Das Event nach der Pause ist immer eine Kasse. Die Regel zählt hier je eine Session mehr.
- 10'141 Sessions nach der Regel enthalten mehrere sitzung_id, zusammen 12'381 zusätzliche. Darunter sind 7'351 mit einem Wechsel des Kanals. Die Regel zählt hier weniger.

184'061 + 34'409 - 12'381 = 206'089. Die Differenz von 22'028 Sessions, 12 % mehr als nach sitzung_id, ist vollständig erklärt.

Für den Bericht an die Geschäftsleitung empfiehlt sich die 30-Minuten-Regel. Sie ist in der Web-Analyse üblich und damit mit externen Zahlen vergleichbar. Sie lässt sich aus dem Event Stream nachrechnen und hängt nicht von einer undokumentierten Regel des Trackers ab, die sich mit dem nächsten Update ändern kann.

Wer die sitzung_id wählt, ist nicht falsch, muss aber die Abgrenzung umgekehrt formulieren. Falsch ist nur, beide Zahlen ohne Definition nebeneinander zu berichten.

Folge einer zu tief gewählten Ebene, am Beispiel a): Legt jedes Team die Session selbst fest, erreichen 206'089 und 184'061 dieselbe Geschäftsleitung. Sie diskutiert dann die Differenz statt der Entwicklung.

### Typische Denkfehler

- Eine der beiden Zahlen für falsch halten. Beide sind korrekt berechnet, nach verschiedenen Definitionen.
- Die Berechnung ohne Deduplizierung und ohne Ladeschnitt angeben. Dann ergeben die Nachlieferungen jeden Tag eine andere Zahl.

</details>
