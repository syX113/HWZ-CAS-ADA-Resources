# Team D: Retourenportal laden

Aufgaben 2.1 und 2.3, Gerüst `tag08_datenplattform/sql/10_raw/team-d_retoure.sql`.

<details>
<summary>Tipp 1</summary>

Zur Kodierung: Die Abbruchmeldung beschreibt einen Widerspruch zwischen den
Bytes der Datei und der Annahme des Dateiformats. Welche der beiden Seiten
lässt sich ändern, ohne die Daten zu verändern?

</details>

<details>
<summary>Tipp 2</summary>

- Die Plattform stellt `plattform.ff_csv` (UTF-8) und
  `plattform.ff_csv_latin1` (ISO 8859-1) bereit.
- Für die Bestellnummern ohne Bestellung: `NOT EXISTS (SELECT 1 FROM ... WHERE ...)`
  prüft je Retoure, ob es eine passende Bestellung gibt.

</details>

<details>
<summary>Lösung</summary>

| Lücke | Lösung | Begründung |
|---|---|---|
| 1 | `FORMAT_NAME = 'plattform.ff_csv_latin1'` | Die Codeliste ist Latin-1 kodiert. Mit diesem Format erscheint G1 korrekt, mit ö und Eszett (Aufgabe 2.3). |
| 2 | vertraulich | `kunde_id` macht aus jeder Retoure eine Angabe über eine Person. |
| 3 | `NOT EXISTS (SELECT 1 FROM raw_shop.bestellung b WHERE b.bestell_id = r.bestell_id)` | 53 Retouren, 5'836.40 CHF |

Ergebnisse: 8'581 Retouren in Quelle und Tabelle, 6 Gründe.

Die 53 Retouren sind ein Befund der Quelle. Sie bleiben in der Rohschicht und
erhalten in der Kernschicht ein Kennzeichen (`ist_ohne_bestellbezug`).

**Typischer Denkfehler:** `r.bestell_id NOT IN (SELECT bestell_id FROM
raw_shop.bestellung)`. Hier ergibt das ebenfalls 53, aber sobald die
Unterabfrage ein `NULL` enthält, liefert `NOT IN` keine einzige Zeile mehr
(Tag 7). `NOT EXISTS` hat diese Falle nicht.

Lösungs-SQL: [team-d_retoure_loesung.sql](team-d_retoure_loesung.sql)

</details>
