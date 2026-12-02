# Tag 7: SQL Basics für Analysten

Übungen zum Kurstag als SQL-Dateien in Snowflake-Syntax. Aus den Raw-Tabellen des
Datenbestands 2025 entsteht im Lauf des Tages ein geprüftes, historisiertes Star Schema in
der Datenbank `ARBEIT`: der bereinigte Core Layer in `ARBEIT.CORE`, Dimensionen und Fact
Table in `ARBEIT.MART`. In den Dateien markiert `???` eine Lücke und `...` eine Stelle
für Ihre Notiz.

## Ablauf

| Nr. | Aufgabe | Worum es geht | Zeit | nach Teil |
|---:|---|---|---|---|
| 1 | Übung 1: [Wie viele Kunden haben wir?](uebung-1_wie-viele-kunden.sql) | Klären, welche von drei Kundenzahlen die Frage des Marketings beantwortet | 8 Minuten | 1 Queries formulieren |
| 2 | Übung 1: [Ohne Stornierungen](uebung-1_ohne-stornierungen.sql) | Den Filter für nicht stornierte Bestellungen wählen, wenn der Status fehlt | 7 Minuten | 1 Queries formulieren |
| 3 | Übung 1: [Bestellte Artikel](uebung-1_bestellte-artikel.sql) | Herausfinden, warum eine Summe nach dem Join zu gross ist | 8 Minuten | 1 Queries formulieren |
| 4 | Übung 1: [Die drei stärksten Kategorien je Monat](uebung-1_reihenfolge-der-auswertung.sql) | Die Reihenfolge der Auswertung bestimmen und vier Versuche beurteilen | 7 Minuten | 1 Queries formulieren |
| 5 | Kurzübung: [Sechs Aussagen zu NULL](uebung-2_aussagen-zu-null.sql) | Faustregeln für Code Reviews am Datenbestand prüfen | 10 Minuten, danach 5 Minuten im Plenum | 2 Queries absichern |
| 6 | Übung 2: [Generiertes SQL prüfen](uebung-2_generiertes-sql-pruefen.sql) | Die Query eines KI-Assistenten prüfen, bevor die Zahl auf eine Folie kommt | 9 Minuten | 2 Queries absichern |
| 7 | Übung 2: [Nie oder nicht](uebung-2_nie-oder-nicht.sql) | Zwei Zählungen für eine Treueaktion vergleichen | 6 Minuten | 2 Queries absichern |
| 8 | Übung 3: [Grain der Fact Table](uebung-3_grain-der-fact-table.sql) | Den Grain für die Fact Table wählen und mit Zählungen prüfen | 8 Minuten | 3 Modellieren |
| 9 | Übung 3: [Lagerbestand plausibilisieren](uebung-3_lagerbestand.sql) | Erklären, warum eine Kachel im Dashboard zu hoch ist | 7 Minuten | 3 Modellieren |
| 10 | Kurzübung: [Retourenquote je Monat](uebung-3_retourenquote.sql) | FAKT_RETOURE so entwerfen, dass zwei Abteilungen damit arbeiten können | 15 Minuten, danach 10 Minuten im Plenum | 3 Modellieren |
| 11 | Übung 4: [Die Kundendimension nachvollziehen](uebung-4_dim-kunde-nachvollziehen.sql) | DIM_KUNDE im Review nachrechnen und prüfen | 13 Minuten | 4 Historisieren, Kosten & Übergabe |
| 12 | Übung 4: [Die Fact Table laden](uebung-4_fact-table-laden.sql) | FAKT_BESTELLUNG laden und auf den Rappen abstimmen | 20 Minuten | 4 Historisieren, Kosten & Übergabe |
| 13 | Übung 4: [Mehr Zeilen als Positionen](uebung-4_wechseltag.sql) | Einen Alarm der nächtlichen Kontrolle aufklären | 10 Minuten | 4 Historisieren, Kosten & Übergabe |
| 14 | Übung 5: [Zwei Fassungen, ein Ergebnis](uebung-5_zwei-fassungen.sql) | Entscheiden, welche Fassung jede Nacht laufen soll | 6 Minuten, danach 4 Minuten im Plenum | 4 Historisieren, Kosten & Übergabe |
| 15 | Kurzübung: [Ein abgeschlossenes Quartal](uebung-5_abgeschlossenes-quartal.sql) | Erklären, warum sich ein abgeschlossener Bericht ändert, und zwei Berichte richtig bauen | 15 Minuten, danach 10 Minuten im Plenum | 4 Historisieren, Kosten & Übergabe |

In Übung 1, 3 und 4 arbeiten Sie zuerst allein und vergleichen dann zu zweit, ebenso in
der Kurzübung «Sechs Aussagen zu NULL». Übung 2, Übung 5 und die Kurzübung «Ein
abgeschlossenes Quartal» lösen Sie zu zweit, «Retourenquote je Monat» in Gruppen zu dritt.

Übung 1 dauert 30 Minuten, Übung 2 und Übung 3 je 15 Minuten, danach folgen jeweils
5 Minuten im Plenum. Übung 4 dauert 43 Minuten, danach 12 Minuten im Plenum; Übung 5
dauert 6 Minuten, danach 4 Minuten im Plenum. Jede Aufgabe ist einzeln lösbar. «Die Fact
Table laden» erzeugt `ARBEIT.MART.FAKT_BESTELLUNG`; «Zwei Fassungen, ein Ergebnis» legt
die Tabelle selbst an, falls sie fehlt.

Die drei Kurzübungen prüfen das Verständnis, nicht die Syntax, und enden mit einer
Besprechung im Plenum; die Leitfragen stehen am Ende der Lösung. Bei «Retourenquote je
Monat» und «Ein abgeschlossenes Quartal» ist mehr als eine Antwort vertretbar.
«Retourenquote je Monat» gehört zum Zeitplan von Teil 3 (25 Minuten einschliesslich
Plenum). Die beiden anderen sind im Zeitplan nicht enthalten: Zusammen brauchen sie 40
Minuten einschliesslich Plenum (15 und 25). Die Kursleitung entscheidet, ob sie eine davon
einsetzt.

Das Diagramm zeigt, wo die Tabellen des Tages entstehen. Übung 1 bis 3 lesen auch aus dem
Raw Layer, weil manche Fehler nur dort sichtbar sind, etwa die Dubletten im CRM. Übung 4
und 5 arbeiten im Mart, also in `ARBEIT.MART`.

```mermaid
flowchart LR
    R["Raw Layer<br/>SHOP, CRM, PIM, LAGER, RETOURE"] -->|"Vorbereitung 1"| C["Core Layer<br/>ARBEIT.CORE"]
    C -->|"Vorbereitung 2"| D["Mart: Dimensionen<br/>DIM_DATUM, DIM_KUNDE, DIM_ARTIKEL"]
    C -->|"Übung 4"| F["Mart: Fact Table<br/>FAKT_BESTELLUNG"]
    D --> F
```

## Vorbereitung

> [!IMPORTANT]
> Vor dem Kurstag einmal `Snowflake Setup/setup.sql` im eigenen Konto ausführen, Anleitung
> in [Snowflake Setup/README.md](../Snowflake%20Setup/README.md). Das Skript legt das
> Warehouse `CAS_WH`, die Raw-Datenbanken, die leere Datenbank `ARBEIT` und die Verbindung
> `WERKSTATT.GIT.KURSREPOSITORY` an.

### In Snowflake

1. In Snowsight mit dem eigenen Konto anmelden. Rolle `ACCOUNTADMIN` und Warehouse
   `CAS_WH` wählen, falls sie nicht voreingestellt sind.
2. Einen Workspace aus dem Kursrepository anlegen: «Projects», «Workspaces», «From Git
   repository». Repository URL `https://github.com/syX113/HWZ-CAS-ADA-Resources`, API
   Integration `GITHUB_INTEGRATION`, Option «Public repository». Der Workspace braucht
   dafür kein Git-Repository-Objekt. Die Dateien dieses Ordners liegen dort unter
   `tag07_sql/`.
3. Zu Beginn des Tages den Core Layer anlegen. `FETCH` holt den neuesten Stand in das
   Git-Repository-Objekt, aus dem `EXECUTE IMMEDIATE FROM` die Datei liest:

   ```sql
   ALTER GIT REPOSITORY WERKSTATT.GIT.KURSREPOSITORY FETCH;
   EXECUTE IMMEDIATE FROM @WERKSTATT.GIT.KURSREPOSITORY/branches/main/tag07_sql/vorbereitung-1_core-layer.sql;
   ```

4. Vor Übung 4 die Dimensionen anlegen:

   ```sql
   EXECUTE IMMEDIATE FROM @WERKSTATT.GIT.KURSREPOSITORY/branches/main/tag07_sql/vorbereitung-2_dimensionen.sql;
   ```

5. In den Aufgabendateien jedes Statement einzeln ausführen: Cursor in das Statement
   setzen, dann Ctrl+Enter (Mac: Cmd+Return). Dateien mit `???` brechen an der Lücke ab,
   bis sie gefüllt ist.

Eigene Änderungen bleiben im Workspace. Das Kursrepository selbst ändert sich dadurch
nicht.

### Vorbereitungsskripte

[vorbereitung-1_core-layer.sql](vorbereitung-1_core-layer.sql) legt den Core Layer an und
bereinigt dabei Dezimalkomma, Dubletten und den Ort «nan».
[vorbereitung-2_dimensionen.sql](vorbereitung-2_dimensionen.sql) legt `DIM_DATUM` mit den
Feiertagen an, `DIM_KUNDE` mit Type 2 auf `segment` und `DIM_ARTIKEL` mit Type 2 auf
`listenpreis`. Beide Skripte lassen sich wiederholen; jeder Lauf baut die Tabellen neu. Die
letzte Query jedes Skripts zählt die Zeilen:

| Tabelle | Zeilen | angelegt von |
|---|---:|---|
| `ARBEIT.CORE.BESTELLUNG` | 58'110 | Vorbereitung 1 |
| `ARBEIT.CORE.BESTELLPOSITION` | 84'310 | Vorbereitung 1 |
| `ARBEIT.CORE.KUNDE_ABZUG` | 262'764 | Vorbereitung 1 |
| `ARBEIT.CORE.KUNDE` | 94'043 | Vorbereitung 1 |
| `ARBEIT.CORE.ARTIKEL` | 29'120 | Vorbereitung 1 |
| `ARBEIT.CORE.PREISHISTORIE` | 49'429 | Vorbereitung 1 |
| `ARBEIT.MART.DIM_DATUM` | 365 | Vorbereitung 2 |
| `ARBEIT.MART.DIM_KUNDE` | 116'683 | Vorbereitung 2 |
| `ARBEIT.MART.DIM_ARTIKEL` | 49'430 | Vorbereitung 2 |
| `ARBEIT.MART.FAKT_BESTELLUNG` | 71'633 | Übung 4 |

`DIM_KUNDE` und `DIM_ARTIKEL` zählen den Unknown Member -1 mit; aktuell sind davon 94'044
und 29'121 Zeilen.

### Lokal ohne Snowflake

`local_duckdb.py` lädt die Dateien aus `daten/` in DuckDB, unter denselben Namen wie in
Snowflake (`SHOP.RAW.BESTELLUNG` und so weiter), und führt danach die beiden
Vorbereitungsskripte aus. Voraussetzung ist das Virtual Environment aus Tag 5, siehe
[Einrichten für die Tage 5 und 6](../README.md#einrichten-für-die-tage-5-und-6).

```bash
uv run python tag07_sql/local_duckdb.py load
uv run python tag07_sql/local_duckdb.py run tag07_sql/uebung-1_wie-viele-kunden.sql
uv run python tag07_sql/local_duckdb.py query "SELECT COUNT(*) FROM SHOP.RAW.BESTELLUNG"
uv run python tag07_sql/local_duckdb.py shell
```

`run` führt alle Statements einer Datei aus, zeigt jedes Ergebnis und meldet Fehler, ohne
abzubrechen. Die Datenbankdateien liegen in `ausgabe/tag07_duckdb/` und werden nicht
versioniert. Das Skript übersetzt die wenigen Snowflake-Konstrukte, die DuckDB nicht
kennt, und überspringt Statements, die es nur in Snowflake gibt. Einige Unterschiede
bleiben:

| Thema | Snowflake | DuckDB lokal |
|---|---|---|
| Query Profile, Result Cache, Warehouse | vorhanden | fehlt; `EXPLAIN` vor einer Query zeigt den Plan |
| `GENERATOR`, `SEQ4`, `NEXTVAL`, Pfade wie `satz:date::DATE` | Snowflake-Syntax | übersetzt `local_duckdb.py` vor dem Ausführen |
| `COUNT_IF` für eine Gruppe ohne Treffer | 0 | NULL, wenn alle Bedingungen der Gruppe NULL sind |
| `AVG` von Beträgen | Dezimalzahl, `ROUND(..., 2)` zeigt 60.30 | Float, angezeigt als 60.3 |
| Surrogate Keys aus einer Sequence | Lücken möglich | andere Werte und Lücken |
| Fehlermeldungen | eigener Wortlaut | anderer Wortlaut, gleiche Ursache |

Die Aufgaben zählen deshalb mit `SUM(CASE WHEN ... THEN 1 ELSE 0 END)` statt mit
`COUNT_IF`, und die Kontrollwerte zählen Zeilen, nicht Key-Werte. Ein Alias aus der
Spaltenliste in WHERE (Aufgabe «Die drei stärksten Kategorien je Monat», Fassung 2)
funktioniert in beiden Systemen, in PostgreSQL und SQL Server nicht.

## Datenmodell

Die beiden Diagramme zeigen die Tabellen des Tages mit den Spalten, über die sie
verbunden werden; an jeder Linie steht die Join-Spalte. Die Kardinalitäten zeigen den
Datenbestand, nicht den Idealfall: 141 Positionen haben keine passende Bestellung,
8 Bestellungen keine Position, und 1'495 Bestellungen gehören zu Kunden, die im CRM
fehlen. Ein INNER JOIN lässt solche Zeilen ohne Meldung weg.

### Core Layer und Retouren

```mermaid
erDiagram
    KUNDE |o--o{ BESTELLUNG : "kunde_id"
    BESTELLUNG |o--o{ BESTELLPOSITION : "bestell_id"
    ARTIKEL ||--o{ BESTELLPOSITION : "artikel_id"
    ARTIKEL ||--|{ PREISHISTORIE : "artikel_id"
    KUNDE ||--|{ KUNDE_ABZUG : "kunde_id"
    BESTELLUNG |o--o{ RETOURE : "bestell_id"
    BESTELLUNG {
        varchar bestell_id PK
        varchar kunde_id FK
        date bestelltag
        varchar status
        varchar kanal
    }
    BESTELLPOSITION {
        varchar bestell_id PK, FK
        number position_nr PK
        varchar artikel_id FK
        number menge
        number umsatz
    }
    KUNDE {
        varchar kunde_id PK
        varchar segment
        varchar ort
        date erfasst_am
    }
    KUNDE_ABZUG {
        date abzug_am PK
        varchar kunde_id PK, FK
        varchar segment
    }
    ARTIKEL {
        varchar artikel_id PK
        varchar kategorie
        number listenpreis
    }
    PREISHISTORIE {
        varchar artikel_id PK, FK
        date gueltig_ab PK
        number listenpreis
    }
    RETOURE {
        varchar retoure_id PK
        varchar bestell_id FK
        varchar kunde_id
        date retourdatum
        number retourwert
    }
```

`BESTELLPOSITION` hat einen Composite Key aus `bestell_id` und `position_nr`.
`KUNDE_ABZUG` hat eine Zeile je Abzug und Kunde, aus den drei CRM-Abzügen vom 15.3.,
15.7. und 15.11.2025; `KUNDE` hält den neuesten Stand je Kunde. `RETOURE` liegt nur im
Raw Layer als `RETOURE.RAW.RETOURE` und kennt keine `position_nr`.

### Star Schema

```mermaid
erDiagram
    DIM_DATUM ||--o{ FAKT_BESTELLUNG : "datum_sid"
    DIM_KUNDE ||--o{ FAKT_BESTELLUNG : "kunde_sid"
    DIM_ARTIKEL ||--o{ FAKT_BESTELLUNG : "artikel_sid"
    FAKT_BESTELLUNG {
        number datum_sid FK
        number kunde_sid FK
        number artikel_sid FK
        varchar bestell_id PK "Degenerate Dimension"
        number position_nr PK
        varchar kanal
        number menge
        number umsatz
    }
    DIM_DATUM {
        number datum_sid PK "20250301 für den 1.3.2025"
        date datum
        number jahr
        number monat
        boolean ist_feiertag_ch
    }
    DIM_KUNDE {
        number kunde_sid PK "Surrogate Key, -1 Unknown Member"
        varchar kunde_id "Business Key"
        varchar segment
        date gueltig_ab
        date gueltig_bis
        boolean ist_aktuell
    }
    DIM_ARTIKEL {
        number artikel_sid PK "Surrogate Key, -1 Unknown Member"
        varchar artikel_id "Business Key"
        varchar kategorie
        number listenpreis
        date gueltig_ab
        date gueltig_bis
        boolean ist_aktuell
    }
```

Jede Zeile der Fact Table hat genau eine Zeile je Dimension; Bestellungen, deren Kunde im
CRM fehlt, zeigen auf den Unknown Member -1. In `DIM_KUNDE` und `DIM_ARTIKEL` endet eine
Version an dem Tag, an dem die nächste beginnt: `gueltig_bis` ist das `gueltig_ab` der
Nachfolgerin.

## Störungen

| Meldung | Ursache und Behebung |
|---|---|
| `ALTER GIT REPOSITORY` oder `EXECUTE IMMEDIATE FROM` findet `WERKSTATT.GIT.KURSREPOSITORY` nicht | `Snowflake Setup/setup.sql` ist im eigenen Konto noch nicht gelaufen. |
| `Object 'ARBEIT.CORE.BESTELLUNG' does not exist or not authorized` | Vorbereitung 1 fehlt, Schritt 3 unter [In Snowflake](#in-snowflake). |
| `Object 'ARBEIT.MART.DIM_KUNDE' does not exist or not authorized` | Vorbereitung 2 fehlt, Schritt 4 unter [In Snowflake](#in-snowflake). |
| Fehler bei `???` | Eine Lücke ist noch offen. |
| Query Profile ohne TableScan | Das Ergebnis kam aus dem Result Cache. `ALTER SESSION SET USE_CACHED_RESULT = FALSE;` ausführen und die Query wiederholen. |
| `uv: command not found` | Terminal neu öffnen oder uv installieren, danach `uv sync` im Hauptordner. |

## Arbeiten mit den Lösungen

> [!TIP]
> Tipps und Lösungen mit gleichem Dateinamen liegen in
> `Lösungen/tag07_sql/`, dazu je das Lösungs-SQL, etwa
> `uebung-1_wie-viele-kunden_loesung.sql`; jede Aufgabe verlinkt ihre Lösung.
> Wie die Hilfen aufgebaut sind, steht unter
> [Arbeiten mit Lösungen](../README.md#arbeiten-mit-lösungen).

`check_solutions.py` führt alle Lösungen lokal in DuckDB aus, vergleicht die Ergebnisse
mit den Werten in den Lösungen und prüft, dass in den Aufgabendateien nur die
beabsichtigten Stellen scheitern:

```bash
uv run python Lösungen/tag07_sql/check_solutions.py --reload
```

`--reload` lädt die DuckDB-Kopie vorher neu, ohne die Option prüft das Skript die
vorhandene.
