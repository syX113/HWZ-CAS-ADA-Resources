# Sprint 1: Rohschicht, Lösungen

## Aufgabe 2.1: Rohschicht laden

Die Lösungen zu den Lücken stehen je Team in einer eigenen Datei:

| Team | Tipps und Lösung | Lösungs-SQL |
|---|---|---|
| A | [sql/10_raw/team-a_shop_crm.md](sql/10_raw/team-a_shop_crm.md) | [team-a_shop_crm_loesung.sql](sql/10_raw/team-a_shop_crm_loesung.sql) |
| B | [sql/10_raw/team-b_web_pim.md](sql/10_raw/team-b_web_pim.md) | [team-b_web_pim_loesung.sql](sql/10_raw/team-b_web_pim_loesung.sql) |
| C | [sql/10_raw/team-c_lager.md](sql/10_raw/team-c_lager.md) | [team-c_lager_loesung.sql](sql/10_raw/team-c_lager_loesung.sql) |
| D | [sql/10_raw/team-d_retoure.md](sql/10_raw/team-d_retoure.md) | [team-d_retoure_loesung.sql](sql/10_raw/team-d_retoure_loesung.sql) |

## Aufgabe 2.2: Der zweite Lauf

<details>
<summary>Tipp 1</summary>

`COPY INTO` führt je Tabelle Buch darüber, welche Dateien es geladen hat. Was
geschieht mit diesem Buch, wenn die Tabelle ersetzt wird?

</details>

<details>
<summary>Lösung</summary>

| Schritt | Zeilen | Begründung |
|---|---:|---|
| 1, Datei noch einmal | 58'110 | Die Load-Metadaten der Tabelle kennen jede geladene Datei; `COPY` lädt keine ein zweites Mal. |
| 2, `CREATE OR REPLACE TABLE` | 58'110 | Die neue Tabelle hat keine Load-Metadaten und lädt alle Dateien neu. |
| 3, `FORCE = TRUE` | 116'220 | `FORCE` übergeht die Load-Metadaten; jede Bestellung steht zweimal da. |

Nach Schritt 2 stimmt die Zahl, aber der Beleg ist weg: `geladen_am` zeigt den
neuen Ladelauf statt des ursprünglichen, und die Ladehistorie gehört zu
einer Tabelle, die es nicht mehr gibt. Nach Schritt 3 meldet die Kernschicht die Verdopplung über die
Zusicherung «Business Key eindeutig».

Für Team B: Ein Stream gehört zu genau einer Tabelle. Ersetzt jemand
`raw_web.event` mit `CREATE OR REPLACE`, geht die Historie der Tabelle
verloren, und `raw_web.event_neu` wird laut Snowflake-Dokumentation ungültig
(stale): Der nächste `MERGE` der Kernschicht bricht ab, bis der Stream neu
angelegt ist. Ein neu angelegter Stream sieht nur, was nach seiner Entstehung
geladen wird.

**Typischer Denkfehler:** «Die Zeilenzahl stimmt, also ist alles in
Ordnung.» Die Rohschicht ist ein Beleg; ein Beleg mit falschem Ladezeitpunkt
belegt nichts.

</details>

## Aufgabe 2.3: Abbruch beim Laden der Codeliste

<details>
<summary>Tipp 1</summary>

Die Meldung sagt nicht, dass die Datei kaputt ist. Sie sagt, dass die Bytes
nicht zur angenommenen Kodierung passen.

</details>

<details>
<summary>Tipp 2</summary>

Die Codeliste kommt aus einem älteren System. Fragen Sie die Stage mit beiden
Dateiformaten ab und vergleichen Sie die Zeile G1:
`SELECT $1, $2 FROM @plattform.landezone/referenz/retourengrund.csv (FILE_FORMAT => 'plattform.ff_csv_latin1');`

</details>

<details>
<summary>Lösung</summary>

| Vorschlag | Zeilen | G1 | Bewertung |
|---|---:|---|---|
| 1, `ON_ERROR = CONTINUE` | 5 | fehlt | Die Zeile mit dem ungültigen Byte wird übersprungen. Jede Retoure mit G1 findet später keinen Grund. |
| 2, `REPLACE_INVALID_CHARACTERS = TRUE` | 6 | «Gr��e passt nicht» | Jedes Latin-1-Byte für ö und Eszett wird zum Ersatzzeichen U+FFFD. Der Fehler ist danach unsichtbar und nicht mehr umkehrbar. |
| 3, `plattform.ff_csv_latin1` | 6 | korrekt, mit ö und Eszett | richtig |

Vorschlag 3 ist richtig: Die Datei ist nicht fehlerhaft, sie ist anders
kodiert. Der Abbruch mit `ABORT_STATEMENT` war erwünscht; er hat verhindert,
dass falscher Text in die Rohschicht gelangt. Erkannt hätte man das Problem
vor dem Laden mit einer Abfrage auf die Stage (Tipp 2) oder aus der
Lieferabsprache, die die Kodierung nennt. Die Kodierung gehört deshalb in
`source_lineage` von `raw_retoure.retourengrund`.

</details>

## Aufgabe 2.4: Review 1, vollständig?

<details>
<summary>Tipp 1</summary>

Vergleichen Sie zwei Zahlen, die unabhängig voneinander entstehen: Dateien in
der Landezone und Dateien mit Zeilen in der Tabelle, Tage im Kalender und
Tage mit Daten, Retouren und Bestellungen.

</details>

<details>
<summary>Lösung</summary>

| Team | Zahl | Einordnung |
|---|---|---|
| A | 364 von 365 Tagesdateien | Fehler der Quelle. `bestellung_2025-02-12.csv` hat 0 Byte. Die Positionsdatei desselben Tages ist vorhanden; ihre 123 Positionen finden keine Bestellung. Mit 18 Positionen mit Bestellnummern B99... sind es 141 Positionen ohne gültige Bestellung. |
| B | 822'587 Zeilen nach der Nachlieferung von 10.30 Uhr, 818'607 um 10.00 Uhr | Kein Fehler, wenn der Task läuft. Steht die Tabelle um 11.00 Uhr noch bei 818'607, ist der Task angehalten: Fehler beim Laden. Die 3'980 neuen Zeilen enthalten Dubletten; die Rohschicht behält sie, die Kernschicht entfernt sie. |
| C | 357 Tage mit Daten, 8 Tage ohne (3.2., 4.2., 17.3., 6.4., 20.7., 9.9., 24.11., 8.12.) | Fehler der Quelle. Ein fehlender Tag ist kein Bestand null, sondern ein unbekannter Bestand; er wird gekennzeichnet, nicht aufgefüllt. Fortschreiben ergäbe 365 x 4'993 = 1'822'445 Zeilen, davon 39'944 erfunden. |
| D | 53 Retouren, 5'836.40 CHF | Fehler der Quelle. Die Retouren bleiben und erhalten in der Kernschicht ein Kennzeichen. |

**Typischer Denkfehler:** Die leere Datei bei Team A als Ladefehler melden
und mit `FORCE` erneut laden. Die Datei ist geladen; sie enthält nichts.

</details>
