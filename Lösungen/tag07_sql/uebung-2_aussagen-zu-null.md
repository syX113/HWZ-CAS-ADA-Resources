# Sechs Aussagen zu NULL

Aufgabe: [tag07_sql/uebung-2_aussagen-zu-null.sql](../../tag07_sql/uebung-2_aussagen-zu-null.sql)

<details>
<summary><strong>Tipp 1</strong></summary>

Fragen Sie bei jeder Aussage zuerst, woher das NULL kommt: aus den Daten (60 Artikel ohne Kategorie, 25 Bestellungen ohne Status) oder aus einem LEFT JOIN, der fehlende Partner mit NULL auffüllt. Danach: Welcher Teil der Query sieht das NULL, ein Vergleich, ein Aggregat oder die Gruppierung?

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Ein Vergleich mit NULL ist unbekannt, auch innerhalb von `IN`, und `WHERE` behält nur wahre Zeilen. Aggregate Functions übergehen NULL, nur `COUNT(*)` zählt Zeilen. `GROUP BY` und `DISTINCT` fassen alle NULL zu einer Gruppe zusammen, `COUNT(DISTINCT spalte)` zählt diese Gruppe nicht mit.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-SQL: [uebung-2_aussagen-zu-null_loesung.sql](uebung-2_aussagen-zu-null_loesung.sql)

Die Aussagen 2 und 6 stimmen, 1, 4 und 5 stimmen nicht, und 3 hängt von der Frage ab.

| Aussage | Urteil | Datenbestand |
|---|---|---|
| 1 `ON` oder `WHERE` ist gleichgültig | stimmt nicht | 58'110 gegen 11'820 Zeilen |
| 2 `SUM(CASE ... END)` ohne `ELSE` | stimmt | 740'262.21 CHF |
| 3 `AVG` ist der Umsatz je Kunde | kommt darauf an | 110.66 CHF über 37'798 Kunden, 44.48 CHF über 94'043 |
| 4 `IN ('Jeans', NULL)` findet auch die Artikel ohne Kategorie | stimmt nicht | 1'996 Zeilen, nur Jeans |
| 5 `COUNT(*)` liefert für Kunden ohne Bestellung 0 | stimmt nicht | 51'187 Kunden mit je 1 |
| 6 `GROUP BY` liefert eine Zeile mehr als `COUNT(DISTINCT)` | stimmt | 27 Gruppen, 26 Kategorien |

### Begründet und richtiggestellt (Schritt 3)

1. Im `ON` bleibt jede Bestellung, nur das Segment fehlt. Im `WHERE` fallen die mit NULL ergänzten Zeilen weg, und der LEFT JOIN wirkt wie ein INNER JOIN. Sollen alle Zeilen der linken Tabelle bleiben, gehört eine Bedingung auf die rechte Tabelle ins `ON`.
2. Ohne `ELSE` liefert `CASE` für alle anderen Zeilen NULL, und `SUM` übergeht sie. NULL käme nur heraus, wenn alle Werte NULL wären.
3. `AVG` übergeht die Kunden ohne Umsatz. `AVG(revenue)` ist also der Durchschnitt je Kunde mit Umsatz, `AVG(COALESCE(revenue, 0))` der Durchschnitt je Kunde im Stamm. In beiden fehlen die 1'045 Kunden ohne Stammsatz mit 116'831.80 CHF. Welcher Durchschnitt gemeint ist, gehört als Satz in den Kopf der Auswertung.
4. `IN` steht für `kategorie = 'Jeans' OR kategorie = NULL`, und der zweite Vergleich ist nie wahr. Mit `WHERE kategorie = 'Jeans' OR kategorie IS NULL` kommen beide Gruppen heraus, zusammen 2'056 Artikel.
5. `COUNT(*)` zählt auch die Zeile, die der LEFT JOIN mit NULL auffüllt. `COUNT(b.bestell_id)` zählt Bestellungen und liefert für Kunden ohne Bestellung 0. Mit `COUNT(*)` ergäbe die Summe über alle Kunden 107'802 statt 56'615 Bestellungen.
6. `GROUP BY` bildet für die 60 Artikel ohne Kategorie eine eigene Gruppe, `COUNT(DISTINCT kategorie)` zählt sie nicht mit.

Wer den Aussagen 1, 4 oder 5 folgt, erhält eine Query, die ohne Meldung läuft und die falsche Zahl liefert, in der Einteilung von Teil 2 einen logischen Fehler.

### Fürs Plenum (5 Minuten)

Zu jeder Aussage per Handzeichen abstimmen, dann die Aussagen mit der grössten Uneinigkeit besprechen.

1. Welche Regel erklärt Aussage 1 und Aussage 4 zugleich?
2. 110.66 oder 44.48 CHF: Welche Zahl gehört in welchen Bericht?
3. Mit welchen zwei Zählungen prüfen Sie in einer fremden Query, ob NULL das Ergebnis verändert?

</details>
