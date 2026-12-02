# Nie oder nicht

Aufgabe: [tag07_sql/uebung-2_nie-oder-nicht.sql](../../tag07_sql/uebung-2_nie-oder-nicht.sql)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Fassung A prüft alle Bestellungen eines Kunden, Fassung B prüft jede Bestellung einzeln. Was passiert mit einem Kunden, der eine stornierte und eine nicht stornierte Bestellung hat?

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

`x NOT IN (Liste)` bedeutet `x <> a AND x <> b AND ...`. Steht ein NULL in der Liste, ist mindestens ein Vergleich UNKNOWN, und die ganze Bedingung wird nie wahr. `NOT EXISTS` fragt nur, ob eine passende Zeile existiert, und kennt dieses Problem nicht.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-SQL: [uebung-2_nie-oder-nicht_loesung.sql](uebung-2_nie-oder-nicht_loesung.sql)

### Ergebnis

- A (35'739): Wie viele Kunden haben keine einzige stornierte Bestellung?
- B (38'834): Wie viele Kunden haben mindestens eine Bestellung mit einem anderen Status als «storniert»?

Für die Treueaktion «nie storniert» passt A. Fassung C liefert 0, weil zwei Retouren keine `kunde_id` haben. Richtig gezählt haben 38'321 Kunden nie etwas retourniert.

### Begründung

| Menge | Kunden | Wer das ist |
|---|---:|---|
| nur in A | 13 | Kunden ohne Stornierung, deren Bestellungen alle keinen Status haben; `<>` lässt sie aus |
| nur in B | 3'108 | Kunden mit stornierten und nicht stornierten Bestellungen |

Die Summe bestätigt A: 44'020 Kunden haben eine Bestellung, 8'281 davon mindestens eine stornierte. 8'281 plus 35'739 ergibt 44'020.

RETOURE.RAW.RETOURE hat 8'581 Zeilen, aber nur 8'579 mit `kunde_id`. Wegen der zwei NULL-Werte ist `kunde_id NOT IN (...)` für keinen Kunden wahr. Mit `NOT EXISTS` geschrieben:

```sql
SELECT COUNT(DISTINCT b.kunde_id) AS customer_count
FROM   SHOP.RAW.BESTELLUNG b
WHERE  NOT EXISTS (SELECT 1
                   FROM   RETOURE.RAW.RETOURE r
                   WHERE  r.kunde_id = b.kunde_id);
```

Ergebnis: 38'321 Kunden ohne Retoure. 5'699 Kunden mit Retoure plus 38'321 ergeben wieder 44'020.

B und C laufen, beantworten aber nicht die gestellte Frage. In der Einteilung von Teil 2 sind das logische Fehler.

### Typische Denkfehler

- «Nicht storniert» je Bestellung prüfen, wenn die Frage «nie» je Kunde lautet.
- Einer 0 trauen, weil die Query ohne Fehlermeldung läuft. Eine 0 bei 44'020 Kunden verlangt eine zweite Prüfung.
- `NOT IN` mit einer Subquery auf eine Spalte, die NULL enthalten kann. `WHERE r.kunde_id IS NOT NULL` in der Subquery hilft ebenfalls, `NOT EXISTS` ist robuster.

</details>
