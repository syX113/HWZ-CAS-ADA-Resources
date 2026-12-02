# Generiertes SQL prüfen

Aufgabe: [tag07_sql/uebung-2_generiertes-sql-pruefen.sql](../../tag07_sql/uebung-2_generiertes-sql-pruefen.sql)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Bestimmen Sie den Grain jeder Tabelle im FROM: Was ist eine Zeile in SHOP.RAW.BESTELLPOSITION, was in CRM.RAW.KUNDE? Über welche Zeilen mittelt AVG danach?

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Vergleichen Sie die Zeilenzahl nach den Joins (Schritt 2) mit den 71'633 Positionen und die Zahl der Bestellungen mit 49'446. Ein Bestellwert ist die Summe der Positionen einer Bestellung: zuerst je Bestellung summieren, dann je Segment mitteln. In die Lücken passen `IS DISTINCT FROM`, `LEFT JOIN` und der Ausdruck aus der Spaltenliste.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-SQL: [uebung-2_generiertes-sql-pruefen_loesung.sql](uebung-2_generiertes-sql-pruefen_loesung.sql)

### Ergebnis

Die Zahl darf nicht in die Präsentation. AVG mittelt über Zeilen der Form «Position mal Kundenzeile im CRM»; gemeint ist eine Zeile je Bestellung mit ihrem Bestellwert. Nach den Joins stehen 183'783 Zeilen aus 48'125 Bestellungen, erwartet wären 71'633 Positionen aus 49'446 Bestellungen.

| Stelle | Fehler | Fehlerart | Kontrollwert |
|---|---|---|---|
| `JOIN CRM.RAW.KUNDE` | Fan-out über Abzüge und Dubletten | logisch | 183'783 Zeilen statt 71'633 |
| `AVG(p.menge * ...)` | Mittelwert je Position statt je Bestellung | logisch | 86.95 CHF über alle Segmente |
| `b.status <> 'storniert'` | verliert 25 Bestellungen ohne Status | logisch | 49'428 statt 49'453 |
| `JOIN` statt `LEFT JOIN` | verliert Bestellungen ohne Stammsatz | logisch | 48'125 statt 49'446 |

Der richtige Wert für «privat» ist 68.70 CHF statt 51.09 CHF, mit dem Vermerk «Segment nach Stand des CRM vom 15.11.2025».

### Begründung

CRM.RAW.KUNDE hat eine Zeile je Abzug und Kunde, dazu Dubletten (262'878 Zeilen für 94'043 Kunden). Jede Position erscheint so oft, wie ihr Kunde Zeilen hat, bis zu sechsmal. 41'131 Positionen zählen dadurch in mehr als einem Segment. Die übrigen drei Fehler wirken unabhängig davon: AVG mittelt über Positionen, `<>` verliert die Bestellungen ohne Status, und der INNER JOIN verliert die Bestellungen ohne Stammsatz im CRM, davon 1'296 nicht stornierte. Den Mittelwert über alle Segmente liefert der zweite Weg ohne AVG: 4'299'423.38 CHF Umsatz geteilt durch 49'446 Bestellungen ergibt 86.95 CHF.

Die Umrechnung des Dezimalkommas im Preis ist korrekt, aber im Raw Layer bei jeder Query neu nötig. Der Core Layer erledigt sie einmal für alle Queries.

Die Lücken der korrigierten Fassung: `WHERE b.status IS DISTINCT FROM 'storniert'`, `LEFT JOIN ARBEIT.CORE.KUNDE k` und `GROUP BY COALESCE(k.segment, 'ohne Stammsatz')`.

| Segment | Bestellungen | Bestellwert (CHF) |
|---|---:|---:|
| geschaeft | 5'148 | 211.30 |
| grosskunde | 65 | 629.96 |
| neu | 6'079 | 85.80 |
| ohne Stammsatz | 1'296 | 90.15 |
| privat | 36'858 | 68.70 |

Zusammen sind es 49'446 Bestellungen. Das Segment ist der Stand des CRM vom 15.11.2025; das Segment zum Zeitpunkt der Bestellung liefert erst die historisierte Kundendimension aus Übung 4.

### Typische Denkfehler

- Eine Query für richtig halten, weil sie ohne Fehlermeldung läuft und plausible Beträge zeigt.
- Nur den ersten gefundenen Fehler korrigieren. Jede Stelle verschiebt das Ergebnis für sich.
- Mitteln, ohne vorher zu klären, was eine Zeile ist.

</details>
