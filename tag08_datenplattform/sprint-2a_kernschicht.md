# Sprint 2a: Kernschicht

11.10 bis 11.50 Uhr.

## Auftrag

Aus Text werden Typen, aus Lieferungen ein bereinigter Bestand mit
eindeutigem Business Key. Jede Bereinigung ist eine Entscheidung, die im
Kopfkommentar steht und deren Wirkung beziffert ist. Nichts verschwindet
stillschweigend: Was auffällt, erhält ein Kennzeichen.

| Team | Datei | Objekte | Besonderheiten der Quelle |
|---|---|---|---|
| A | [sql/20_core/team-a_bestellung_kunde.sql](sql/20_core/team-a_bestellung_kunde.sql) | `core.bestellung`, `core.bestellposition`, `core.kunde_abzug` | Preise mit Dezimalkomma, Positionen ohne Bestellung, Dubletten im CRM |
| B | [sql/20_core/team-b_event_artikel.sql](sql/20_core/team-b_event_artikel.sql) | `core.event`, View `core.event_sitzung`, `core.artikel`, `core.preishistorie` | JSON, Dubletten, Zeitstempel in UTC, Nachlieferungen |
| C | [sql/20_core/team-c_bestand.sql](sql/20_core/team-c_bestand.sql) | `core.bestand`, `core.bestand_tag`, `core.lager` | Tage ohne Daten |
| D | [sql/20_core/team-d_retoure.sql](sql/20_core/team-d_retoure.sql) | `core.retoure`, `core.retourengrund` | Retouren ohne Bestellung, Retouren nach dem Ladeschnitt |

**Fertig, wenn** die Typen explizit gesetzt sind, der Business Key eindeutig
und mit einer Abfrage belegt ist, Dubletten entfernt sind, die Zeitzone nach
der Vorgabe vereinheitlicht ist, die Abweichung zur Rohschicht beziffert ist
und die fünf Governance-Angaben stehen, `classification` vom Quellobjekt
geerbt.

## Tipps aus der Praxis

- Die Kernschicht der Batch-Quellen wird bei jedem Lauf neu aufgebaut
  (`CREATE OR REPLACE TABLE ... AS SELECT`). Das ist wiederholbar, löscht aber
  den Kommentar; deshalb steht `COMMENT ON TABLE` in derselben Datei.
- Team B baut `core.event` nicht neu auf, sondern ergänzt per `MERGE` nur, was
  der Stream seit dem letzten Lauf liefert. Nach jeder Nachlieferung die Datei
  erneut ausführen.
- JSON in einer `VARIANT`-Spalte: `satz:event_id::VARCHAR`. Feldnamen
  unterscheiden Gross- und Kleinschreibung; ein falsch geschriebenes Feld
  liefert `NULL` ohne Fehlermeldung.
- `QUALIFY ROW_NUMBER() OVER (PARTITION BY ... ORDER BY ...) = 1` behält je
  Schlüssel genau eine Zeile.
- `CONVERT_TIMEZONE('UTC', 'Europe/Zurich', zeitpunkt_utc)` rechnet einen
  UTC-Zeitstempel in Schweizer Zeit um.

---

## Aufgabe 3.1: Kernschicht aufbauen

**Situation.** Das Gerüst Ihres Teams enthält die Abfragen mit Lücken an den
Stellen, an denen Sie entscheiden müssen.

**Frage.** Füllen Sie die Lücken, führen Sie die Datei aus und beantworten Sie
die Fragen im Gerüst. Team B führt die Datei nach jeder Nachlieferung erneut
aus und notiert die Zahlen je Lieferstufe.

**Erwartet.** Eine lauffähige Datei; die Zusicherungen am Ende zeigen 0.

## Aufgabe 3.2: Bereinigen oder verwerfen

**Situation.** In den Quellen stecken Fälle, die nicht ins Schema passen.
Jeder Fall verlangt eine von drei Entscheidungen: korrigieren, kennzeichnen
und behalten oder verwerfen.

| Fall | Team | Anzahl |
|---|---|---|
| Einzelpreis mit Dezimalkomma (`12,50` statt `12.50`) | A | 12 Positionen |
| Position, deren Bestellung in keiner Tagesdatei steht | A | 141 Positionen |
| Bestellung ohne Status | A | 25 Bestellungen |
| Kundenzeile doppelt im selben Abzug, Name in Grossbuchstaben | A | 37, 38 und 39 je Abzug |
| Retoure, deren Bestellnummer es nicht gibt | D | 53 Retouren |

**Frage.** Wie entscheiden Sie je Fall, und was kostet die Entscheidung? Für
die Preise: Um wie viele Franken unterscheidet sich der gültige Umsatz, wenn
die zwölf Positionen verworfen statt korrigiert werden?

**Erwartet.** Je Fall eine Entscheidung mit einem Satz Begründung; für die
Preise eine Zahl in CHF, berechnet aus `core.bestellposition`.

## Aufgabe 3.3: Zwei Zahlen für Sitzungen

**Situation.** Nach der Erstlieferung zählt Team B die Sitzungen im
Geschäftsjahr auf zwei Arten. Die Quelle liefert eine `sitzung_id`; die
Kernschicht bildet zusätzlich Sitzungen nach der Regel aus Tag 7: Eine neue
Sitzung beginnt nach mehr als 30 Minuten ohne Ereignis.

| Zählweise | Sitzungen |
|---|---|
| `sitzung_id` der Quelle | 183'740 |
| 30-Minuten-Regel (`core.event_sitzung`) | 205'672 |

**Frage.** Welche Zahl ist richtig? Wie verändern sich die beiden Zahlen, wenn
eine Nachlieferung ein Ereignis nachträgt, das mitten in eine Pause von 50
Minuten fällt? Wo hält die Plattform fest, welche Zählweise gilt?

**Erwartet.** Eine Antwort von drei bis vier Sätzen.
