# Team D: fakt_retoure

Aufgabe: [tag08_datenplattform/sql/30_mart/team-d_fakt_retoure.sql](../../../../tag08_datenplattform/sql/30_mart/team-d_fakt_retoure.sql) (Aufgabe 5.1)

<details>
<summary><strong>Tipp 1</strong></summary>

Eine Retoure verbindet zwei historisierte Dimensionen. Für beide zählt der Tag der Retoure, nicht der Tag der Bestellung.

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Stellen Sie sich das nächste Geschäftsjahr vor: Das Plattform-Team ergänzt `dim_datum` um 2026. Was geschieht dann mit einer Lade-Query, die sich für den Ladeschnitt auf den Kalender verlässt?

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-SQL: [team-d_fakt_retoure_loesung.sql](team-d_fakt_retoure_loesung.sql)

| Lücke | Lösung | Begründung |
|---|---|---|
| 1 | `r.retourdatum >= k.gueltig_ab AND r.retourdatum < k.gueltig_bis` | Kundenversion am Retourentag |
| 2 | `r.retourdatum >= a.gueltig_ab AND r.retourdatum < a.gueltig_bis` | Preisstand am Retourentag |
| 3 | `r.retourdatum < '2026-01-01'::DATE` | Der Ladeschnitt ist eine Regel und soll nicht von der Ausdehnung des Kalenders abhängen. Wird `dim_datum` um 2026 ergänzt, kämen die 224 Retouren sonst still in die Zahlen von 2025. |
| 4 | vertraulich | `core.retoure` und `dim_kunde` sind vertraulich. |

### Kontrollwerte

| Prüfung | Wert |
|---|---|
| Grain | 0 |
| Retouren in CORE, nach dem Ladeschnitt | 8'581, 224 |
| Fact Table | 8'357 Zeilen, 509'254.25 CHF; 8'357 und 224 ergeben zusammen die 8'581 Retouren in CORE |
| `kunde_sid = -1` | 158 Zeilen: 156 Kundennummern ohne Stammsatz, 2 leere |
| `artikel_sid`, `grund_sid`, `lager_sid` mit `-1` | je 0 |
| Fan-out über `dim_artikel` ohne Zeitraumbedingung | 871'075.48 CHF, also 361'821.23 CHF zu viel |

Von den 53 Retouren ohne Bestellbezug liegen 51 vor dem Ladeschnitt. Sie bleiben in der Fact Table; `bestell_id` steht als Spalte da, findet aber keine Bestellung. Ihr Kennzeichen liegt in `core.retoure`.

</details>
