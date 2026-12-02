# Team B: dim_artikel, Type 2 auf dem Listenpreis

Aufgabe: [tag08_datenplattform/sql/30_mart/team-b_dim_artikel.sql](../../../../tag08_datenplattform/sql/30_mart/team-b_dim_artikel.sql) (Aufgaben 4.1 und 4.3)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Jede Zeile der Preishistorie ist eine Version. Wo endet sie? Dort, wo die
nächste Version desselben Artikels beginnt.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

`LEAD(gueltig_ab) OVER (PARTITION BY artikel_id ORDER BY gueltig_ab)` liefert
den Beginn der nächsten Version desselben Artikels, für die letzte `NULL`.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

| Lücke | Lösung | Begründung |
|---|---|---|
| 1 | `LEAD(gueltig_ab) OVER (PARTITION BY artikel_id ORDER BY gueltig_ab)` | Beginn der nächsten Version desselben Artikels |
| 2 | `COALESCE(p.next_start, '9999-12-31'::DATE)` | halboffen; die letzte Version bleibt offen |
| 3 | `p.next_start IS NULL` | Aktuell ist die Version ohne Nachfolger. |
| 4 | `t.artikel_id = s.artikel_id AND t.gueltig_ab = s.gueltig_ab` | Artikel und Beginn bezeichnen eine Version eindeutig |

Im Kopfkommentar steht Type 2 für `listenpreis` und Type 1 für
`bezeichnung`, `marke`, `kategorie` und `abteilung`.

Die Dimension hat 49'430 Sätze, davon 29'121 aktuell und 20'309
abgeschlossen. Das entspricht den 49'429 Preisständen und dem Platzhalter. Ein
zweiter Lauf ändert weder die Zahl noch den höchsten Key.

In Sprint 3 kommen zwei Inferred Members hinzu (Data Contract 1.1, Spalte
`ist_inferred`): 49'432 Sätze, 29'123 aktuell. Die Lösungsdatei zeigt den Stand
am Ende des Tages. Liefert das PIM einen solchen Artikel nach, findet der
`MERGE` den Satz über `artikel_id` und `gueltig_ab` und überschreibt die
vorläufigen Angaben; der Surrogate Key und damit die Facts bleiben.

### Typische Denkfehler

- Manche vergessen `PARTITION BY`. `LEAD` liefert dann den Beginn der
  nächsten Zeile irgendeines Artikels. Die Zeiträume überschneiden sich oder
  werden leer, und die Assertions in Review 2 schlagen an.

Lösungs-SQL: [team-b_dim_artikel_loesung.sql](team-b_dim_artikel_loesung.sql)

</details>
