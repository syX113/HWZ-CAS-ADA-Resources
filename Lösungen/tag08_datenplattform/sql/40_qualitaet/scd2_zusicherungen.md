# SCD2-Zusicherungen

Aufgabe 4.4, Gerüst `tag08_datenplattform/sql/40_qualitaet/scd2_zusicherungen.sql`.

<details>
<summary>Tipp 1</summary>

Zeichnen Sie zwei Zeiträume als Balken auf einen Zeitstrahl. In welchen Lagen
haben sie einen gemeinsamen Tag, in welchen nicht?

</details>

<details>
<summary>Tipp 2</summary>

Zwei halboffene Zeiträume überschneiden sich genau dann, wenn jeder beginnt,
bevor der andere endet. Gleichheit zählt nicht, weil das Ende nicht mehr zum
Zeitraum gehört.

</details>

<details>
<summary>Lösung</summary>

Lücke, in beiden CTEs: `a.gueltig_ab < b.gueltig_bis AND b.gueltig_ab < a.gueltig_bis`.

Endet Version a am 15.7. und beginnt Version b am 15.7., gilt `b.gueltig_ab <
a.gueltig_bis` nicht: Der 15.7. gehört nur zu b. Mit `<=` meldete die Prüfung
jede lückenlose Folge von Versionen als Überschneidung.

`a.kunde_sid < b.kunde_sid` sorgt dafür, dass jedes Paar nur einmal gezählt
wird und keine Version mit sich selbst verglichen wird.

Ergebnis: alle zehn Zeilen 0. Die Zusatzabfrage zeigt keinen fehlenden
Platzhalter und keinen Schlüssel ausserhalb des Formats; die Kommentare nennen
`dim_kunde` vertraulich und `dim_artikel` intern.

Die Folgen jeder Verletzung für eine Fact Table stehen in der Lösung zu
Aufgabe 4.4: [sprint-2b_dimensionen.md](../../sprint-2b_dimensionen.md).

Lösungs-SQL: [scd2_zusicherungen_loesung.sql](scd2_zusicherungen_loesung.sql)

</details>
