# Team C: Tagesbestände typisieren, fehlende Tage kennzeichnen

Aufgabe: [tag08_datenplattform/sql/20_core/team-c_bestand.sql](../../../../tag08_datenplattform/sql/20_core/team-c_bestand.sql) (Aufgabe 3.1)

<details>
<summary><strong>Tipp 1</strong></summary>

Ein Tag ohne Lieferung hat in `core.bestand` keine Zeile. Welche Tabelle kennt alle 365 Tage, und welcher Join behält deren Zeilen auch ohne Partner?

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

`COUNT(*)` zählt Zeilen, `COUNT(spalte)` nur Werte, die nicht `NULL` sind. Bei einem `LEFT JOIN` ohne Partner stehen in allen Spalten der rechten Tabelle `NULL`.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-SQL: [team-c_bestand_loesung.sql](team-c_bestand_loesung.sql)

| Lücke | Lösung | Begründung |
|---|---|---|
| 1 | `LEFT JOIN` | Der Kalender gibt die 365 Tage vor; Tage ohne Bestand behalten ihre Zeile. |
| 2 | `COUNT(b.datum) = 0` | `COUNT(*)` wäre an einem leeren Tag 1, weil der `LEFT JOIN` eine Zeile mit `NULL` erzeugt. |
| 3 | `core.bestand, mart.dim_datum` | Die Tabelle entsteht aus beiden; der Kalender bestimmt, welche Tage fehlen. |

Ein Tag ohne Lieferung gilt als unbekannt und erhält nur das Kennzeichen, keinen Bestand. Es sind acht der 365 Kalendertage: 3.2., 4.2., 17.3., 6.4., 20.7., 9.9., 24.11. und 8.12. Mit dem fortgeschriebenen Vortag wären es 365 x 4'993 = 1'822'445 Zeilen, davon 39'944 erfunden.

Das Kennzeichen wird in Sprint 3 gebraucht, wo der durchschnittliche Tagesbestand über die 357 Tage mit Daten gerechnet wird (Aufgabe 5.3).

### Kontrollwerte

Die Assertions zeigen 0 Dubletten und 0 negative Bestände. Das Lager führt 4'993 Artikel, und an jedem der 357 Tage mit Daten stehen genau 4'993 Zeilen.

</details>
