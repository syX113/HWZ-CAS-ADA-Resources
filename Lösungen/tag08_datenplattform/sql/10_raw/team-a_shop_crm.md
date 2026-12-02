# Team A: Shop-Backend und CRM laden

Aufgabe: [tag08_datenplattform/sql/10_raw/team-a_shop_crm.sql](../../../../tag08_datenplattform/sql/10_raw/team-a_shop_crm.sql) (Aufgabe 2.1)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Lesen Sie jede Lücke als Frage an den zweiten Lauf: Was soll passieren, wenn
jemand die Datei morgen noch einmal ausführt? Und was soll passieren, wenn
eine Zeile nicht ins Schema passt?

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

- `LIST @plattform.landezone/crm/;` zeigt die Dateinamen. Ein Muster ist eine
  Regular Expression über den ganzen Pfad, etwa `'.*bestellung_2025-.*[.]csv'`.
- Das File Format erkennt gzip selbst (`COMPRESSION = AUTO` ist Standard).
- Für `classification` gilt die Regel der Plattform: eine Spalte, die auf eine
  Person verweist, macht die Tabelle mindestens vertraulich.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

| Lücke | Lösung | Begründung |
|---|---|---|
| 1 | `CREATE TABLE IF NOT EXISTS` | Die Load-Metadaten gehören zur Tabelle. Bleibt sie bestehen, lädt ein zweiter Lauf keine Datei doppelt, und `geladen_am` behält den ursprünglichen Ladezeitpunkt. `OR REPLACE` lädt alles neu (Aufgabe 2.2). |
| 2 | `ON_ERROR = ABORT_STATEMENT` | Der Raw Layer ist der Beleg der Lieferung. Mit `CONTINUE` fehlt eine unpassende Zeile, und nur das Ergebnis des `COPY` verrät es. Ein Abbruch zwingt zur Entscheidung, bevor etwas verloren geht. |
| 3 | `PATTERN = '.*kunde_2025-.*[.]csv[.]gz'` | trifft die drei Vollabzüge; der Punkt steht in eckigen Klammern, weil er sonst für ein beliebiges Zeichen steht |
| 4 | `raw_shop.bestellung` vertraulich, `raw_shop.bestellposition` intern, `raw_crm.kunde` vertraulich | Bestellung und Kunde führen `kunde_id`, der Kunde dazu Name, E-Mail, Alter und Ort. Die Position verweist auf keine Person. |

### Kontrollwerte

| Prüfung | Wert |
|---|---|
| `raw_shop.bestellung`, Quelle und Tabelle | 58'110 / 58'110 |
| `raw_shop.bestellposition` | 84'310 / 84'310 |
| `raw_crm.kunde` | 262'878 / 262'878 (81'232 + 87'564 + 94'082) |
| Tagesdateien in der Landing Zone, mit Zeilen | 365, 364 |
| fehlende Datei | `shop/bestellung/bestellung_2025-02-12.csv`, 0 Byte: kein Ladefehler, die Datei ist leer |
| Preise mit Komma, Mengen 0 | 12, 6 |
| Dubletten je CRM-Abzug | 37, 38, 39 |

### Typische Denkfehler

- Manche bereinigen die Dubletten oder die Komma-Preise schon in RAW. Dann
  zeigt der Raw Layer nicht mehr, was geliefert wurde. Bereinigt wird erst in
  CORE.
- Viele stufen `raw_shop.bestellposition` als vertraulich ein, weil sie zur
  Bestellung gehört. Die Tabelle selbst enthält aber keinen Personenbezug.
  Erst der Core Layer verbindet sie mit der Bestellung und erbt dann deren
  Stufe.

Lösungs-SQL: [team-a_shop_crm_loesung.sql](team-a_shop_crm_loesung.sql)

</details>
