# Die drei stärksten Kategorien je Monat

Aufgabe: [tag07_sql/uebung-1_reihenfolge-der-auswertung.sql](../../tag07_sql/uebung-1_reihenfolge-der-auswertung.sql)

<details>
<summary><strong>Tipp 1</strong></summary>

Fragen Sie bei jedem Baustein: Was muss schon vorliegen, damit er arbeiten kann? Ein Filter auf einzelne Zeilen braucht nur Zeilen, eine Summe braucht Gruppen, ein Rang braucht die Summen aller Gruppen eines Monats.

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Die logische Reihenfolge in Snowflake: FROM mit JOIN, WHERE, GROUP BY, HAVING, Window Functions, QUALIFY, DISTINCT, ORDER BY, LIMIT. Ein Ausdruck lässt sich nur in einer Klausel verwenden, die nach seiner Berechnung ausgewertet wird.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-SQL: [uebung-1_reihenfolge-der-auswertung_loesung.sql](uebung-1_reihenfolge-der-auswertung_loesung.sql)

Die Datenbank wertet in der Reihenfolge D, F, C, G, B, E, A aus, und das Ergebnis hat 36 Zeilen, 12 Monate mal 3 Kategorien. Die Fassungen 2 und 3 laufen, 1 und 4 brechen ab.

### Bausteine (Schritt 1)

Zuerst entstehen die Zeilen aus dem Join (D). WHERE entfernt die stornierten Bestellungen (F), GROUP BY bildet die Summen je Monat und Kategorie (C). Auf diesen Summen rechnet RANK (G), QUALIFY behält die Ränge 1 bis 3 (B), die Spaltenliste geht in die Ausgabe (E), und ORDER BY sortiert (A).

Die Spaltenliste entsteht in Etappen: Monat, Kategorie und Summe stehen nach C fest, der Rang erst nach G. Wer E direkt nach C setzt, liegt deshalb auch richtig, solange F vor C, C vor G und G vor B steht.

Mehr als 36 Zeilen gäbe es nur bei gleichen Summen innerhalb eines Monats, weil RANK dann denselben Rang vergibt. ROW_NUMBER liesse in diesem Fall eine der Kategorien ohne Hinweis weg.

### Vier Versuche (Schritt 2)

| Fassung | Ergebnis | Grund |
|---:|---|---|
| 1 | Fehler | Der Rang entsteht erst nach GROUP BY und HAVING, in WHERE gibt es ihn noch nicht. |
| 2 | läuft | Snowflake löst den Alias `month_nr` in WHERE auf. Dezember: 599'351.83 CHF. |
| 3 | läuft | HAVING filtert nach der Gruppierung. Drei Kategorien liegen über 50'000 CHF. |
| 4 | Fehler | WHERE prüft einzelne Zeilen vor der Gruppierung, eine Summe gibt es dort noch nicht. |

Fassung 2 läuft, weil hinter dem Alias kein Aggregat steht. PostgreSQL und SQL Server lehnen sie trotzdem ab; wer portabel schreiben will, wiederholt den Ausdruck in WHERE. Fassung 3 liefert Outerwear & Coats mit 73'856.10 CHF, Jeans mit 69'319.95 CHF und Sweaters mit 50'991.66 CHF. Die Fassungen 1 und 4 sind in der Einteilung von Teil 2 Syntaxfehler, die Datenbank weist sie zurück.

### Die ganze Query (Schritt 3)

```sql
SELECT MONTH(b.bestelltag) AS month_nr,
       a.kategorie,
       SUM(p.umsatz)       AS revenue,
       RANK() OVER (PARTITION BY MONTH(b.bestelltag)
                    ORDER BY SUM(p.umsatz) DESC) AS revenue_rank
FROM   ARBEIT.CORE.BESTELLPOSITION p
JOIN   ARBEIT.CORE.BESTELLUNG b ON b.bestell_id = p.bestell_id
JOIN   ARBEIT.CORE.ARTIKEL a    ON a.artikel_id = p.artikel_id
WHERE  b.status IS DISTINCT FROM 'storniert'
GROUP  BY MONTH(b.bestelltag), a.kategorie
QUALIFY revenue_rank <= 3
ORDER  BY month_nr, revenue_rank;
```

Sie liefert 36 Zeilen, im Dezember dieselben drei Kategorien wie Fassung 3. Ohne QUALIFY geht es mit einer CTE, die den Rang berechnet, und einem WHERE in der äusseren Query. Das Lösungs-SQL zeigt auch diesen Weg.

</details>
