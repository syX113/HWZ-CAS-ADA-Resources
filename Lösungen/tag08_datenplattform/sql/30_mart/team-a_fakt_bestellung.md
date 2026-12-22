# Team A: fakt_bestellung

Aufgabe: [tag08_datenplattform/sql/30_mart/team-a_fakt_bestellung.sql](../../../../tag08_datenplattform/sql/30_mart/team-a_fakt_bestellung.sql) (Aufgabe 5.1)

<details>
<summary><strong>Tipp 1</strong></summary>

Eine Bestellung vom 3. März gehört zu der Kundenversion und der Artikelversion, die am 3. März galten. Welcher Tag der Bestellung ist der richtige Vergleichswert, und wie lautet die Bedingung für einen halboffenen Zeitraum?

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

- `AND b.bestelltag >= k.gueltig_ab AND b.bestelltag < k.gueltig_bis`
- `core.bestellposition.ist_gueltig` fasst zusammen, welche Positionen zählen (Sprint 2a).
- Der Grain ist die Position; die Kennung der Position steht in der Fact Table als Degenerate Dimension.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-SQL: [team-a_fakt_bestellung_loesung.sql](team-a_fakt_bestellung_loesung.sql)

| Lücke | Lösung | Begründung |
|---|---|---|
| 1 | `b.bestelltag >= k.gueltig_ab AND b.bestelltag < k.gueltig_bis` | Event Time, also die Kundenversion am Bestelltag |
| 2 | `b.bestelltag >= a.gueltig_ab AND b.bestelltag < a.gueltig_bis` | der Preisstand am Bestelltag |
| 3 | `p.ist_gueltig AND b.bestelltag < '2026-01-01'::DATE` | Gültige Positionen bis zum Ladeschnitt. Alle Bestellungen liegen vor dem 1.1.2026; die Bedingung ändert hier nichts, gehört aber in jede Lade-Query. |
| 4 | vertraulich | `dim_kunde` und `core.bestellung` sind vertraulich; die Fact Table erbt die strengste Stufe. |
| 5 | `bestell_id, position_nr` | eine Zeile je Position |

### Zeilen mit `-1` (Abschnitt 3)

1'902 Zeilen mit 116'831.80 CHF tragen `kunde_sid` `-1`. Das ist kein Fehler: Sie stammen aus 1'296 nicht stornierten Bestellungen, deren Kundennummer im CRM keinen Stammsatz hat. Der Platzhalter behält ihren Umsatz in der Summe und macht den Mangel zählbar. Wer sie mit `WHERE kunde_sid > 0` entfernt, verliert diesen Betrag, und die Vollständigkeitsprüfung gegen CORE geht nicht mehr auf.

### Fan-out (Abschnitt 4)

Ohne Zeitraumbedingung trifft jede Position jede Preisversion ihres Artikels. Aus 71'633 Zeilen werden 121'521, aus 4'299'423.38 CHF werden 7'348'742.74. Die Grain-Prüfung aus Abschnitt 1 hätte 49'888 statt 0 gemeldet, weil 39'342 Positionen mehrfach erscheinen.

### Gröberer Grain (Abschnitt 5)

Auf Tag, Kunde, Artikel und Kanal sind es 71'632 Zeilen, weil zwei Positionen in allen vier Angaben übereinstimmen; die Summe bleibt gleich. Beide Zeilenzahlen sind richtig, je für ihren Grain. Zu einem Kontrollwert gehört deshalb die Angabe, auf welchem Grain er gilt.

### Kontrollwerte

| Prüfung | Wert |
|---|---|
| Grain | 0 Dubletten |
| Vollständigkeit | CORE und Fact Table je 71'633 Zeilen und 4'299'423.38 CHF |
| `kunde_sid = -1` | 1'902 Zeilen, 116'831.80 CHF; `artikel_sid` und `kanal_sid` ohne `-1` |

</details>
