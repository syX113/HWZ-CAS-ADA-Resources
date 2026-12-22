# Team D: dim_grund, ohne Historisierung

Aufgabe: [tag08_datenplattform/sql/30_mart/team-d_dim_grund.sql](../../../../tag08_datenplattform/sql/30_mart/team-d_dim_grund.sql) (Aufgabe 4.1)

<details>
<summary><strong>Tipp 1</strong></summary>

Vergleichen Sie die beiden `MERGE`-Anweisungen: Der Platzhalter gibt seinen Key selbst an. Woher bekommt ein Grund seinen Key?

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

`DEFAULT mart.seq_grund.NEXTVAL` greift nur, wenn das `INSERT` die Spalte `grund_sid` nicht nennt.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-SQL: [team-d_dim_grund_loesung.sql](team-d_dim_grund_loesung.sql)

| Lücke | Lösung | Begründung |
|---|---|---|
| 1 | `t.grund_id = s.grund_id` | Der Business Key identifiziert den Grund; bei Type 1 gibt es je Grund einen Satz. |
| 2 | `grund_id, bezeichnung, obergruppe` | `grund_sid` fehlt mit Absicht: Ohne Angabe greift `DEFAULT mart.seq_grund.NEXTVAL`. Nur der Platzhalter erhält einen festen Wert. |

### Der Key von G1 nach zwei Läufen

G1 hat nach dem zweiten Lauf denselben `grund_sid` wie nach dem ersten. Der zweite `MERGE` findet G1 und führt den Satz nach; einen Wert der Sequenz erhält nur ein neuer Satz. Welche Zahl G1 trägt, hängt von der Reihenfolge des ersten Einfügens ab und ist ohne Bedeutung. Aus dem Code ableiten (G1 wird 1) lässt sich der Key nicht, sonst wäre er falsch, sobald die Quelle einen Code neu vergibt.

### Kontrollwerte

Die Dimension hat 7 Sätze, 6 Gründe und den Platzhalter. Jede `grund_id` der Retouren findet ihren Satz; die Prüfung zeigt 0.

</details>
