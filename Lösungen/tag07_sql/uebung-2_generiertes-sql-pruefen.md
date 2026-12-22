# Generiertes SQL prüfen

Aufgabe: [tag07_sql/uebung-2_generiertes-sql-pruefen.sql](../../tag07_sql/uebung-2_generiertes-sql-pruefen.sql)

<details>
<summary><strong>Tipp 1</strong></summary>

Bestimmen Sie den Grain jeder Tabelle im FROM: Was ist eine Zeile in SHOP.RAW.BESTELLPOSITION, was in CRM.RAW.KUNDE? Über welche Zeilen mittelt AVG danach?

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Vergleichen Sie die Zeilenzahl nach den Joins (Schritt 2) mit den 71'633 Positionen und die Zahl der Bestellungen mit 49'446. Ein Bestellwert ist die Summe der Positionen einer Bestellung: zuerst je Bestellung summieren, dann je Segment mitteln. In die Lücken passen `IS DISTINCT FROM`, `LEFT JOIN` und der Ausdruck aus der Spaltenliste.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-SQL: [uebung-2_generiertes-sql-pruefen_loesung.sql](uebung-2_generiertes-sql-pruefen_loesung.sql)

Die Zahl darf so nicht in die Präsentation. Der richtige Wert für «privat» ist 68.70 CHF statt 51.09 CHF, mit dem Vermerk «Segment nach Stand des CRM vom 15.11.2025».

### Worüber die Query mittelt (Schritte 1 und 2)

`AVG` mittelt über Positionen, und jede Position erscheint so oft, wie ihr Kunde Zeilen in CRM.RAW.KUNDE hat. Gemeint ist eine Zeile je Bestellung mit ihrem Bestellwert. Nach den Joins stehen 183'783 Zeilen aus 48'125 Bestellungen, erwartet wären 71'633 Positionen aus 49'446 Bestellungen.

### Die vier Fehler (Schritt 3)

| Stelle | Fehler | Kontrollwert |
|---|---|---|
| `JOIN CRM.RAW.KUNDE` | Fan-out über Abzüge und Dubletten | 183'783 Zeilen statt 71'633 |
| `AVG(p.menge * ...)` | Mittelwert je Position statt je Bestellung | 86.95 CHF über alle Segmente |
| `b.status <> 'storniert'` | verliert 25 Bestellungen ohne Status | 49'428 statt 49'453 |
| `JOIN` statt `LEFT JOIN` | verliert 1'296 nicht stornierte Bestellungen ohne Stammsatz | 48'125 statt 49'446, darin auch die 25 ohne Status |

Alle vier sind logische Fehler: Die Query läuft und beantwortet eine andere als die gestellte Frage. Jeder verschiebt das Ergebnis für sich, es genügt also nicht, den ersten zu beheben.

CRM.RAW.KUNDE hat 262'878 Zeilen für 94'043 Kunden, je Abzug eine und dazu Dubletten. Eine Position erscheint dadurch bis zu sechsmal, und 41'131 Positionen zählen in mehr als einem Segment. Den Kontrollwert 86.95 CHF liefert ein zweiter Weg ohne AVG, 4'299'423.38 CHF Umsatz geteilt durch 49'446 Bestellungen.

Die Umrechnung des Dezimalkommas im Preis stimmt. Im Raw Layer braucht sie aber jede Query von neuem, der Core Layer erledigt sie einmal.

### Korrigierte Fassung (Schritt 4)

In die Lücken gehören `b.status IS DISTINCT FROM 'storniert'`, `LEFT JOIN` und `COALESCE(k.segment, 'ohne Stammsatz')`.

| Segment | Bestellungen | Bestellwert (CHF) |
|---|---:|---:|
| geschaeft | 5'148 | 211.30 |
| grosskunde | 65 | 629.96 |
| neu | 6'079 | 85.80 |
| ohne Stammsatz | 1'296 | 90.15 |
| privat | 36'858 | 68.70 |

Zusammen sind es 49'446 Bestellungen. Das Segment zum Zeitpunkt der Bestellung liefert erst die historisierte Kundendimension aus Übung 4.

</details>
