# Nie oder nicht

Aufgabe: [tag07_sql/uebung-2_nie-oder-nicht.sql](../../tag07_sql/uebung-2_nie-oder-nicht.sql)

<details>
<summary><strong>Tipp 1</strong></summary>

Fassung A prüft alle Bestellungen eines Kunden, Fassung B prüft jede Bestellung einzeln. Was passiert mit einem Kunden, der eine stornierte und eine nicht stornierte Bestellung hat?

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

`x NOT IN (Liste)` bedeutet `x <> a AND x <> b AND ...`. Steht ein NULL in der Liste, ist mindestens ein Vergleich UNKNOWN, und die ganze Bedingung wird nie wahr. `NOT EXISTS` fragt nur, ob eine passende Zeile existiert, und kennt dieses Problem nicht.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-SQL: [uebung-2_nie-oder-nicht_loesung.sql](uebung-2_nie-oder-nicht_loesung.sql)

Zur Treueaktion passt Fassung A mit 35'739 Kunden. Fassung C liefert 0, weil zwei Retouren keine `kunde_id` haben; tatsächlich haben 38'321 Kunden nie etwas retourniert.

### Die Frage hinter A und B (Schritt 1)

- A: Wie viele Kunden haben keine einzige stornierte Bestellung? 35'739
- B: Wie viele Kunden haben mindestens eine Bestellung mit einem anderen Status als «storniert»? 38'834

B prüft jede Bestellung für sich, «nie» ist aber eine Bedingung an alle Bestellungen eines Kunden. In der Einteilung von Teil 2 ist das ein logischer Fehler.

### Kundenmengen und Summe (Schritte 2 und 3)

| Menge | Kunden | Status ihrer Bestellungen |
|---|---:|---|
| nur in A | 13 | alle ohne Status; `<>` lässt sie aus |
| nur in B | 3'108 | stornierte und nicht stornierte |

44'020 Kunden haben eine Bestellung, 8'281 davon mindestens eine stornierte. 8'281 plus 35'739 ergibt 44'020, Fassung A geht also auf.

### Die 0 in Fassung C (Schritt 4)

RETOURE.RAW.RETOURE hat 8'581 Zeilen, aber nur 8'579 mit `kunde_id`. Wegen der zwei NULL-Werte ist `kunde_id NOT IN (...)` für keinen Kunden wahr. Eine Meldung gibt es nicht, aber eine 0 bei 44'020 Kunden ist Grund genug nachzusehen. Mit `NOT EXISTS` geschrieben:

```sql
SELECT COUNT(DISTINCT b.kunde_id) AS customer_count
FROM   SHOP.RAW.BESTELLUNG b
WHERE  NOT EXISTS (SELECT 1
                   FROM   RETOURE.RAW.RETOURE r
                   WHERE  r.kunde_id = b.kunde_id);
```

Das ergibt 38'321 Kunden ohne Retoure, zusammen mit den 5'699 Kunden mit Retoure wieder 44'020. `WHERE r.kunde_id IS NOT NULL` in der Subquery hilft ebenfalls, geht aber leicht vergessen.

</details>
