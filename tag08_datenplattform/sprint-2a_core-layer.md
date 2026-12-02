# Sprint 2a: Core Layer

Sprint 2a dauert von 11.10 bis 11.50 Uhr.

## Auftrag

Aus Text werden Typen, aus Lieferungen ein bereinigter Bestand mit
eindeutigem Business Key. Jede Bereinigung ist eine Entscheidung. Sie steht im
Kopfkommentar, zusammen mit der Zahl der Zeilen, die sie betrifft. Nichts
verschwindet stillschweigend; was auffällt, erhält ein Kennzeichen. So kann
das Controlling später nachvollziehen, warum eine Zahl im Mart von der
Lieferung abweicht.

| Team | Datei | Objekte | Besonderheiten der Quelle |
|---|---|---|---|
| A | [sql/20_core/team-a_bestellung_kunde.sql](sql/20_core/team-a_bestellung_kunde.sql) | `core.bestellung`, `core.bestellposition`, `core.kunde_abzug` | Preise mit Dezimalkomma, Positionen ohne Bestellung, Dubletten im CRM |
| B | [sql/20_core/team-b_event_artikel.sql](sql/20_core/team-b_event_artikel.sql) | `core.event`, View `core.event_sitzung`, `core.artikel`, `core.preishistorie` | JSON, Dubletten, Timestamps in UTC, Nachlieferungen |
| C | [sql/20_core/team-c_bestand.sql](sql/20_core/team-c_bestand.sql) | `core.bestand`, `core.bestand_tag`, `core.lager` | Tage ohne Daten |
| D | [sql/20_core/team-d_retoure.sql](sql/20_core/team-d_retoure.sql) | `core.retoure`, `core.retourengrund` | Retouren ohne Bestellung, Retouren nach dem Ladeschnitt |

### Definition of Done

- Die Typen sind explizit gesetzt.
- Der Business Key ist eindeutig und mit einer Query belegt.
- Dubletten sind entfernt.
- Die Zeitzone ist nach der Vorgabe vereinheitlicht.
- Die Abweichung zum Raw Layer ist beziffert.
- Die fünf Governance-Angaben stehen, `classification` vom Quellobjekt
  geerbt.

## Tipps aus der Praxis

- Der Core Layer der Batch-Quellen wird bei jedem Lauf neu aufgebaut
  (`CREATE OR REPLACE TABLE ... AS SELECT`). Das ist wiederholbar, löscht aber
  den Kommentar; deshalb steht `COMMENT ON TABLE` in derselben Datei.
- Team B baut `core.event` nicht neu auf, sondern ergänzt per `MERGE` nur, was
  der Stream seit dem letzten Lauf liefert. Nach jeder Nachlieferung die Datei
  erneut ausführen.
- JSON in einer `VARIANT`-Spalte: `satz:event_id::VARCHAR`. Feldnamen
  unterscheiden Gross- und Kleinschreibung; ein falsch geschriebenes Feld
  liefert `NULL` ohne Fehlermeldung.
- `QUALIFY ROW_NUMBER() OVER (PARTITION BY ... ORDER BY ...) = 1` behält je
  Key genau eine Zeile.
- `CONVERT_TIMEZONE('UTC', 'Europe/Zurich', zeitpunkt_utc)` rechnet einen
  UTC-Timestamp in Schweizer Zeit um.

## Aufgabe 3.1: Core Layer aufbauen

Im Team, 30 Minuten, in der Datei des eigenen Teams.

### Ausgangslage

Das Gerüst Ihres Teams enthält die Queries. Lücken stehen dort, wo Sie
entscheiden müssen, wie bereinigt wird.

### Unterlagen

Die Datei Ihres Teams aus der Tabelle unter [Auftrag](#auftrag).

### Aufgabe

1. Füllen Sie die Lücken und führen Sie die Datei aus.
2. Beantworten Sie die Fragen im Gerüst.
3. Team B führt die Datei nach jeder Nachlieferung erneut aus und notiert die
   Zahlen je Lieferstufe.

Fertig ist die Datei, wenn sie ohne Fehler durchläuft und alle Assertions am
Ende 0 zeigen.

## Aufgabe 3.2: Bereinigen oder verwerfen

Im Team, 5 Minuten.

### Ausgangslage

Das Controlling gleicht den Umsatz der Plattform jeden Monat mit der
Buchhaltung ab. Jede Zeile, die der Core Layer verwirft oder ändert, muss es
dort erklären können. In den Quellen stecken Fälle, die nicht ins Schema
passen. Für jeden Fall entscheiden Sie: korrigieren, kennzeichnen und
behalten oder verwerfen.

### Unterlagen

| Fall | Team | Anzahl |
|---|---|---|
| Einzelpreis mit Dezimalkomma (`12,50` statt `12.50`) | A | 12 Positionen |
| Position, deren Bestellung in keiner Tagesdatei steht | A | 141 Positionen |
| Bestellung ohne Status | A | 25 Bestellungen |
| Kundenzeile doppelt im selben Abzug, Name in Grossbuchstaben | A | 37, 38 und 39 je Abzug |
| Retoure, deren Bestellnummer es nicht gibt | D | 53 Retouren |

### Aufgabe

1. Wie entscheiden Sie je Fall, und was kostet die Entscheidung?
2. Für die Preise: Um wie viele Franken unterscheidet sich der gültige Umsatz,
   wenn die zwölf Positionen verworfen statt korrigiert werden? Rechnen Sie
   mit `core.bestellposition`.

Notieren Sie je Fall Ihre Entscheidung und einen Satz Begründung.

## Aufgabe 3.3: Zwei Zahlen für Sessions

Im Team, 5 Minuten.

### Ausgangslage

Das Marketing möchte im Jahresbericht die Zahl der Sessions 2025 nennen und
fragt Team B. Nach der Erstlieferung hat Team B zwei Zahlen. Die Quelle
liefert eine `sitzung_id`; der Core Layer bildet zusätzlich Sessions nach der
Regel aus Tag 7: Eine neue Session beginnt nach mehr als 30 Minuten ohne
Event.

### Unterlagen

| Zählweise | Sessions |
|---|---:|
| `sitzung_id` der Quelle | 183'740 |
| 30-Minuten-Regel (`core.event_sitzung`) | 205'672 |

### Aufgabe

1. Woher kommt der Unterschied zwischen den beiden Zahlen?
2. Wie verändern sich die beiden Zahlen, wenn eine Nachlieferung ein Event
   nachträgt, das mitten in eine Pause von 50 Minuten fällt?
3. Wo hält die Plattform fest, welche Zählweise gilt?

Schreiben Sie zum Schluss in drei bis vier Sätzen, was Team B dem Marketing
antwortet.

> [!TIP]
> Tipps und Lösung: [Lösungen/tag08_datenplattform/sprint-2a_core-layer.md](../Lösungen/tag08_datenplattform/sprint-2a_core-layer.md)
