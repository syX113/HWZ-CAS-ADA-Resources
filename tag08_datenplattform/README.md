# Tag 8: Building a Data Platform

Projekttag. Vier Teams bauen gemeinsam eine kleine Datenplattform für den
Onlinehändler des Kurses: Rohschicht, Kernschicht, Dimensionen und vier Fact
Tables, verbunden zu einem Galaxy Schema. Am Ende beantwortet eine Abfrage
über zwei Geschäftsprozesse die Frage des Auftraggebers:

> Wie viel Umsatz entsteht je Produktansicht, je Monat und Kategorie des
> Geschäftsjahres 2025?

Alles Nötige zum Auftrag, zu den Teams und zum Zielmodell steht in
[teil-1_auftrag-und-abstimmung.md](teil-1_auftrag-und-abstimmung.md).

## Ablauf des Tages

| Zeit | Block | Datei |
|---|---|---|
| 08.15 | Auftrag, Bus Matrix, Data Contract, Ingestion | [teil-1_auftrag-und-abstimmung.md](teil-1_auftrag-und-abstimmung.md) |
| 10.00 | Sprint 1: Rohschicht, danach Review 1 | [sprint-1_rohschicht.md](sprint-1_rohschicht.md) |
| 11.10 | Sprint 2a: Kernschicht | [sprint-2a_kernschicht.md](sprint-2a_kernschicht.md) |
| 12.35 | Sprint 2b: Dimensionen, danach Review 2 | [sprint-2b_dimensionen.md](sprint-2b_dimensionen.md) |
| 14.15 | Sprint 3: Fact Tables, danach Review 3 | [sprint-3_fact-tables.md](sprint-3_fact-tables.md) |
| 15.35 | Sprint 4: Galaxy Schema, Zusatz mit Python | [sprint-4_galaxy-schema.md](sprint-4_galaxy-schema.md) |
| 16.20 | Übergabe und Rückschau | [uebergabe-und-rueckschau.md](uebergabe-und-rueckschau.md) |

Um 10.30, 12.30 und 14.30 Uhr legt das Plattform-Team unangekündigt je eine
Nachlieferung des Ereignisstroms in die Landezone.

## Aufgaben

| Nr. | Titel | Format | Richtzeit | Daten | Datei |
|---|---|---|---|---|---|
| 1.1 | Bus Matrix | Skizze | 10 min | Zielmodell | [vorlagen/bus-matrix_vorlage.md](vorlagen/bus-matrix_vorlage.md) |
| 1.2 | Beschlüsse zur eigenen Dimension | Entscheidung | 10 min | Spalten der Quelle | [teil-1](teil-1_auftrag-und-abstimmung.md) |
| 1.3 | Ein Vorgang, zwei Kalendertage | Vorhersage | 5 min | zwei Beispielzeilen | [teil-1](teil-1_auftrag-und-abstimmung.md) |
| 1.4 | Gemeinsame Werte: Kanal und nicht angemeldete Besuche | Entscheidung | 5 min | `referenz/kanal.csv` | [teil-1](teil-1_auftrag-und-abstimmung.md) |
| 1.5 | Data Contract der eigenen Dimension | Lücke in der Vorlage | 10 min | Beschlüsse aus 1.2 | [vorlagen/data-contract_vorlage.md](vorlagen/data-contract_vorlage.md) |
| 1.6 | Reihenfolge beim Strom | Reihenfolge | 5 min | keine | [teil-1](teil-1_auftrag-und-abstimmung.md) |
| 2.1 | Rohschicht laden | Lücke im Gerüst | 40 min | Landezone | `sql/10_raw/team-*.sql` |
| 2.2 | Der zweite Lauf | Vorhersage | 5 min | eigene Rohtabelle | [sprint-1](sprint-1_rohschicht.md) |
| 2.3 | Abbruch beim Laden der Codeliste | Fehlersuche | 5 min | `referenz/retourengrund.csv` | [sprint-1](sprint-1_rohschicht.md) |
| 2.4 | Review 1: vollständig? | Zahl plausibilisieren | 15 min | Rohtabellen | [sprint-1](sprint-1_rohschicht.md) |
| 3.1 | Kernschicht aufbauen | Lücke im Gerüst | 30 min | Rohtabellen | `sql/20_core/team-*.sql` |
| 3.2 | Bereinigen oder verwerfen | Entscheidung | 5 min | `core.bestellposition` | [sprint-2a](sprint-2a_kernschicht.md) |
| 3.3 | Zwei Zahlen für Sitzungen | offene Frage | 5 min | `core.event` | [sprint-2a](sprint-2a_kernschicht.md) |
| 4.1 | Dimension laden | Lücke im Gerüst | 30 min | Kernschicht | `sql/30_mart/team-*_dim_*.sql` |
| 4.2 | Type 2 auch auf dem Ort? | Vorhersage | 5 min | `core.kunde_abzug` | [sprint-2b](sprint-2b_dimensionen.md) |
| 4.3 | Neu aufbauen oder nachführen | Vergleich | 10 min | `mart.dim_artikel` | [sprint-2b](sprint-2b_dimensionen.md) |
| 4.4 | Review 2: Zusicherungen gegenseitig prüfen | Code lesen | 20 min | Dimensionen | [sql/40_qualitaet/scd2_zusicherungen.sql](sql/40_qualitaet/scd2_zusicherungen.sql) |
| 5.1 | Fact Table laden | Lücke im Gerüst | 40 min | Kernschicht, Dimensionen | `sql/30_mart/team-*_fakt_*.sql` |
| 5.2 | Zwei Ladeläufe, zwei Ergebnisse | Vorhersage | 10 min | `mart.fakt_ansicht` | [sprint-3](sprint-3_fact-tables.md) |
| 5.3 | Bestand über die Zeit | Zahl plausibilisieren | 5 min | `mart.fakt_lagerbestand` | [sprint-3](sprint-3_fact-tables.md) |
| 5.4 | Review 3: Abweichungen eingrenzen | Fehlersuche | 20 min | Kontrollwerte | [sprint-3](sprint-3_fact-tables.md) |
| 6.1 | Umsatz je Ansicht | Lücke im Gerüst | 15 min | zwei Fact Tables | [sql/50_analyse/umsatz_je_ansicht.sql](sql/50_analyse/umsatz_je_ansicht.sql) |
| 6.2 | Zwei Abfragen, zwei Summen | Vergleich | 5 min | zwei Fact Tables | [sprint-4](sprint-4_galaxy-schema.md) |
| 6.3 | Darf das Ergebnis weitergegeben werden? | Entscheidung | 10 min | Ergebnis von 6.1 | [sprint-4](sprint-4_galaxy-schema.md) |
| 6.4 | Zusatz: Auswertung mit Python | Code ergänzen | 15 min | Ergebnis von 6.1 | [sprint-4](sprint-4_galaxy-schema.md) |
| 7.1 | Das Governance-Gate | Code lesen | 5 min | `information_schema` | [sql/40_qualitaet/governance_gate.sql](sql/40_qualitaet/governance_gate.sql) |
| 7.2 | Übergabe an Tag 15 | Vorlage ausfüllen | 5 min | eigene Dateien | [vorlagen/uebergabe_vorlage.md](vorlagen/uebergabe_vorlage.md) |
| 7.3 | Rückschau | offene Frage | 10 min | keine | [uebergabe-und-rueckschau.md](uebergabe-und-rueckschau.md) |

Die Aufgaben 2.1, 3.1, 4.1 und 5.1 löst jedes Team in seiner eigenen Datei
(`team-a` bis `team-d`). Die übrigen Aufgaben bearbeiten alle Teams. Lösungen
mit gestuften Tipps stehen im Ordner
[Lösungen/tag08_datenplattform](../Lösungen/tag08_datenplattform/README.md).

## Vorlagen

| Vorlage | Wofür |
|---|---|
| [bus-matrix_vorlage.md](vorlagen/bus-matrix_vorlage.md) | Prozesse, Grain und Dimensionen auf einer Seite |
| [data-contract_vorlage.md](vorlagen/data-contract_vorlage.md) | Vertrag je Dimension: Schlüssel, Historisierung, Zusagen, Version |
| [review-checkliste_vorlage.md](vorlagen/review-checkliste_vorlage.md) | Definition of Done und Prüfpunkte je Sprint |
| [uebergabe_vorlage.md](vorlagen/uebergabe_vorlage.md) | README je Team für die Übergabe an Tag 15 |

## So starten Sie

1. **Anmelden.** Alle Teams arbeiten auf derselben Snowflake-Instanz. Die
   Kursleitung nennt die Kontokennung; Sie melden sich mit Ihrem Kursbenutzer
   `KURSnn` an.
2. **Rolle und Warehouse setzen.** Jedes Team hat eine eigene Rolle und ein
   eigenes Warehouse. Wer ein Objekt anlegt, besitzt es; deshalb immer in der
   Teamrolle arbeiten:

   ```sql
   USE ROLE TEAM_A;              -- TEAM_B, TEAM_C oder TEAM_D
   USE WAREHOUSE WH_TEAM_A;
   USE DATABASE CAS_ADA;
   ```

3. **Umgebung prüfen.** [sql/00_setup/99_setup_pruefung.sql](sql/00_setup/99_setup_pruefung.sql)
   ausführen. Erwartet sind vier Zeilen mit `ok`.
4. **Dateien öffnen.** Im Snowsight einen Workspace aus dem Kursrepository
   anlegen: «Projects», «Workspaces», «From Git repository», Repository URL
   `https://github.com/syX113/hzw-ada-data-setup`, API Integration
   `GITHUB_INTEGRATION`, «Public repository». Die Dateien dieses Ordners liegen
   dort unter `tag08_datenplattform/`; öffnen Sie die Datei des eigenen Teams.
   Die Datei ist das Ergebnis, nicht das Arbeitsblatt: Was nur in einem
   Arbeitsblatt steht, kann am Ende niemand wiederherstellen.

Die Datenbank `CAS_ADA` mit Landezone, Schemas, Rollen und den Dimensionen
`dim_datum` und `dim_kanal` richtet das Plattform-Team vor dem Kurstag ein
([sql/00_setup](sql/00_setup/00_setup_plattform.sql)). Ohne Snowflake lässt sich
die ganze Referenzlösung lokal mit DuckDB nachrechnen:

```bash
.venv/bin/python "Lösungen/tag08_datenplattform/pruefung_duckdb.py"
```

## Ordner `sql/`

| Ordner | Inhalt | Wer |
|---|---|---|
| `00_setup/` | Plattform einrichten, Nachlieferungen, Wiederherstellung, Prüfung | Plattform-Team |
| `10_raw/` | Rohschicht je Team, Sprint 1 | Teams A bis D |
| `20_core/` | Kernschicht je Team, Sprint 2a | Teams A bis D |
| `30_mart/` | Dimensionen (Sprint 2b) und Fact Tables (Sprint 3) | Teams A bis D |
| `40_qualitaet/` | Zusicherungen und Governance-Gate | alle |
| `50_analyse/` | prozessübergreifende Auswertung, Sprint 4 | alle |
