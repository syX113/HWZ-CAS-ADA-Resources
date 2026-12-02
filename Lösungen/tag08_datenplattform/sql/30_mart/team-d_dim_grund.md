# Team D: dim_grund, ohne Historisierung

Aufgabe: [tag08_datenplattform/sql/30_mart/team-d_dim_grund.sql](../../../../tag08_datenplattform/sql/30_mart/team-d_dim_grund.sql) (Aufgabe 4.1)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Vergleichen Sie die beiden `MERGE`-Anweisungen: Der Platzhalter gibt seinen
Key selbst an. Woher bekommt ein Grund seinen Key?

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

| Lücke | Lösung | Begründung |
|---|---|---|
| 1 | `t.grund_id = s.grund_id` | Der Business Key identifiziert den Grund; bei Type 1 gibt es je Grund einen Satz. |
| 2 | `grund_id, bezeichnung, obergruppe` | `grund_sid` fehlt mit Absicht: Ohne Angabe greift `DEFAULT mart.seq_grund.NEXTVAL`. Nur der Platzhalter erhält einen festen Wert. |

Die Dimension hat 7 Sätze, 6 Gründe und den Platzhalter. Jede `grund_id`
der Retouren findet ihren Satz; die Prüfung zeigt 0.

G1 hat nach dem zweiten Lauf denselben `grund_sid` wie nach dem ersten. Der
zweite `MERGE` findet G1 und führt den Satz nach; die Sequenz wird nur für
neue Sätze gefragt. Welche Zahl G1 erhält, hängt von der Reihenfolge des
ersten Einfügens ab und ist ohne Bedeutung.

### Typische Denkfehler

- Manche leiten `grund_sid` aus der Nummer im Code ab (G1 wird 1). Das hält
  nur, bis ein Code neu vergeben wird. Der Surrogate Key soll aber von der
  Quelle unabhängig sein.

Lösungs-SQL: [team-d_dim_grund_loesung.sql](team-d_dim_grund_loesung.sql)

</details>
