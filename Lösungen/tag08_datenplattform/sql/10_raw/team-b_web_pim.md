# Team B: PIM und Event Stream laden

Aufgabe: [tag08_datenplattform/sql/10_raw/team-b_web_pim.sql](../../../../tag08_datenplattform/sql/10_raw/team-b_web_pim.sql) (Aufgabe 2.1)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Ein Stream speichert keine Zeilen, sondern eine Position in der Tabelle. Er
kann nur auf eine Tabelle zeigen, die es schon gibt, und er sieht nur, was
nach seiner Entstehung hinzukommt.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

- `SCHEDULE = '5 MINUTES'` oder `SCHEDULE = '10 MINUTES'`: Rechnen Sie den
  ungünstigsten Fall. Eine Datei kommt eine Sekunde nach einem Lauf an. Wann
  ist sie spätestens geladen?
- Ein neuer Task ist angehalten: `ALTER TASK ... RESUME`.
- `SELECT satz FROM raw_web.event LIMIT 3;` zeigt die Felder eines
  Events.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

| Lücke | Lösung | Begründung |
|---|---|---|
| 1 | 2c, 2b, 2a: Tabelle, Stream, `COPY` | Der Stream braucht die Tabelle. Entsteht er vor dem ersten `COPY`, erscheint schon die Erstlieferung im Stream und damit später im Core Layer. Entsteht er danach, fehlen die 818'607 Zeilen der Erstlieferung in `core.event`. |
| 2 | `APPEND_ONLY = TRUE` | Der Raw Layer wächst nur; er wird nie geändert oder gelöscht. Ein Stream, der nur Einfügungen verfolgt, genügt und ist günstiger. |
| 3 | `SCHEDULE = '5 MINUTES'` und `ALTER TASK raw_web.t_laden RESUME;` | Im ungünstigsten Fall wartet eine Datei fünf Minuten auf den nächsten Lauf; mit dem Laden bleibt das unter der Zusage von 10 Minuten. Bei 10 Minuten Takt wäre die Zusage schon ohne Ladezeit aufgebraucht. Ohne `RESUME` läuft der Task nie. |
| 4 | vertraulich | Jedes Event trägt `besucher_id`, angemeldete Besuche zusätzlich `kunde_id`. Beides verweist auf eine Person. |

### Kontrollwerte

| Prüfung | Wert |
|---|---|
| `raw_pim.artikel`, `raw_pim.preishistorie` | 29'120, 49'429 |
| `raw_web.event` um 10.00 Uhr | 818'607 Zeilen aus 73 Dateien |
| nach Nachlieferung 1 (10.30), 2 (12.30), 3 (14.30) | 822'587, 826'457, 830'157 |
| Lieferungen | Erstlieferung 818'607 Zeilen aus 73 Dateien; Nachlieferungen 3'980, 3'870 und 3'700 Zeilen, je wenige Minuten nach der Ablage geladen |
| `typ_filled`, `typ_misspelled` | gleich `row_count`, 0 |

Die falsch geschriebene Spalte `satz:Typ` liefert `NULL` ohne
Fehlermeldung: Feldnamen in JSON unterscheiden Gross- und Kleinschreibung.
Nur der Füllgrad deckt den Tippfehler auf.

Jeder Lauf des Tasks startet das Warehouse und kostet mindestens 60 Sekunden.
Am Ende des Kurstags: `ALTER TASK raw_web.t_laden SUSPEND;`.

### Typische Denkfehler

- Manche führen die Datei ein zweites Mal mit `CREATE OR REPLACE TABLE
  raw_web.event` aus. Dabei gehen die Load-Metadaten und der Stream verloren
  (Aufgabe 2.2).
- Manche entfernen die Dubletten der Nachlieferungen schon in RAW. Der Raw
  Layer behält sie aber, erst der Core Layer entfernt sie über `event_id`.

Lösungs-SQL: [team-b_web_pim_loesung.sql](team-b_web_pim_loesung.sql)

</details>
