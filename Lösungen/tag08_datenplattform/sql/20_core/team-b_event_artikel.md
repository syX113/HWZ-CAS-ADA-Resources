# Team B: Events zerlegen und deduplizieren

Aufgabe: [tag08_datenplattform/sql/20_core/team-b_event_artikel.sql](../../../../tag08_datenplattform/sql/20_core/team-b_event_artikel.sql) (Aufgaben 3.1 und 3.3)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Eine Nachlieferung enthält Dubletten auf zwei Arten: Ein Event steht
zweimal in derselben Datei, oder es kam schon mit einer früheren Lieferung.
Jede Art braucht ihre eigene Massnahme.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

- `QUALIFY ROW_NUMBER() OVER (PARTITION BY <Key> ORDER BY ...) = 1`
  entfernt Dubletten innerhalb der neuen Zeilen.
- `MERGE ... ON t.<Key> = s.<Key> WHEN NOT MATCHED THEN INSERT`
  fügt nur ein, was die Zieltabelle noch nicht kennt.
- `CONVERT_TIMEZONE('UTC', 'Europe/Zurich', zeitpunkt_utc)` rechnet in
  Schweizer Zeit um; `TO_DATE` macht daraus den Tag.
- 30 Minuten sind 1'800 Sekunden.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

| Lücke | Lösung | Begründung |
|---|---|---|
| 1 | `NULLIF(satz:kunde_id::VARCHAR, '')` | Ein leerer Text ist keine Kundennummer. `NULL` heisst «nicht angemeldet» und führt in Sprint 3 zum Platzhalter `-2`. Mit `''` liefe die Ansicht in `-1` «unbekannt». |
| 2 | `TO_DATE(CONVERT_TIMEZONE('UTC', 'Europe/Zurich', n.zeitpunkt_utc))` | Vorgabe der Plattform: Timestamps in UTC, Tag in Europe/Zurich |
| 3 | `n.event_id` | `event_id` identifiziert ein Event; die Sortierung behält die zuerst geladene Zeile. |
| 4 | `t.event_id = s.event_id` | Ein Event, das `core.event` schon kennt, wird nicht noch einmal eingefügt. |
| 5 | `1800` | 30 Minuten in Sekunden. `<=` heisst: Eine Pause von genau 30 Minuten beginnt noch keine neue Session. |

### Kontrollwerte je Lieferstufe

| Stufe | `raw_rows` | `core_rows` | im Geschäftsjahr | Sessions 30 Minuten | Sessions laut Quelle |
|---|---:|---:|---:|---:|---:|
| Erstlieferung, 10.00 | 818'607 | 818'607 | 818'515 | 205'672 | 183'740 |
| Nachlieferung 1, 10.30 | 822'587 | 822'067 | 821'915 | 205'794 | 183'849 |
| Nachlieferung 2, 12.30 | 826'457 | 825'447 | 825'215 | 205'941 | 183'951 |
| Nachlieferung 3, 14.30 | 830'157 | 828'657 | 828'315 | 206'073 | 184'048 |

Nach Nachlieferung 1 wächst `core.event` um 3'460, nicht um 3'980, denn
520 Zeilen der Datei sind Dubletten. Über alle Lieferungen entfernt der Core
Layer 1'500 Dubletten. 342 Events liegen nach dem Ladeschnitt in Schweizer
Zeit, davon 92 aus der letzten Stunde des 31.12.2025 in UTC.

Die Assertion `event_id` eindeutig zeigt 0; nach dem `MERGE` meldet
`SYSTEM$STREAM_HAS_DATA` FALSE, bis der Task neue Dateien lädt.

### Typische Denkfehler

- Manche entfernen Dubletten nur mit `QUALIFY` und lassen die Bedingung im
  `MERGE` weg. Ein Event, das mit der Erstlieferung kam und in einer
  Nachlieferung erneut steht, landet dann zweimal in `core.event`.
- Manche setzen den Ladeschnitt schon in CORE als Filter. Der Core Layer
  behält aber alle Events und kennzeichnet sie, erst MART filtert.

Lösungs-SQL: [team-b_event_artikel_loesung.sql](team-b_event_artikel_loesung.sql)

</details>
