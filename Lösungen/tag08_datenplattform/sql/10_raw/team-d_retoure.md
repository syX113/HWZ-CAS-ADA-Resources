# Team D: Retourenportal laden

Aufgabe: [tag08_datenplattform/sql/10_raw/team-d_retoure.sql](../../../../tag08_datenplattform/sql/10_raw/team-d_retoure.sql) (Aufgaben 2.1 und 2.3)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Zum Encoding: Die Abbruchmeldung beschreibt einen Widerspruch zwischen den
Bytes der Datei und der Annahme des File Formats. Welche der beiden Seiten
lässt sich ändern, ohne die Daten zu verändern?

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

- Die Plattform stellt `plattform.ff_csv` (UTF-8) und
  `plattform.ff_csv_latin1` (ISO 8859-1) bereit.
- Für die Bestellnummern ohne Bestellung: `NOT EXISTS (SELECT 1 FROM ... WHERE ...)`
  prüft je Retoure, ob es eine passende Bestellung gibt.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

| Lücke | Lösung | Begründung |
|---|---|---|
| 1 | `FORMAT_NAME = 'plattform.ff_csv_latin1'` | Die Codeliste ist Latin-1 kodiert. Mit diesem Format erscheint G1 korrekt, mit ö und Eszett (Aufgabe 2.3). |
| 2 | vertraulich | `kunde_id` macht aus jeder Retoure eine Angabe über eine Person. |
| 3 | `NOT EXISTS (SELECT 1 FROM raw_shop.bestellung b WHERE b.bestell_id = r.bestell_id)` | 53 Retouren, 5'836.40 CHF |

Quelle und Tabelle enthalten je 8'581 Retouren und 6 Gründe.

Die 53 Retouren sind ein Befund der Quelle. Sie bleiben im Raw Layer und
erhalten im Core Layer ein Kennzeichen (`ist_ohne_bestellbezug`).

### Typische Denkfehler

- Manche schreiben `r.bestell_id NOT IN (SELECT bestell_id FROM
  raw_shop.bestellung)`. Hier ergibt das ebenfalls 53. Sobald die Subquery
  aber ein `NULL` enthält, liefert `NOT IN` keine einzige Zeile mehr (Tag 7).
  `NOT EXISTS` hat diese Falle nicht.

Lösungs-SQL: [team-d_retoure_loesung.sql](team-d_retoure_loesung.sql)

</details>
