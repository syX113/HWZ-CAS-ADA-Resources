# Die drei stärksten Kategorien je Monat

Aufgabe: [tag07_sql/uebung-1_reihenfolge-der-auswertung.sql](../../tag07_sql/uebung-1_reihenfolge-der-auswertung.sql)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Fragen Sie bei jedem Baustein: Was muss schon vorliegen, damit er arbeiten kann? Ein Filter auf einzelne Zeilen braucht nur Zeilen, eine Summe braucht Gruppen, ein Rang braucht die Summen aller Gruppen eines Monats.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Die logische Reihenfolge in Snowflake: FROM mit JOIN, WHERE, GROUP BY, HAVING, Window Functions, QUALIFY, DISTINCT, ORDER BY, LIMIT. Eine Expression lässt sich nur in einer Klausel verwenden, die nach seiner Berechnung ausgewertet wird.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-SQL: [uebung-1_reihenfolge-der-auswertung_loesung.sql](uebung-1_reihenfolge-der-auswertung_loesung.sql)

### Schritt 1: Reihenfolge

D, F, C, G, B, E, A: Zuerst entstehen die Zeilen aus dem Join (D), WHERE entfernt die stornierten Bestellungen (F), GROUP BY bildet Monat und Kategorie (C) mit ihren Summen. Danach rechnet RANK über diese Summen (G), QUALIFY behält die Ränge 1 bis 3 (B), die Spaltenliste geht in die Ausgabe (E), ORDER BY sortiert (A).

Die Spaltenliste E entsteht in Etappen: Monat, Kategorie und Summe stehen nach C fest, der Rang erst mit G. Wer E direkt nach C setzt, liegt ebenfalls richtig, solange F vor C, C vor G und G vor B stehen. Erwartet sind 36 Zeilen, 12 Monate mal 3 Kategorien. Mehr wären es nur bei gleichen Summen innerhalb eines Monats, weil RANK dann denselben Rang vergibt.

### Schritt 2: Vier Fassungen

| Fassung | Ergebnis | Begründung |
|---:|---|---|
| 1 | läuft | Snowflake löst den Alias `month_nr` in WHERE auf, weil er für eine Expression ohne Aggregat steht. Ergebnis: Dezember, 599'351.83 CHF. PostgreSQL und SQL Server lehnen dieselbe Query ab. |
| 2 | Fehler | WHERE prüft einzelne Zeilen vor der Gruppierung; eine Summe gibt es dort noch nicht. |
| 3 | läuft | HAVING filtert nach der Gruppierung. Ergebnis: Outerwear & Coats 73'856.10, Jeans 69'319.95, Sweaters 50'991.66. |
| 4 | Fehler | Der Rang entsteht erst nach GROUP BY und HAVING; in WHERE gibt es ihn noch nicht. Den Filter übernimmt QUALIFY. |

### Schritt 3: Query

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

Ergebnis: 36 Zeilen, im Dezember dieselben drei Kategorien wie in Fassung 3. Ohne QUALIFY geht es mit einer CTE, die den Rang berechnet, und einem WHERE in der äusseren Query; die Lösungsdatei zeigt diese Gegenprobe.

### Typische Denkfehler

- Die Reihenfolge der Schreibweise (SELECT zuerst) für die Reihenfolge der Auswertung halten.
- Fassung 1 für falsch halten, weil sie in einem anderen System abbricht. Sie läuft in Snowflake; wer portabel schreiben will, wiederholt die Expression in WHERE.
- Mit `ROW_NUMBER` statt `RANK` gleich hohe Summen stillschweigend auf einen Platz verteilen.

Fehlerart nach Taipalus: Fassung 2 und 4 sind syntaktische Fehler; die Datenbank lehnt sie ab.

</details>
