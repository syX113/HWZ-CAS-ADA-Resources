# Session definieren

Aufgabe: [tag04_architektur_governance/uebung-1_session-definieren.md](../../tag04_architektur_governance/uebung-1_session-definieren.md)

<details>
<summary><strong>Tipp 1</strong></summary>

Suchen Sie im ersten Ausschnitt die Pausen über 30 Minuten und im zweiten die verschiedenen sitzung_id. Beim Glossareintrag kommt es darauf an, womit die Geschäftsleitung die Zahl vergleichen will und wer die Berechnung nachvollziehen kann.

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

In die Abgrenzung gehört, womit der Begriff verwechselt wird. Die Berechnung muss so genau sein, dass zwei Personen dieselbe Zahl erhalten, auch wenn morgen eine Nachlieferung kommt.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Weshalb die beiden Zahlen abweichen

| Ausschnitt | Sessions nach der 30-Minuten-Regel | verschiedene sitzung_id |
|---|---:|---:|
| V51b9cd1f | 2 | 1 |
| V0015f087 | 1 | 2 |

Bei V51b9cd1f bleibt die sitzung_id bis zur Kasse offen. Die Kasse folgt erst 24 Stunden später und ist nach der 30-Minuten-Regel eine neue Session. Bei V0015f087 vergibt der Tracker nach knapp 10 Minuten Pause und einem Wechsel des Kanals eine neue sitzung_id, nach der Regel läuft dieselbe Session weiter.

Beide Fälle kommen im ganzen Jahr vor. 34'409 sitzung_id enthalten eine Pause von 24 bis 96 Stunden, und das Event danach ist immer eine Kasse; hier zählt die Regel eine Session mehr. Umgekehrt umfassen 10'141 Sessions nach der Regel mehrere sitzung_id, zusammen 12'381 zusätzliche, davon 7'351 mit einem Wechsel des Kanals. Das erklärt die ganze Differenz: 184'061 plus 34'409 minus 12'381 ergibt 206'089.

### Glossareintrag

| Feld | Eintrag |
|---|---|
| Begriff | Session |
| Definition | zusammenhängende Folge von Events eines Besuchers im Webshop, ohne Pause von mehr als 30 Minuten |
| Abgrenzung | nicht die sitzung_id des Trackers (2025: 184'061); diese bleibt bis zur Kasse offen, auch über Tage, und beginnt teils innerhalb von 30 Minuten neu. Nicht Besucher (2025: 143'698). |
| Berechnung | Events nach event_id dedupliziert, nur Events vor dem 1.1.2026, 0.00 Uhr UTC; je besucher_id nach Zeitpunkt sortiert; neue Session, wenn der Abstand zum vorherigen Event mehr als 30 Minuten beträgt. 2025: 206'089 |
| Zuständig | Owner: Leitung E-Commerce; Steward: Web-Analyse |
| Systeme | Web-Tracking (Event Stream), Datenplattform (Berechnung), Monatsbericht an die Geschäftsleitung |
| Stand | Datum des Entscheids, Version 1.0 |

Für den Bericht empfiehlt sich die 30-Minuten-Regel, weil sie in der Web-Analyse üblich ist und sich damit auch externe Zahlen vergleichen lassen. Sie lässt sich ausserdem aus dem Event Stream nachrechnen. Nach welcher Regel der Tracker seine sitzung_id vergibt, ist nicht dokumentiert, und sie kann sich mit jedem Update ändern.

Auch die sitzung_id ist vertretbar, wenn die Abgrenzung entsprechend umgekehrt formuliert wird. Die beiden Zahlen dürfen nur nicht ohne Definition nebeneinander im Bericht stehen.

Die Deduplizierung nach event_id und die Grenze des Jahres gehören in die Berechnung. Ohne sie zählen die 1'500 doppelt gelieferten Events zweimal, die Events aus dem Januar 2026 landen im Jahr 2025, und jede Nachlieferung ergibt eine andere Zahl.

### Geltungsebenen

| Festlegung | Ebene | Begründung |
|---|---|---|
| a) Definition «Session» im Monatsbericht | unternehmensweit | Geschäftsleitung, Marketing und Controlling müssen dieselbe Zahl verwenden. |
| b) Abgebrochener Warenkorb | domänenweit | Zwei Teams des E-Commerce arbeiten damit, ausserhalb des Bereichs niemand. Die Leitung E-Commerce entscheidet. |
| c) Farben im Dashboard | lokal | Nur ein Team ist betroffen, und keine Zahl ändert sich. |
| d) Search und Adwords als derselbe Kanal | unternehmensweit | Controlling und Marketing arbeiten mit dem Umsatz je Kanal. Auf Search entfallen 40'947 von 58'110 Bestellungen (70.5 %). |

Der abgebrochene Warenkorb kommt zwar nur im E-Commerce vor, betrifft dort aber zwei Teams und ist deshalb nicht lokal. Nähme das Controlling die abgebrochenen Warenkörbe als Kennzahl in den Monatsbericht auf, wäre auch diese Festlegung unternehmensweit.

Wird die Ebene bei a) zu tief gewählt, legt jedes Team die Session selbst fest. Dann liegen der Geschäftsleitung wieder 206'089 und 184'061 vor.

</details>
