# Umsatz je Ansicht

Aufgabe: [tag08_datenplattform/sql/50_analyse/umsatz_je_ansicht.sql](../../../../tag08_datenplattform/sql/50_analyse/umsatz_je_ansicht.sql) (Aufgaben 6.1 bis 6.3)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Die beiden Teil-Queries haben dieselben drei Keys: Jahr, Monat,
Kategorie. Der `FULL OUTER JOIN` behält Zeilen, die nur auf einer Seite
vorkommen; in diesen Zeilen sind die Spalten der anderen Seite `NULL`.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

- `COALESCE(r.monat, v.monat)` nimmt den Wert der Seite, die einen hat.
- `NULLIF(v.view_count, 0)` macht aus 0 ein `NULL`; eine Division durch
  `NULL` ergibt `NULL` statt eines Fehlers.
- Für den Kopf: Welche Einstufung und welche Freshness haben die beiden Fact
  Tables? Es gilt die strengste Einstufung und die späteste Zusage.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

| Lücke | Lösung |
|---|---|
| 1 | Ladeschnitt `1.1.2026, 00.00 Uhr Europe/Zurich, für beide Fact Tables gleich`; `classification vertraulich (strengste der Beiträge)`; `freshness_slo verfügbar bis 07.00 des Folgetags (späteste)` |
| 2 | `COALESCE(r.jahr, v.jahr)`, `COALESCE(r.monat, v.monat)`, `COALESCE(r.category, v.category)` |
| 3 | `r.jahr = v.jahr AND r.monat = v.monat AND r.category = v.category` |
| 4 | `r.revenue / NULLIF(v.view_count, 0)` |

### Kontrollwerte

| Prüfung | Wert |
|---|---|
| Zeilen | 336: 28 Kategoriewerte in 12 Monaten |
| Summe `revenue`, Summe `umsatz` in `fakt_bestellung` | 4'299'423.38, 4'299'423.38 |
| Summe `view_count`, Summe `ansichten` in `fakt_ansicht` | 259'269, 259'269 |
| höchster Umsatz je Ansicht | Dezember, Outerwear & Coats, 47.99 CHF |
| Zeilen ohne Umsatz | 12, Kategorie «unbekannt», 640 Ansichten der Inferred Members |
| Zeilen ohne Ansichten | 0 |
| direkter Join (Abschnitt 3) | 3'486'918'837.45, das 811-Fache |
| Zellen unter fünf Kunden (Abschnitt 4) | 4, alle Clothing Sets: März 1, Januar 3, Mai 3, April 4 |

Die Freshness der Auswertung richtet sich nach dem trägsten Beitrag:
`fakt_ansicht` wäre stündlich aktuell, `fakt_bestellung` erst um 07.00 Uhr des
Folgetags. Vergleichbar sind beide nur bis zu einem gemeinsamen Zeitpunkt,
hier dem Ladeschnitt.

### Typische Denkfehler

- Manche verbinden mit `INNER JOIN` statt mit `FULL OUTER JOIN`. Dann fallen
  die zwölf Zeilen «unbekannt» heraus, und die Invariante der Ansichten zeigt
  258'629 statt 259'269.
- Manche nehmen die Keys nur aus `r`. In den zwölf Zeilen ohne Umsatz stehen
  Monat und Kategorie dann leer.

Lösungs-SQL: [umsatz_je_ansicht_loesung.sql](umsatz_je_ansicht_loesung.sql)

</details>
