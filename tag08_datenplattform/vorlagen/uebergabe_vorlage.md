# Vorlage: Übergabe je Team (README)

Das README richtet sich an jemanden, der an Tag 15 mit der Plattform
weiterarbeitet und heute nicht dabei war. Alles, was zum Wiederherstellen
nötig ist, steht hier oder in einer verlinkten Datei.

## Team ..., Prozess ...

| Angabe | Inhalt |
|---|---|
| Fact Table | `mart.fakt_...` |
| Grain | eine Zeile je ... |
| Kennzahlen und Art | ... (additiv, semi-additiv) |
| eigene Dimension | `mart.dim_...`, Data Contract `vertraege/dim_....yml`, Version ... |
| verwendete fremde Dimensionen | ... |
| Ladeschnitt | 1.1.2026, 00.00 Uhr Europe/Zurich |

## Dateien in Ausführungsreihenfolge

| Nr. | Datei | erzeugt | Kontrollwert danach |
|---:|---|---|---|
| 1 | `sql/10_raw/team-..._....sql` | ... | ... Zeilen |
| 2 | `sql/20_core/team-..._....sql` | ... | ... |
| 3 | `sql/30_mart/team-..._dim_....sql` | ... | ... Sätze, ... aktuell |
| 4 | `sql/30_mart/team-..._fakt_....sql` | ... | ... Zeilen, Summe ... |

Voraussetzungen anderer Teams: ...

## Governance

| Objekt | owner | classification | contract_version | freshness_slo |
|---|---|---|---|---|
| ... | | | | |

Prüfung: `sql/40_qualitaet/governance_gate.sql` meldet keine Zeile.

## Bekannte Besonderheiten und Entscheidungen

| Befund | Anzahl | Entscheidung |
|---|---|---|
| ... | ... | korrigiert, gekennzeichnet oder verworfen, weil ... |

## Offene Punkte

- ...
