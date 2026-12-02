# Generiertes SQL prüfen

Aufgabe: [tag07_sql/uebung-2_generiertes-sql-pruefen.sql](../../tag07_sql/uebung-2_generiertes-sql-pruefen.sql)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Bestimmen Sie den Grain jeder Tabelle im FROM: Was ist eine Zeile in SHOP.RAW.BESTELLPOSITION, was in CRM.RAW.KUNDE? Über welche Zeilen mittelt AVG danach?

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Vergleichen Sie die Zeilenzahl nach den Joins (Schritt 2) mit den 71'633 Positionen und die Zahl der Bestellungen mit 49'446. Ein Bestellwert ist die Summe der Positionen einer Bestellung: Erst je Bestellung summieren, dann je Segment mitteln. Für die Lücken passen `IS DISTINCT FROM`, `LEFT JOIN` und die Expression aus der Spaltenliste.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-SQL: [uebung-2_generiertes-sql-pruefen_loesung.sql](uebung-2_generiertes-sql-pruefen_loesung.sql)

### Schritt 1: Grain

AVG mittelt über Zeilen der Form «Position mal Kundenzeile im CRM». Gemeint ist eine Zeile je Bestellung mit ihrem Bestellwert.

### Schritt 2: Zeilen

Nach den Joins stehen 183'783 Zeilen aus 48'125 Bestellungen. Erwartet wären 71'633 Positionen aus 49'446 Bestellungen.

### Schritt 3: Fehler

| Stelle | Fehler | Fehlerart | Kontrollwert |
|---|---|---|---|
| `JOIN CRM.RAW.KUNDE` | Die Tabelle hat eine Zeile je Abzug und Kunde, dazu Dubletten. Jede Position erscheint so oft, wie ihr Kunde Zeilen hat (bis zu sechsmal). 41'131 Positionen zählen in mehr als einem Segment. | logisch (Fan-out) | 183'783 Zeilen statt 71'633; 262'878 Zeilen für 94'043 Kunden |
| `AVG(p.menge * ...)` | Mittelwert je Position statt je Bestellung | logisch | Umsatz geteilt durch Bestellungen: 86.95 CHF über alle Segmente |
| `b.status <> 'storniert'` | verliert die 25 Bestellungen ohne Status | logisch (NULL) | 49'428 statt 49'453 Bestellungen |
| `JOIN` statt `LEFT JOIN` | verliert Bestellungen ohne Stammsatz im CRM, davon 1'296 nicht storniert | logisch | 48'125 statt 49'446 Bestellungen |

Die Umrechnung des Dezimalkommas im Preis ist korrekt, aber im Raw Layer wiederholt. Der Core Layer erledigt sie einmal für alle Queries.

### Schritt 4: Korrigierte Fassung

Lücken: `WHERE b.status IS DISTINCT FROM 'storniert'`, `LEFT JOIN ARBEIT.CORE.KUNDE k`, `GROUP BY COALESCE(k.segment, 'ohne Stammsatz')`.

| Segment | Bestellungen | Bestellwert (CHF) |
|---|---:|---:|
| geschaeft | 5'148 | 211.30 |
| grosskunde | 65 | 629.96 |
| neu | 6'079 | 85.80 |
| ohne Stammsatz | 1'296 | 90.15 |
| privat | 36'858 | 68.70 |

Die Bestellungen ergeben zusammen 49'446. Die Zahl für die Präsentation lautet 68.70 CHF statt 51.09 CHF, mit dem Vermerk: Segment nach Stand des CRM vom 15.11.2025. Das Segment zum Zeitpunkt der Bestellung liefert erst die historisierte Kundendimension (Übung 4).

### Typische Denkfehler

- Eine Query für richtig halten, weil sie ohne Fehlermeldung läuft und plausible Beträge zeigt.
- Nur den ersten gefundenen Fehler korrigieren. Jede Stelle verschiebt das Ergebnis für sich.
- AVG über einer Tabelle mit dem falschen Grain; vor dem Mitteln steht immer die Frage, was eine Zeile ist.

</details>
