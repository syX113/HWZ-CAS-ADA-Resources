# Sechs Aussagen zu NULL

Aufgabe: [tag07_sql/uebung-2_aussagen-zu-null.sql](../../tag07_sql/uebung-2_aussagen-zu-null.sql)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Fragen Sie bei jeder Aussage zuerst, woher das NULL kommt: aus den Daten (60 Artikel ohne Kategorie, 25 Bestellungen ohne Status) oder aus einem LEFT JOIN, der fehlende Partner mit NULL auffüllt. Danach: Welcher Teil der Query sieht das NULL, ein Vergleich, ein Aggregat oder die Gruppierung?

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Ein Vergleich mit NULL ist unbekannt, auch innerhalb von `IN`, und `WHERE` behält nur wahre Zeilen. Aggregate Functions übergehen NULL, nur `COUNT(*)` zählt Zeilen. `GROUP BY` und `DISTINCT` fassen alle NULL zu einer Gruppe zusammen, `COUNT(DISTINCT spalte)` zählt diese Gruppe nicht mit.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-SQL: [uebung-2_aussagen-zu-null_loesung.sql](uebung-2_aussagen-zu-null_loesung.sql)

### Ergebnis

| Aussage | Urteil | Datenbestand |
|---|---|---|
| 1 `ON` oder `WHERE` ist gleichgültig | stimmt nicht | 58'110 gegen 11'820 Zeilen |
| 2 `SUM(CASE ... END)` ohne `ELSE` | stimmt | 740'262.21 CHF |
| 3 `AVG` ist der Umsatz je Kunde | kommt darauf an | 110.66 CHF über 37'798 Kunden, 44.48 CHF über 94'043 |
| 4 `IN ('Jeans', NULL)` findet auch die Artikel ohne Kategorie | stimmt nicht | 1'996 Zeilen, nur Jeans |
| 5 `COUNT(*)` liefert für Kunden ohne Bestellung 0 | stimmt nicht | 51'187 Kunden mit je 1 |
| 6 `GROUP BY` liefert eine Zeile mehr als `COUNT(DISTINCT)` | stimmt | 27 Gruppen, 26 Kategorien |

### Begründung

1. Im `ON` bleibt jede Bestellung, nur das Segment fehlt. Im `WHERE` fallen die mit NULL ergänzten Zeilen weg.
2. `CASE` liefert für alle anderen Zeilen NULL, und `SUM` übergeht sie.
3. `AVG` übergeht die Kunden ohne Umsatz. Welcher Durchschnitt gemeint ist, entscheidet die Frage.
4. `IN` steht für `kategorie = 'Jeans' OR kategorie = NULL`, und der zweite Vergleich ist nie wahr.
5. `COUNT(*)` zählt die ergänzte Zeile mit, `COUNT(b.bestell_id)` liefert 0.
6. `GROUP BY` bildet für die 60 Artikel ohne Kategorie eine eigene Gruppe, `COUNT(DISTINCT)` übergeht NULL.

Die Aussagen 1, 4 und 5 führen zu Fehlern ohne Fehlermeldung, in der Einteilung von Teil 2 zu logischen Fehlern. Aussage 3 ist eine Frage der Definition; die Definition gehört als Satz in den Kopf der Auswertung.

Richtiggestellt:

- Aussage 1: Eine Bedingung auf die rechte Tabelle steht im `ON`, wenn alle Zeilen der linken Tabelle bleiben sollen. Im `WHERE` macht sie aus dem LEFT JOIN einen INNER JOIN.
- Aussage 3: `AVG(revenue)` ist der Durchschnitt je Kunde mit Umsatz, 110.66 CHF. Je Kunde im Stamm rechnet `AVG(COALESCE(revenue, 0))`, 44.48 CHF. Beide lassen die 1'045 Kunden ohne Stammsatz mit 116'831.80 CHF aus.
- Aussage 4: `WHERE kategorie = 'Jeans' OR kategorie IS NULL` findet beide Gruppen, 2'056 Artikel.
- Aussage 5: `COUNT(b.bestell_id)` zählt Bestellungen und liefert für Kunden ohne Bestellung 0. Mit `COUNT(*)` ergäbe die Summe über alle Kunden 107'802 statt 56'615 Bestellungen.

### Typische Denkfehler

- NULL wird wie ein Wert behandelt, der sich mit `=` oder `IN` finden lässt. Dafür gibt es nur `IS NULL`.
- Ein LEFT JOIN behalte immer alle Zeilen der linken Tabelle. Er behält sie nur, bis ein `WHERE` auf die rechte Tabelle filtert.
- `COUNT` zähle Einträge. `COUNT(*)` zählt Zeilen, auch die Zeilen, die ein LEFT JOIN mit NULL auffüllt.
- Ohne `ELSE` werde jede Summe NULL. Aggregate Functions übergehen NULL; NULL kommt nur heraus, wenn alle Werte einer Gruppe NULL sind.

### Leitfragen für die Besprechung

Zu jeder Aussage per Handzeichen abstimmen, dann die Aussagen mit der grössten Uneinigkeit besprechen.

1. Bei welcher Aussage lagen die meisten falsch, und welches Bild von NULL stand dahinter?
2. Welche Regel erklärt Aussage 1 und Aussage 4 zugleich?
3. 110.66 oder 44.48 CHF: Welche Zahl gehört in welchen Bericht, und wo steht die Definition?
4. Mit welchen zwei Zählungen prüfen Sie in einer fremden Query, ob NULL das Ergebnis verändert?

</details>
