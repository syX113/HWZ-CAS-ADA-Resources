# Team A: dim_kunde, Type 2 auf dem Segment

Aufgabe: [tag08_datenplattform/sql/30_mart/team-a_dim_kunde.sql](../../../../tag08_datenplattform/sql/30_mart/team-a_dim_kunde.sql) (Aufgaben 4.1 und 4.2)

<details>
<summary><strong>Tipp 1</strong></summary>

Ein zweiter Lauf muss jede Version wiedererkennen, die es schon gibt. Woran erkennen Sie eine Version, ohne ihren Surrogate Key zu kennen? Der Kunde allein genügt nicht, denn er hat mehrere Versionen.

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

- `DEFAULT mart.seq_kunde.NEXTVAL` vergibt den nächsten Wert, wenn ein `INSERT` die Spalte auslässt.
- `LAG(segment)` liefert das Segment des vorherigen Abzugs; eine neue Version beginnt, wenn es sich unterscheidet.
- `COALESCE(LEAD(gueltig_ab) OVER (...), '9999-12-31'::DATE)` schliesst eine Version mit dem Beginn der nächsten und lässt die letzte offen.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-SQL: [team-a_dim_kunde_loesung.sql](team-a_dim_kunde_loesung.sql)

| Lücke | Lösung | Begründung |
|---|---|---|
| 1 | `mart.seq_kunde.NEXTVAL` | Die Sequenz vergibt eindeutige Werte über alle Läufe. |
| 2 | `SELECT -2, 'NICHT_ANGEMELDET', 'NICHT_ANGEMELDET'` | Beschluss aus Aufgabe 1.4: Ansichten ohne `kunde_id` erhalten `-2`, Kundennummern ohne Stammsatz `-1`. Business Key und Text folgen dem Muster von `-1`. |
| 3 | `snapshot_no = 1 OR segment <> previous_segment` | Der erste Abzug eines Kunden ergibt die erste Version, gültig ab `erfasst_am`; jeder weitere Abzug nur bei geändertem Segment. |
| 4 | `COALESCE(LEAD(v.gueltig_ab) OVER (PARTITION BY v.kunde_id ORDER BY v.gueltig_ab), '9999-12-31'::DATE)` | halboffen: Die Version gilt bis zum Tag vor dem Beginn der nächsten. |
| 5 | `t.kunde_id = s.kunde_id AND t.gueltig_ab = s.gueltig_ab` | Kunde und Beginn bezeichnen eine Version eindeutig. Eine bekannte Version wird nachgeführt, eine neue eingefügt. |

### Beginn der ersten Version (Lücke 3)

Die erste Version beginnt bei `erfasst_am`, obwohl der erste Abzug vom 15.3.2025 stammt. Würde sie erst am Abzugstag beginnen, hätten alle Bestellungen davor keine Version und kämen zu `-1`.

### Beide Spalten im MERGE (Lücke 5)

Mit `ON t.kunde_id = s.kunde_id` allein fügt der erste Lauf noch alle Versionen ein. Beim zweiten Lauf treffen aber mehrere Versionen der Quelle denselben Satz des Ziels, und der `MERGE` bricht ab.

### Kontrollwerte nach dem ersten und dem zweiten Lauf

| Spalte | Wert |
|---|---|
| `row_count` | 116'684 |
| `current_rows` | 94'045 |
| `placeholders` | 2 |
| `highest_key` | unverändert |
| aktuelle Sätze ohne bekannten Ort | 902 |

Zwischen zwei Läufen ohne neue Daten ändert sich nichts. Mit einem neuen Abzug dürfen neue Versionen mit neuen Keys hinzukommen, und die bisher aktuelle Version eines Kunden mit neuem Segment wird abgeschlossen (`gueltig_bis`, `ist_aktuell`). Ein bestehender Key ändert sich nie.

Die 902 Kunden hatten in keinem Abzug einen Ort. Type 1 mit dem letzten bekannten Wert füllt nur, was je geliefert wurde.

</details>
