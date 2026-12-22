# Team D: Retouren typisieren, Bestellbezug und Ladeschnitt kennzeichnen

Aufgabe: [tag08_datenplattform/sql/20_core/team-d_retoure.sql](../../../../tag08_datenplattform/sql/20_core/team-d_retoure.sql) (Aufgaben 3.1 und 3.2)

<details>
<summary><strong>Tipp 1</strong></summary>

Ein Kennzeichen ist eine Spalte mit wahr oder falsch. Es entfernt nichts, macht aber jede Auswertung möglich: mit, ohne oder getrennt.

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Die Bestellungen liegen seit Sprint 1 in `raw_shop.bestellung`. Ein `LEFT JOIN` behält jede Retoure; findet er keine Bestellung, ist `b.bestell_id` `NULL`. Das `NOT EXISTS` aus Review 1 lässt sich hier nicht verwenden: Snowflake erlaubt ein korreliertes `EXISTS` nur in `WHERE`.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-SQL: [team-d_retoure_loesung.sql](team-d_retoure_loesung.sql)

| Lücke | Lösung | Begründung |
|---|---|---|
| 1 | `raw_shop.bestellung` im `LEFT JOIN`, Kennzeichen `b.bestell_id IS NULL` | Der Raw Layer von Team A enthält alle gelieferten Bestellungen und steht seit Sprint 1 bereit. Gegen `core.bestellung` ergäbe sich dieselbe Zahl, aber Team D müsste warten. |
| 2 | `TO_DATE(r.retourdatum) >= '2026-01-01'::DATE` | `retourdatum` ist ein Tag in Lokalzeit; ab dem 1.1.2026 liegt eine Retoure nach dem Ladeschnitt. |
| 3 | vertraulich | `raw_retoure.retoure` ist vertraulich (`kunde_id`); die abgeleitete Tabelle erbt die Stufe. |

`core.retoure` enthält 8'581 Retouren mit zusammen 523'656.97 CHF, davon 53 ohne Bestellbezug und 224 nach dem Ladeschnitt. `retoure_id` ist eindeutig, und jede `grund_id` findet ihren Grund in der Codeliste (G1 bis G6).

Die 224 Retouren nach dem Ladeschnitt bleiben in CORE. Sie gehören zum nächsten Geschäftsjahr; die Fact Table filtert sie in Sprint 3.

</details>
