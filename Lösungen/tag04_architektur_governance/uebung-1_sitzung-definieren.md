# Sitzung definieren

<details>
<summary>Tipp 1</summary>

Zählen Sie im ersten Ausschnitt die Pausen über 30 Minuten, im zweiten die verschiedenen sitzung_id. Für den Glossareintrag zählt, was die Geschäftsleitung mit der Zahl vergleichen will und wer die Berechnung nachvollziehen kann.

</details>

<details>
<summary>Tipp 2</summary>

Ein Glossareintrag hat sieben Felder: Begriff, Definition, Abgrenzung, Berechnung, Zuständig, Systeme, Stand. Die Abgrenzung nennt, womit der Begriff verwechselt wird. Die Berechnung ist so genau, dass zwei Personen dieselbe Zahl erhalten.

</details>

<details>
<summary>Lösung</summary>

### 1. Zählung der Ausschnitte

| Ausschnitt | 30-Minuten-Regel | sitzung_id |
|---|---:|---:|
| V51b9cd1f | 2, die Kasse 24 Stunden später ist eine neue Sitzung | 1 |
| V0015f087 | 1, die Pause dauert knapp 10 Minuten | 2 |

Die beiden Ausschnitte stehen für zwei Muster im ganzen Jahr:

- 34'409 sitzung_id enthalten eine Pause von 24 bis 96 Stunden. Das Ereignis nach der Pause ist immer eine Kasse. Die Regel zählt hier je eine Sitzung mehr.
- 10'141 Sitzungen nach der Regel enthalten mehrere sitzung_id, zusammen 12'381 zusätzliche. Darunter sind 7'351 mit einem Wechsel des Kanals. Die Regel zählt hier weniger.

184'061 + 34'409 - 12'381 = 206'089. Die Differenz von 22'028 Sitzungen (12 %) ist vollständig erklärt.

### 2. Glossareintrag

Für den Bericht an die Geschäftsleitung empfiehlt sich die 30-Minuten-Regel. Sie ist in der Web-Analyse üblich und damit mit externen Zahlen vergleichbar. Sie lässt sich aus dem Ereignisstrom nachrechnen und hängt nicht von einer undokumentierten Regel des Trackers ab, die sich mit dem nächsten Update ändern kann.

| Feld | Eintrag |
|---|---|
| Begriff | Sitzung |
| Definition | zusammenhängende Folge von Ereignissen eines Besuchers im Webshop, ohne Pause von mehr als 30 Minuten |
| Abgrenzung | nicht die sitzung_id des Trackers (2025: 184'061); diese bleibt bis zur Kasse offen, auch über Tage, und beginnt teils innerhalb von 30 Minuten neu. Nicht Besucher (2025: 143'698). |
| Berechnung | Ereignisse nach event_id dedupliziert, nur vor dem Ladeschnitt 1.1.2026 00:00 UTC; je besucher_id nach Zeitpunkt sortiert; neue Sitzung, wenn der Abstand zum vorherigen Ereignis mehr als 30 Minuten beträgt. Ein Bot-Filter wird hier mit Schwelle genannt, falls er gilt. 2025: 206'089 |
| Zuständig | Data Owner: Leitung Marketing; Pflege: Data Steward Web-Analyse |
| Systeme | Web-Tracking (Ereignisstrom), Datenplattform (Berechnung), Monatsbericht an die Geschäftsleitung |
| Stand | Datum des Entscheids, Version 1.0 |

Wer die sitzung_id wählt, ist nicht falsch, muss aber die Abgrenzung umgekehrt formulieren. Falsch ist nur, beide Zahlen ohne Definition nebeneinander zu berichten.

### 3. Geltungsebenen

| Festlegung | Ebene | Begründung |
|---|---|---|
| a) Definition «Sitzung» im Monatsbericht | unternehmensweit | Geschäftsleitung, Marketing und Controlling verwenden dieselbe Zahl |
| b) Schwelle für Bot-Verkehr | lokal, solange nur die Web-Analyse die gefilterte Zahl nutzt | wird domänenweit, sobald das Marketing gefilterte Sitzungen berichtet; fliesst der Filter in a) ein, gehört die Schwelle zur unternehmensweiten Definition |
| c) Search und Adwords als derselbe Kanal | unternehmensweit | Controlling berichtet Umsatz je Kanal, Marketing steuert Kampagnen damit; Search trägt 40'947 von 58'110 Bestellungen (70.5 %) |
| d) Farben im Dashboard | lokal | nur ein Team betroffen, keine Zahl ändert sich |

Folge einer zu tief gewählten Ebene, am Beispiel a): Legt jedes Team die Sitzung selbst fest, erreichen 206'089 und 184'061 dieselbe Geschäftsleitung. Sie diskutiert dann die Differenz statt der Entwicklung.

### Typische Denkfehler

- Eine der beiden Zahlen für falsch halten. Beide sind korrekt berechnet, nach verschiedenen Definitionen.
- Die Berechnung ohne Deduplizierung und ohne Ladeschnitt angeben. Dann ergeben die Nachlieferungen jeden Tag eine andere Zahl.

</details>
