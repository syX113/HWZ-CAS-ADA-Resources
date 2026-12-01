# Team D: dim_grund, ohne Historisierung

Aufgabe 4.1, Gerüst `tag08_datenplattform/sql/30_mart/team-d_dim_grund.sql`.

<details>
<summary>Tipp 1</summary>

Vergleichen Sie die beiden `MERGE`-Anweisungen: Der Platzhalter gibt seinen
Schlüssel selbst an. Woher bekommt ein Grund seinen Schlüssel?

</details>

<details>
<summary>Lösung</summary>

| Lücke | Lösung | Begründung |
|---|---|---|
| 1 | `t.grund_id = s.grund_id` | Der Business Key identifiziert den Grund; bei Type 1 gibt es je Grund einen Satz. |
| 2 | `grund_id, bezeichnung, obergruppe` | `grund_sid` fehlt mit Absicht: Ohne Angabe greift `DEFAULT mart.seq_grund.NEXTVAL`. Nur der Platzhalter erhält einen festen Wert. |

Ergebnisse: 7 Sätze (6 Gründe und der Platzhalter); jede `grund_id` der
Retouren findet ihren Satz (0).

G1 hat nach dem zweiten Lauf denselben `grund_sid` wie nach dem ersten. Der
zweite `MERGE` findet G1 und führt den Satz nach; die Sequenz wird nur für
neue Sätze gefragt. Welche Zahl G1 erhält, hängt von der Reihenfolge des
ersten Einfügens ab und ist ohne Bedeutung.

**Typischer Denkfehler:** `grund_sid` aus der Nummer im Code ableiten (G1
wird 1). Das hält nur, bis ein Code neu vergeben wird; der Surrogate Key soll
von der Quelle unabhängig sein.

Lösungs-SQL: [team-d_dim_grund_loesung.sql](team-d_dim_grund_loesung.sql)

</details>
