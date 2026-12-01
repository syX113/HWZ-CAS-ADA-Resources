# Team C: Lagerverwaltung laden

Aufgabe 2.1, Gerüst `tag08_datenplattform/sql/10_raw/team-c_lager.sql`.

<details>
<summary>Tipp 1</summary>

Die Rohschicht kennt nur Text. Um den Kalender mit den gelieferten Tagen zu
vergleichen, müssen beide Seiten dieselbe Form haben.

</details>

<details>
<summary>Tipp 2</summary>

- `LIST @plattform.landezone/lager/;` zeigt Dateien wie
  `bestand_2025-01.csv.gz`.
- `TO_VARCHAR(d.datum, 'YYYY-MM-DD')` macht aus einem Datum Text im Format der
  Lieferung.

</details>

<details>
<summary>Lösung</summary>

| Lücke | Lösung | Begründung |
|---|---|---|
| 1 | `PATTERN = '.*bestand_2025-[0-9]{2}[.]csv[.]gz'` | trifft genau die zwölf Monatsdateien. Das Dateiformat erkennt gzip selbst (`COMPRESSION = AUTO`). |
| 2 | `Tagesstand des Vortags, verfügbar ab 03.00` | In RAW steht die Zusage der Quelle, und mehr als die Quelle liefert, kann niemand zusagen. Die Kernschicht rechnet die Ladezeit dazu (`core.bestand`: bis 04.00). |
| 3 | `b.datum = TO_VARCHAR(d.datum, 'YYYY-MM-DD')` | `datum` ist in RAW Text, im Kalender ein Datum. |

Ergebnisse:

| Prüfung | Wert |
|---|---|
| Zeilen, Dateien | 1'782'501 aus 12 Dateien |
| Tage mit Daten, Artikel | 357, 4'993 |
| fehlende Tage | 3.2., 4.2., 17.3., 6.4., 20.7., 9.9., 24.11., 8.12. |
| Verteilzentren | 10 |

Ein fehlender Tag ist kein Bestand null: Die Ware lag im Lager, nur die
Meldung fehlt. Ebenso wenig ist er der Stand des Vortags; das wäre eine
Annahme. Fortschreiben ergäbe 365 x 4'993 = 1'822'445 Zeilen, davon 39'944
erfunden. Die Plattform kennzeichnet die Tage in der Kernschicht
(`core.bestand_tag`).

**Typischer Denkfehler:** «täglich» als `freshness_slo`. Das lässt sich
nicht prüfen; eine Zusage nennt eine Uhrzeit.

Lösungs-SQL: [team-c_lager_loesung.sql](team-c_lager_loesung.sql)

</details>
