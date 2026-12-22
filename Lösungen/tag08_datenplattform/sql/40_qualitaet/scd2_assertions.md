# SCD2-Assertions

Aufgabe: [tag08_datenplattform/sql/40_qualitaet/scd2_assertions.sql](../../../../tag08_datenplattform/sql/40_qualitaet/scd2_assertions.sql) (Aufgabe 4.4)

<details>
<summary><strong>Tipp 1</strong></summary>

Zeichnen Sie zwei Zeiträume als Balken auf einen Zeitstrahl. In welchen Lagen haben sie einen gemeinsamen Tag, in welchen nicht?

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Zwei halboffene Zeiträume überschneiden sich genau dann, wenn jeder beginnt, bevor der andere endet. Gleichheit zählt nicht, weil das Ende nicht mehr zum Zeitraum gehört.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-SQL: [scd2_assertions_loesung.sql](scd2_assertions_loesung.sql)

In beiden CTEs lautet die fehlende Bedingung `a.gueltig_ab < b.gueltig_bis AND b.gueltig_ab < a.gueltig_bis`.

Endet Version a am 15.7. und beginnt Version b am 15.7., gilt `b.gueltig_ab < a.gueltig_bis` nicht: Der 15.7. gehört nur zu b. Mit `<=` meldete die Prüfung jede lückenlose Folge von Versionen als Überschneidung.

`a.kunde_sid < b.kunde_sid` sorgt dafür, dass jedes Paar nur einmal gezählt und keine Version mit sich selbst verglichen wird.

### Kontrollwerte

Alle zehn Zeilen zeigen 0. Die Zusatz-Query zeigt keinen fehlenden Platzhalter und keinen Key ausserhalb des Formats; die Kommentare nennen `dim_kunde` vertraulich und `dim_artikel` intern.

Welche Folgen eine Verletzung in einer Fact Table hat, steht in der Lösung zu Aufgabe 4.4: [sprint-2b_dimensionen.md](../../sprint-2b_dimensionen.md).

</details>
