# Team D: Retouren typisieren, Bestellbezug und Ladeschnitt kennzeichnen

Aufgaben 3.1 und 3.2, Gerüst `tag08_datenplattform/sql/20_core/team-d_retoure.sql`.

<details>
<summary>Tipp 1</summary>

Ein Kennzeichen ist eine Spalte mit wahr oder falsch. Es entfernt nichts,
macht aber jede Auswertung möglich: mit, ohne oder getrennt.

</details>

<details>
<summary>Tipp 2</summary>

Die Bestellungen liegen seit Sprint 1 in `raw_shop.bestellung`. Die Abfrage
aus Review 1 lässt sich als Ausdruck in die Spaltenliste übernehmen.

</details>

<details>
<summary>Lösung</summary>

| Lücke | Lösung | Begründung |
|---|---|---|
| 1 | `NOT EXISTS (SELECT 1 FROM raw_shop.bestellung b WHERE b.bestell_id = r.bestell_id)` | Die Rohschicht von Team A enthält alle gelieferten Bestellungen und steht seit Sprint 1 bereit. Gegen `core.bestellung` ergäbe sich dieselbe Zahl, aber Team D müsste warten. |
| 2 | `TO_DATE(r.retourdatum) >= '2026-01-01'::DATE` | `retourdatum` ist ein Tag in Lokalzeit; ab dem 1.1.2026 liegt eine Retoure nach dem Ladeschnitt. |
| 3 | vertraulich | `raw_retoure.retoure` ist vertraulich (`kunde_id`); die abgeleitete Tabelle erbt die Stufe. |

Ergebnisse: 8'581 Retouren mit zusammen 523'656.97 CHF, davon 53 ohne
Bestellbezug und 224 nach dem Ladeschnitt. Jede `grund_id` findet ihren Grund
in der Codeliste (G1 bis G6). `retoure_id` ist eindeutig.

Die 224 Retouren nach dem Ladeschnitt bleiben in CORE. Sie gehören zum
nächsten Geschäftsjahr; die Fact Table filtert sie in Sprint 3.

Lösungs-SQL: [team-d_retoure_loesung.sql](team-d_retoure_loesung.sql)

</details>
