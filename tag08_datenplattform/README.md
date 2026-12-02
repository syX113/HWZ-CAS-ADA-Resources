# Tag 8: Building a Data Platform

Projekttag. Vier Teams bauen gemeinsam eine kleine Datenplattform für den
Onlinehändler des Kurses: Raw Layer, Core Layer, Dimensionen und vier Fact
Tables, verbunden zu einem Galaxy Schema. Am Ende beantwortet eine Query
über zwei Geschäftsprozesse die Frage des Auftraggebers:

> Wie viel Umsatz entsteht je Produktansicht, je Monat und Kategorie des
> Geschäftsjahres 2025?

Auftrag, Teams und Zielmodell stehen in
[teil-1_auftrag-und-abstimmung.md](teil-1_auftrag-und-abstimmung.md).

## Ablauf

Der Tag folgt den Layers der Plattform. Um 10.30, 12.30 und 14.30 Uhr legt
das Plattform-Team unangekündigt je eine Nachlieferung des Event Streams in
die Landing Zone.

```mermaid
flowchart TB
    subgraph P12["Teil 1 und 2"]
        direction LR
        T1["08.15 Auftrag, Abstimmung<br/>und Ingestion"] --> S1["10.00 Sprint 1<br/>Raw Layer, Review 1"] --> S2A["11.10 Sprint 2a<br/>Core Layer"]
    end
    subgraph P3["Teil 3"]
        direction LR
        R1["Reflexion 1<br/>Grain beurteilen"] --> S2B["12.35 Sprint 2b<br/>Dimensionen, Review 2"] --> SB["13.55 Block<br/>Stream und Batch"] --> R2["Reflexion 2<br/>Laden und Historie"]
    end
    subgraph P4["Teil 4"]
        direction LR
        S3["14.15 Sprint 3<br/>Fact Tables, Review 3"] --> S4["15.35 Sprint 4<br/>Galaxy Schema"] --> R3["Reflexion 3<br/>Betrieb in drei Sätzen"] --> UE["16.20 Übergabe<br/>und Rückschau"]
    end
    P12 --> P3 --> P4
    classDef reflexion stroke-dasharray: 4 3
    class R1,R2,R3 reflexion
```

| Nr. | Aufgabe | Worum es geht | Zeit | nach Teil |
|---:|---|---|---|---|
| 1.1 | [Bus Matrix](teil-1_auftrag-und-abstimmung.md#aufgabe-11-bus-matrix) | Die Bus Matrix der vier Prozesse bestätigen | 5 Minuten | 1 Auftrag und Abstimmung |
| 1.2 | [Beschlüsse zur eigenen Dimension](teil-1_auftrag-und-abstimmung.md#aufgabe-12-beschlüsse-zur-eigenen-dimension) | Attribute und SCD-Typ der eigenen Dimension festlegen | 10 Minuten | 1 Auftrag und Abstimmung |
| 1.3 | [Ein Vorgang, zwei Kalendertage](teil-1_auftrag-und-abstimmung.md#aufgabe-13-ein-vorgang-zwei-kalendertage) | Klären, in welcher Zeitzone der Tag eines Vorgangs gilt | 5 Minuten | 1 Auftrag und Abstimmung |
| 1.4 | [Gemeinsame Werte](teil-1_auftrag-und-abstimmung.md#aufgabe-14-gemeinsame-werte) | Kanäle aus zwei Systemen und fehlende Kunden abbilden | 5 Minuten | 1 Auftrag und Abstimmung |
| 1.5 | [Data Contract der eigenen Dimension](teil-1_auftrag-und-abstimmung.md#aufgabe-15-data-contract-der-eigenen-dimension) | Die Beschlüsse als Data Contract festhalten | 10 Minuten | 1 Auftrag und Abstimmung |
| 1.6 | [Reihenfolge beim Event Stream](teil-1_auftrag-und-abstimmung.md#aufgabe-16-reihenfolge-beim-event-stream) | Tabelle, Stream und Task in die richtige Reihenfolge bringen | 5 Minuten | 2 Ingestion |
| 2.1 | [Raw Layer laden](sprint-1_raw-layer.md#aufgabe-21-raw-layer-laden) | Die eigenen Quellen unverändert und mit Herkunft laden | 40 Minuten | 2 Sprint 1: Raw Layer |
| 2.2 | [Der zweite Lauf](sprint-1_raw-layer.md#aufgabe-22-der-zweite-lauf) | Abschätzen, was ein wiederholter Ladelauf bewirkt | 5 Minuten | 2 Sprint 1: Raw Layer |
| 2.3 | [Abbruch beim Laden der Codeliste](sprint-1_raw-layer.md#aufgabe-23-abbruch-beim-laden-der-codeliste) | Einen Ladefehler wegen des Encodings richtig beheben | 5 Minuten | 2 Sprint 1: Raw Layer |
| 2.4 | [Review 1, vollständig?](sprint-1_raw-layer.md#aufgabe-24-review-1-vollständig) | Prüfen, ob der Raw Layer alles enthält, was geliefert wurde | 15 Minuten | 2 Sprint 1: Raw Layer |
| 3.1 | [Core Layer aufbauen](sprint-2a_core-layer.md#aufgabe-31-core-layer-aufbauen) | Typisieren, Dubletten entfernen und Auffälliges kennzeichnen | 30 Minuten | 2 Sprint 2a: Core Layer |
| 3.2 | [Bereinigen oder verwerfen](sprint-2a_core-layer.md#aufgabe-32-bereinigen-oder-verwerfen) | Für fünf auffällige Fälle entscheiden, was damit geschieht | 5 Minuten | 2 Sprint 2a: Core Layer |
| 3.3 | [Zwei Zahlen für Sessions](sprint-2a_core-layer.md#aufgabe-33-zwei-zahlen-für-sessions) | Dem Marketing erklären, warum es zwei Zahlen für Sessions gibt | 5 Minuten | 2 Sprint 2a: Core Layer |
| | [Reflexion 1: Grain beurteilen](reflexion-1_grain-beurteilen.md) | Zwei Gegenvorschläge zum Grain von `fakt_ansicht` beurteilen | 10 Minuten, danach 5 Minuten im Plenum | 3 vor Sprint 2b |
| 4.1 | [Dimension laden](sprint-2b_dimensionen.md#aufgabe-41-dimension-laden) | Die eigene Dimension mit stabilem Surrogate Key laden | 30 Minuten | 3 Sprint 2b: Dimensionen |
| 4.2 | [Type 2 auch auf dem Ort?](sprint-2b_dimensionen.md#aufgabe-42-type-2-auch-auf-dem-ort) | Prüfen, ob sich ein Type 2 für den Wohnort lohnt | 5 Minuten | 3 Sprint 2b: Dimensionen |
| 4.3 | [Neu aufbauen oder nachführen](sprint-2b_dimensionen.md#aufgabe-43-neu-aufbauen-oder-nachführen) | Zwei Arten, eine Dimension zu laden, vergleichen | 10 Minuten | 3 Sprint 2b: Dimensionen |
| 4.4 | [Review 2, Assertions gegenseitig prüfen](sprint-2b_dimensionen.md#aufgabe-44-review-2-assertions-gegenseitig-prüfen) | Die Dimension eines anderen Teams mit Assertions prüfen | 20 Minuten | 3 Sprint 2b: Dimensionen |
| | [Reflexion 2: Laden und Historie](reflexion-2_laden-und-historie.md) | Fünf Aussagen zu Laden und Historie beurteilen | 10 Minuten, danach 5 Minuten im Plenum | 3 nach Stream und Batch |
| 5.1 | [Fact Table laden](sprint-3_fact-tables.md#aufgabe-51-fact-table-laden) | Die eigene Fact Table an die passende Version der Dimensionen binden | 40 Minuten | 4 Sprint 3: Fact Tables |
| 5.2 | [Zwei Ladeläufe, zwei Ergebnisse](sprint-3_fact-tables.md#aufgabe-52-zwei-ladeläufe-zwei-ergebnisse) | Entscheiden, welcher Ladelauf Late Events aufnimmt | 10 Minuten | 4 Sprint 3: Fact Tables |
| 5.3 | [Bestand über die Zeit](sprint-3_fact-tables.md#aufgabe-53-bestand-über-die-zeit) | Der Geschäftsleitung die richtigen Zahlen zum Bestand nennen | 5 Minuten | 4 Sprint 3: Fact Tables |
| 5.4 | [Review 3, Abweichungen eingrenzen](sprint-3_fact-tables.md#aufgabe-54-review-3-abweichungen-eingrenzen) | Fünf gemeldete Abweichungen ihrer Ursache zuordnen | 20 Minuten | 4 Sprint 3: Fact Tables |
| 6.1 | [Umsatz je Ansicht](sprint-4_galaxy-schema.md#aufgabe-61-umsatz-je-ansicht) | Die Frage der Leitung E-Commerce mit einer Query beantworten | 15 Minuten | 4 Sprint 4: Galaxy Schema |
| 6.2 | [Zwei Queries, zwei Summen](sprint-4_galaxy-schema.md#aufgabe-62-zwei-queries-zwei-summen) | Einen Fan-out zwischen zwei Fact Tables erkennen | 5 Minuten | 4 Sprint 4: Galaxy Schema |
| 6.3 | [Darf das Ergebnis weitergegeben werden?](sprint-4_galaxy-schema.md#aufgabe-63-darf-das-ergebnis-weitergegeben-werden) | Entscheiden, ob die Auswertung an eine Agentur gehen darf | 10 Minuten | 4 Sprint 4: Galaxy Schema |
| 6.4 | [Zusatz, Auswertung mit Python](sprint-4_galaxy-schema.md#aufgabe-64-zusatz-auswertung-mit-python) | Aus dem Ergebnis ein Diagramm zeichnen | 15 Minuten | 4 Sprint 4: Galaxy Schema |
| | [Reflexion 3: Betrieb in drei Sätzen](reflexion-3_betrieb-in-drei-saetzen.md) | Vier Störungsmeldungen aus dem Betrieb erklären | 10 Minuten, danach 5 Minuten im Plenum | 4 vor der Übergabe |
| 7.1 | [Das Governance-Gate](uebergabe-und-rueckschau.md#aufgabe-71-das-governance-gate) | Prüfen, ob jedes Objekt die fünf Angaben trägt | 5 Minuten | 4 Übergabe und Rückschau |
| 7.2 | [Übergabe an Tag 15](uebergabe-und-rueckschau.md#aufgabe-72-übergabe-an-tag-15) | Das Übergabe-README des Teams schreiben | 5 Minuten | 4 Übergabe und Rückschau |
| 7.3 | [Rückschau](uebergabe-und-rueckschau.md#aufgabe-73-rückschau) | Festhalten, was der Tag für den Betrieb lehrt | 10 Minuten, danach 5 Minuten im Plenum | 4 Übergabe und Rückschau |

Teil 1: Auftrag und Abstimmung, Teil 2: Laden und Bereinigen, Teil 3:
Dimensionen, Stream und Batch, Teil 4: Facts, Galaxy Schema und Übergabe.
Die Aufgaben 2.1, 3.1, 4.1 und 5.1 löst jedes Team in seiner
eigenen Datei (`team-a` bis `team-d`), die übrigen Aufgaben bearbeiten alle
Teams. Im Sprint arbeiten die drei Rollen parallel: Während eine Person das
Gerüst ausführt, lösen die beiden anderen die Kurzaufgaben. Fehlt zu Beginn
eines Sprints ein Objekt, das ein anderes Team liefert, stellt die
Kursleitung es mit der Lösungsdatei dieses Teams her; kein Team wartet auf
ein anderes. Die drei Reflexionen sind kurze Unterbrüche zwischen den Sprints.
Sie prüfen, ob das Bild der Plattform stimmt, und werden im Plenum besprochen.
Zusammen brauchen sie 45 Minuten, und der Zeitplan hat dafür keinen Puffer.
Welche stattfinden und wann, legt die Kursleitung fest.

> [!TIP]
> Tipps und Lösungen liegen unter
> [`Lösungen/tag08_datenplattform/`](../Lösungen/tag08_datenplattform/README.md),
> je Aufgabe eine Datei mit demselben Namen; wie die Hilfen gestuft sind, steht
> im [Haupt-README](../README.md#arbeiten-mit-lösungen).

## Plattform

Jedes Team führt seine Quellen durch alle Layers. Das Plattform-Team
(Kursleitung) stellt die Landing Zone sowie `dim_datum` und `dim_kanal`
bereit.

```mermaid
flowchart LR
    A["Team A<br/>Shop-Backend, CRM"] --> LZ
    B["Team B<br/>Web-Tracking, PIM"] --> LZ
    C["Team C<br/>Lagerverwaltung"] --> LZ
    D["Team D<br/>Retourenportal"] --> LZ
    LZ["Landing Zone<br/>Dateien wie geliefert"] --> RAW["Raw Layer<br/>Sprint 1"]
    RAW --> CORE["Core Layer<br/>Sprint 2a"]
    CORE --> MART["Mart<br/>Dimensionen: Sprint 2b<br/>Fact Tables: Sprint 3"]
    MART --> AN["Analyse<br/>Sprint 4"]
```

| Ordner | Inhalt | Wer |
|---|---|---|
| `sql/00_setup/` | Plattform einrichten, Nachlieferungen, Wiederherstellung, Prüfung | Plattform-Team |
| `sql/10_raw/` | Raw Layer je Team, Sprint 1 | Teams A bis D |
| `sql/20_core/` | Core Layer je Team, Sprint 2a | Teams A bis D |
| `sql/30_mart/` | Dimensionen (Sprint 2b) und Fact Tables (Sprint 3) | Teams A bis D |
| `sql/40_qualitaet/` | Assertions und Governance-Gate | alle |
| `sql/50_analyse/` | prozessübergreifende Auswertung, Sprint 4 | alle |

## Vorlagen

| Vorlage | Wofür |
|---|---|
| [bus-matrix_vorlage.md](vorlagen/bus-matrix_vorlage.md) | Prozesse, Grain und Dimensionen auf einer Seite |
| [data-contract_vorlage.md](vorlagen/data-contract_vorlage.md) | Data Contract je Dimension: Keys, Historisierung, Zusagen, Version |
| [review-checkliste_vorlage.md](vorlagen/review-checkliste_vorlage.md) | Definition of Done und Prüfpunkte je Sprint |
| [uebergabe_vorlage.md](vorlagen/uebergabe_vorlage.md) | README je Team für die Übergabe an Tag 15 |

## Vorbereitung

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

3. **Setup prüfen.** [sql/00_setup/99_setup_pruefung.sql](sql/00_setup/99_setup_pruefung.sql)
   ausführen. Erwartet sind vier Zeilen mit `ok`.
4. **Dateien öffnen.** In Snowsight einen Workspace aus dem Kursrepository
   anlegen: «Projects», «Workspaces», «From Git repository», Repository URL
   `https://github.com/syX113/HWZ-CAS-ADA-Resources`, API Integration
   `GITHUB_INTEGRATION`, «Public repository». Die Dateien dieses Ordners liegen
   dort unter `tag08_datenplattform/`; öffnen Sie die Datei des eigenen Teams.
   Die Datei ist das Ergebnis, nicht das Worksheet: Was nur in einem
   Worksheet steht, kann am Ende niemand wiederherstellen.

Die Datenbank `CAS_ADA` mit Landing Zone, Schemas, Rollen und den Dimensionen
`dim_datum` und `dim_kanal` richtet das Plattform-Team vor dem Kurstag ein
([sql/00_setup](sql/00_setup/00_setup_plattform.sql)). Ohne Snowflake lässt
sich die ganze Lösung lokal mit DuckDB nachrechnen:

```bash
.venv/bin/python "Lösungen/tag08_datenplattform/pruefung_duckdb.py"
```
