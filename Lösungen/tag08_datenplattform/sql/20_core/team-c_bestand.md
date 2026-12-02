# Team C: Tagesbestände typisieren, fehlende Tage kennzeichnen

Aufgabe: [tag08_datenplattform/sql/20_core/team-c_bestand.sql](../../../../tag08_datenplattform/sql/20_core/team-c_bestand.sql) (Aufgabe 3.1)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Ein Tag ohne Lieferung hat in `core.bestand` keine Zeile. Welche Tabelle
kennt alle 365 Tage, und welcher Join behält deren Zeilen auch ohne
Partner?

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

`COUNT(*)` zählt Zeilen, `COUNT(spalte)` nur Werte, die nicht `NULL` sind. Bei
einem `LEFT JOIN` ohne Partner stehen in allen Spalten der rechten Tabelle
`NULL`.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

| Lücke | Lösung | Begründung |
|---|---|---|
| 1 | `LEFT JOIN` | Der Kalender gibt die 365 Tage vor; Tage ohne Bestand behalten ihre Zeile. |
| 2 | `COUNT(b.datum) = 0` | `COUNT(*)` wäre an einem leeren Tag 1, weil der `LEFT JOIN` eine Zeile mit `NULL` erzeugt. |
| 3 | `core.bestand, mart.dim_datum` | Die Tabelle entsteht aus beiden; der Kalender bestimmt, welche Tage fehlen. |

Ergebnisse: 365 Kalendertage, davon 8 fehlend (3.2., 4.2., 17.3., 6.4.,
20.7., 9.9., 24.11., 8.12.). Assertions: 0 Dubletten, 0 negative Bestände.
Das Lager führt 4'993 Artikel, und an jedem der 357 Tage mit Daten stehen
genau 4'993 Zeilen. Fortschreiben ergäbe 365 x 4'993 = 1'822'445 Zeilen, davon
39'944 erfunden.

Die Kennzeichnung wirkt in Sprint 3: Der durchschnittliche Tagesbestand wird
über die 357 Tage mit Daten gerechnet, nicht über 365 (Aufgabe 5.3).

Lösungs-SQL: [team-c_bestand_loesung.sql](team-c_bestand_loesung.sql)

</details>
