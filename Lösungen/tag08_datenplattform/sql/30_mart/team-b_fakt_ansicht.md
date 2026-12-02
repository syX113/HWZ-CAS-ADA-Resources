# Team B: fakt_ansicht aus dem Event Stream

Aufgabe: [tag08_datenplattform/sql/30_mart/team-b_fakt_ansicht.sql](../../../../tag08_datenplattform/sql/30_mart/team-b_fakt_ansicht.sql) (Aufgaben 5.1 und 5.2)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Drei Fragen bestimmen die Lücken: Was geschieht mit einem Artikel, den das
PIM noch nicht kennt? Welcher Platzhalter gilt für welchen Besuch? Woran
erkennt ein zweiter Lauf eine Zeile, die es schon gibt?

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

- Nach einem `LEFT JOIN` ohne Partner ist die Spalte der rechten Tabelle
  `NULL`: `WHERE d.artikel_id IS NULL`.
- `IFF(e.kunde_id IS NULL, -2, -1)` unterscheidet «nicht angemeldet» von
  «Kundennummer ohne Stammsatz».
- Der Key des `MERGE` ist der Grain aus dem Kopfkommentar.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

| Lücke | Lösung | Begründung |
|---|---|---|
| 1 | `d.artikel_id IS NULL` | Angelegt werden nur Artikel ohne Satz in `dim_artikel`. Ein zweiter Lauf findet die Inferred Members und legt nichts an. |
| 2 | `COALESCE(k.kunde_sid, IFF(e.kunde_id IS NULL, -2, -1))` | Nach Beschluss 1.4 erhält ein Besuch ohne `kunde_id` den Platzhalter `-2`, eine Kundennummer ohne Stammsatz `-1`. |
| 3 | `e.typ = 'ansicht' AND e.ist_vor_ladeschnitt` | Die Fact Table zählt Ansichten bis zum Ladeschnitt in Schweizer Zeit. |
| 4 | `f.datum_sid = q.datum_sid AND f.besucher_id = q.besucher_id AND f.artikel_sid = q.artikel_sid AND f.kanal_sid = q.kanal_sid` | Der Key ist der Grain. |
| 5 | vertraulich | `core.event` und `dim_kunde` sind vertraulich. |

`kunde_sid` gehört nicht zum Grain. Er hängt am Besucher: Im Datenbestand
trägt jeder Besucher immer dieselbe `kunde_id` oder nie eine. Ändert sich der
Wert, etwa weil eine Kundennummer später ihren Stammsatz erhält, führt `WHEN
MATCHED` ihn nach. Gehörte er zum `ON`, entstünde in diesem Fall eine zweite
Zeile für dieselbe Kombination.

Die neue Spalte `ist_inferred` ist ein Non-breaking Change (1.0 wird 1.1):
Jede bestehende Query läuft weiter und liefert für die bisherigen Sätze
dasselbe.

### Kontrollwerte

| Prüfung | vor 14.30 Uhr | nach 14.30 Uhr |
|---|---:|---:|
| Zeilen | 183'753 | 184'342 |
| Ansichten, gleich `core_views` | 258'302 | 259'269 |
| Grain | 0 | 0 |
| Inferred Members: Artikel, Zeilen, Ansichten | 2, 490, 493 | 2, 636, 640 |
| `kunde_sid = -2`, `kunde_sid = -1` | | 99'571, 2'152 |

Die Inferred Members sind A99001 und A99002. Ohne sie fielen 640 Ansichten
auf den Platzhalter `-1` und wären später nicht mehr dem richtigen Artikel
zuzuordnen.

Lauf A aus Aufgabe 5.2 fügt nur fehlende Tage an und übernimmt nach 14.30 Uhr
deshalb nichts.

### Typische Denkfehler

- Manche legen die Inferred Members erst nach dem `MERGE` an. Der erste Lauf
  schreibt dann die 640 Ansichten auf `artikel_sid = -1`. Der zweite Lauf
  findet die neuen Keys, erkennt die Zeilen mit `-1` nicht als dieselben
  Kombinationen und fügt die Ansichten ein zweites Mal ein; die alten Zeilen
  bleiben stehen. Die Reihenfolge in der Datei gehört deshalb zur Lösung.

Lösungs-SQL: [team-b_fakt_ansicht_loesung.sql](team-b_fakt_ansicht_loesung.sql)

</details>
