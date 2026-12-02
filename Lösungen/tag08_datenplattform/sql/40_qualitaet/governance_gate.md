# Governance-Gate

Aufgabe: [tag08_datenplattform/sql/40_qualitaet/governance_gate.sql](../../../../tag08_datenplattform/sql/40_qualitaet/governance_gate.sql) (Aufgabe 7.1)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Ein Objekt ist unvollständig, wenn mindestens eine der fünf Angaben fehlt.
Wie verbinden Sie fünf Bedingungen, von denen eine genügt?

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

`comment NOT ILIKE '%owner:%'` ist für ein Objekt ohne Kommentar weder wahr
noch falsch, sondern `NULL`, und `WHERE` verwirft die Zeile. Ein Objekt ohne
Kommentar braucht deshalb eine eigene Bedingung.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

```sql
  AND (comment IS NULL
       OR comment NOT ILIKE '%owner:%'
       OR comment NOT ILIKE '%classification:%'
       OR comment NOT ILIKE '%source_lineage:%'
       OR comment NOT ILIKE '%contract_version:%'
       OR comment NOT ILIKE '%freshness_slo:%')
```

`OR`, weil eine fehlende Angabe genügt. Ohne `comment IS NULL` fiele genau
das Objekt durch das Gate, dem am meisten fehlt.

Mit den Referenzlösungen meldet das Gate keine Zeile. Die Übersicht in Abschnitt 2
zeigt die Angaben aller 22 Objekte; Abschnitt 3 zeigt `fakt_bestellung`,
`fakt_ansicht` und `fakt_retoure` vertraulich und `fakt_lagerbestand` intern.
Die Bestandstabelle verbindet keinen Kunden und erbt deshalb keine strengere
Stufe.

### Typische Denkfehler

- Manche verbinden die Bedingungen mit `AND` statt mit `OR`. Dann meldet das
  Gate nur Objekte, denen alle fünf Angaben fehlen.
- Manche schreiben die Schemanamen klein (`'core'`). `INFORMATION_SCHEMA`
  führt sie aber in Grossbuchstaben, das Gate findet nichts und meldet
  scheinbar Erfolg.

Lösungs-SQL: [governance_gate_loesung.sql](governance_gate_loesung.sql)

</details>
