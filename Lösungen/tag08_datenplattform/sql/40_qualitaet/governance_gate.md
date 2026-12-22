# Governance-Gate

Aufgabe: [tag08_datenplattform/sql/40_qualitaet/governance_gate.sql](../../../../tag08_datenplattform/sql/40_qualitaet/governance_gate.sql) (Aufgabe 7.1)

<details>
<summary><strong>Tipp 1</strong></summary>

Ein Objekt ist unvollständig, wenn mindestens eine der fünf Angaben fehlt. Wie verbinden Sie fünf Bedingungen, von denen eine genügt?

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

`comment NOT ILIKE '%owner:%'` ist für ein Objekt ohne Kommentar weder wahr noch falsch, sondern `NULL`, und `WHERE` verwirft die Zeile. Ein Objekt ohne Kommentar braucht deshalb eine eigene Bedingung.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-SQL: [governance_gate_loesung.sql](governance_gate_loesung.sql)

```sql
  AND (comment IS NULL
       OR comment NOT ILIKE '%owner:%'
       OR comment NOT ILIKE '%classification:%'
       OR comment NOT ILIKE '%source_lineage:%'
       OR comment NOT ILIKE '%contract_version:%'
       OR comment NOT ILIKE '%freshness_slo:%')
```

Eine fehlende Angabe genügt, deshalb `OR`. Mit `AND` meldete das Gate nur Objekte, denen alle fünf Angaben fehlen. Ohne `comment IS NULL` bliebe gerade ein Objekt ganz ohne Kommentar unbemerkt.

Die Schemanamen stehen in Grossbuchstaben, weil `INFORMATION_SCHEMA` sie so führt. Mit `'core'` und `'mart'` findet die Query nichts und meldet keine Zeile, was wie ein bestandenes Gate aussieht.

### Einstufung der Fact Tables (Abschnitt 3)

`fakt_bestellung`, `fakt_ansicht` und `fakt_retoure` sind vertraulich, weil sie `dim_kunde` verbinden. `fakt_lagerbestand` verbindet keinen Kunden und ist intern.

### Kontrollwerte

Mit den Referenzlösungen meldet das Gate keine Zeile. Die Übersicht in Abschnitt 2 zeigt die Angaben aller 22 Objekte.

</details>
