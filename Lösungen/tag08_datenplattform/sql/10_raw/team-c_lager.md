# Team C: Lagerverwaltung laden

Aufgabe: [tag08_datenplattform/sql/10_raw/team-c_lager.sql](../../../../tag08_datenplattform/sql/10_raw/team-c_lager.sql) (Aufgabe 2.1)

<details>
<summary><strong>Tipp 1</strong></summary>

Der Raw Layer kennt nur Text. Um den Kalender mit den gelieferten Tagen zu vergleichen, müssen beide Seiten dieselbe Form haben.

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

- `LIST @plattform.landezone/lager/;` zeigt Dateien wie `bestand_2025-01.csv.gz`.
- `TO_VARCHAR(d.datum, 'YYYY-MM-DD')` macht aus einem Datum Text im Format der Lieferung.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-SQL: [team-c_lager_loesung.sql](team-c_lager_loesung.sql)

| Lücke | Lösung | Begründung |
|---|---|---|
| 1 | `PATTERN = '.*bestand_2025-[0-9]{2}[.]csv[.]gz'` | trifft genau die zwölf Monatsdateien. Das File Format erkennt gzip selbst (`COMPRESSION = AUTO`). |
| 2 | `Tagesstand des Vortags, verfügbar ab 03.00` | In RAW steht die Zusage der Quelle, und mehr als die Quelle liefert, kann niemand zusagen. Der Core Layer rechnet die Ladezeit dazu (`core.bestand`: bis 04.00). Ein Eintrag wie «täglich» liesse sich nicht prüfen, erst die Uhrzeit macht die Zusage messbar. |
| 3 | `b.datum = TO_VARCHAR(d.datum, 'YYYY-MM-DD')` | `datum` ist in RAW Text, im Kalender ein Datum. |

### Fehlende Tage

An einem Tag ohne Zeilen ist der Bestand unbekannt. Er ist nicht null, denn die Ware lag im Lager und nur die Meldung fehlt. Auch der Stand des Vortags wäre eine Annahme: Fortschreiben ergäbe 365 x 4'993 = 1'822'445 Zeilen, davon 39'944 erfunden. Der Core Layer kennzeichnet die acht Tage (`core.bestand_tag`).

### Kontrollwerte

| Prüfung | Wert |
|---|---|
| Zeilen, Dateien | 1'782'501 aus 12 Dateien |
| Tage mit Daten, Artikel | 357, 4'993 |
| fehlende Tage | 3.2., 4.2., 17.3., 6.4., 20.7., 9.9., 24.11., 8.12. |
| Verteilzentren | 10 |

</details>
