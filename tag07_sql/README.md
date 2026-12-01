# Tag 7 · SQL Basics für Analysten

Übungen als SQL-Dateien in Snowflake-Syntax. Jede Datei beginnt mit Situation, Frage und Abgabe; danach folgen die Schritte mit vorgegebenen Abfragen. `???` markiert eine Lücke, `...` eine Stelle für Ihre Notiz. Lösungen mit gestuften Tipps liegen in [`Lösungen/tag07_sql/`](../Lösungen/tag07_sql/).

Die Daten sind der Kursstand des Geschäftsjahres 2025 in den Rohtabellen `SHOP.RAW`, `CRM.RAW`, `PIM.RAW`, `LAGER.RAW` und `RETOURE.RAW`. Eigene Tabellen entstehen in der Datenbank `ARBEIT`: die bereinigte Kernschicht in `ARBEIT.CORE`, das Star Schema in `ARBEIT.MART`.

## Start in Snowflake

Voraussetzung: Einmal vor dem Kurstag `Snowflake Setup/setup.sql` im eigenen Konto ausführen, Anleitung in [`Snowflake Setup/README.md`](../Snowflake%20Setup/README.md). Das Skript legt das Warehouse CAS_WH, die Rohdatenbanken, die leere Datenbank `ARBEIT` und die Verbindung `WERKSTATT.GIT.KURSREPOSITORY` an.

1. Im Snowsight mit dem eigenen Konto anmelden. Rolle ACCOUNTADMIN und Warehouse CAS_WH wählen, falls sie nicht voreingestellt sind.
2. Einen Workspace aus dem Kursrepository anlegen: «Projects», «Workspaces», «From Git repository». Repository URL `https://github.com/syX113/hzw-ada-data-setup`, API Integration `GITHUB_INTEGRATION`, Option «Public repository». Der Workspace braucht dafür kein Git-Repository-Objekt. Die Dateien dieses Ordners liegen dort unter `tag07_sql/`.
3. Die Kernschicht anlegen, einmal zu Beginn des Tages. `FETCH` holt den neuesten Stand in das Git-Repository-Objekt, aus dem `EXECUTE IMMEDIATE FROM` die Datei liest:

   ```sql
   ALTER GIT REPOSITORY WERKSTATT.GIT.KURSREPOSITORY FETCH;
   EXECUTE IMMEDIATE FROM @WERKSTATT.GIT.KURSREPOSITORY/branches/main/tag07_sql/vorbereitung-1_kernschicht.sql;
   ```

4. Vor Übung 4 die Dimensionen anlegen:

   ```sql
   EXECUTE IMMEDIATE FROM @WERKSTATT.GIT.KURSREPOSITORY/branches/main/tag07_sql/vorbereitung-2_dimensionen.sql;
   ```

   Beide Skripte lassen sich wiederholen; jeder Lauf baut die Tabellen neu. Die letzte Abfrage jedes Skripts zählt die Zeilen, die erwarteten Werte stehen im Kommentar darunter.
5. In den Aufgabendateien jede Anweisung einzeln ausführen: Cursor in die Anweisung setzen, dann Ctrl+Enter (Mac: Cmd+Return). Dateien mit `???` brechen an der Lücke ab, bis sie gefüllt ist.

Eigene Änderungen bleiben im Workspace. Das Kursrepository selbst ändert sich dadurch nicht.

## Lokal ohne Snowflake

`local_duckdb.py` lädt die Dateien aus `daten/` in DuckDB, unter denselben Namen wie in Snowflake (`SHOP.RAW.BESTELLUNG` und so weiter), und führt danach die beiden Vorbereitungsskripte aus. Voraussetzung ist die Python-Umgebung aus Tag 5 (`uv sync`).

```bash
uv run python tag07_sql/local_duckdb.py load
uv run python tag07_sql/local_duckdb.py run tag07_sql/uebung-1_wie-viele-kunden.sql
uv run python tag07_sql/local_duckdb.py query "SELECT COUNT(*) FROM SHOP.RAW.BESTELLUNG"
uv run python tag07_sql/local_duckdb.py shell
```

`run` führt alle Anweisungen einer Datei aus, zeigt jedes Ergebnis und meldet Fehler, ohne abzubrechen. Die Datenbankdateien liegen in `ausgabe/tag07_duckdb/` und werden nicht versioniert. Das Skript übersetzt die wenigen Snowflake-Ausdrücke, die DuckDB nicht kennt, und überspringt Anweisungen, die es nur in Snowflake gibt.

## Aufgaben

| Block | Aufgabe | Format | Richtzeit | Daten | Datei |
|---|---|---|---|---|---|
| Übung 1, vor dem Mittag | Wie viele Kunden haben wir? | Grain bestimmen | 8 min | CRM.RAW.KUNDE | [uebung-1_wie-viele-kunden.sql](uebung-1_wie-viele-kunden.sql) |
| Übung 1 | Ohne Stornierungen | Vorhersage | 7 min | SHOP.RAW, ARBEIT.CORE | [uebung-1_ohne-stornierungen.sql](uebung-1_ohne-stornierungen.sql) |
| Übung 1 | Bestellte Artikel | Zeilenbilanz, Fehlersuche | 8 min | SHOP.RAW | [uebung-1_bestellte-artikel.sql](uebung-1_bestellte-artikel.sql) |
| Übung 1 | Die drei stärksten Kategorien je Monat | Zeilen ordnen, Vorhersage | 7 min | ARBEIT.CORE | [uebung-1_reihenfolge-der-auswertung.sql](uebung-1_reihenfolge-der-auswertung.sql) |
| Übung 2, Ende Vormittag | Generiertes SQL prüfen | Code lesen, Fehlersuche | 9 min | SHOP.RAW, CRM.RAW, ARBEIT.CORE | [uebung-2_generiertes-sql-pruefen.sql](uebung-2_generiertes-sql-pruefen.sql) |
| Übung 2 | Nie oder nicht | Zwei Lösungen vergleichen | 6 min | SHOP.RAW, RETOURE.RAW | [uebung-2_nie-oder-nicht.sql](uebung-2_nie-oder-nicht.sql) |
| Übung 3, Modellieren | Grain der Fact Table | Modellentwurf mit Entscheidung | 8 min | ARBEIT.CORE | [uebung-3_grain-der-fact-table.sql](uebung-3_grain-der-fact-table.sql) |
| Übung 3 | Lagerbestand plausibilisieren | Zahl plausibilisieren | 7 min | LAGER.RAW | [uebung-3_lagerbestand.sql](uebung-3_lagerbestand.sql) |
| Übung 4, Historisieren | Die Kundendimension nachvollziehen | Code lesen, Vorhersage, Prüfung | 13 min | ARBEIT.CORE, ARBEIT.MART | [uebung-4_dim-kunde-nachvollziehen.sql](uebung-4_dim-kunde-nachvollziehen.sql) |
| Übung 4 | Die Fact Table laden | Lücken ergänzen, Bilanz | 20 min | ARBEIT.CORE, ARBEIT.MART | [uebung-4_fact-table-laden.sql](uebung-4_fact-table-laden.sql) |
| Übung 4 | Mehr Zeilen als Positionen | Fehlersuche | 10 min | ARBEIT.CORE, ARBEIT.MART | [uebung-4_wechseltag.sql](uebung-4_wechseltag.sql) |
| Übung 5, Kosten | Zwei Fassungen, ein Ergebnis | Zwei Lösungen vergleichen | 10 min | ARBEIT.MART | [uebung-5_zwei-fassungen.sql](uebung-5_zwei-fassungen.sql) |

Übung 1 folgt auf das Kapitel «Abfragen formulieren» (30 Minuten), Übung 2 auf «Abfragen absichern» (15 Minuten). Übung 3 gehört zum Kapitel «Modellieren» (15 Minuten). Übung 4 schliesst das Kapitel zur Historisierung ab (43 Minuten Bearbeitung, 12 Minuten Besprechung), Übung 5 das Thema Kosten (10 Minuten).

Jede Aufgabe ist einzeln lösbar. «Die Fact Table laden» erzeugt `ARBEIT.MART.FAKT_BESTELLUNG`; «Zwei Fassungen, ein Ergebnis» legt die Tabelle selbst an, falls sie fehlt.

## Vorbereitungsskripte

| Datei | Inhalt | Kontrollwerte |
|---|---|---|
| [vorbereitung-1_kernschicht.sql](vorbereitung-1_kernschicht.sql) | ARBEIT.CORE: BESTELLUNG, BESTELLPOSITION, KUNDE_ABZUG, KUNDE, ARTIKEL, PREISHISTORIE; Dezimalkomma, Dubletten und 'nan' als Ort bereinigt | 58'110 · 84'310 · 262'764 · 94'043 · 29'120 · 49'429 Zeilen |
| [vorbereitung-2_dimensionen.sql](vorbereitung-2_dimensionen.sql) | ARBEIT.MART: DIM_DATUM mit Feiertagen, DIM_KUNDE (Type 2 auf segment), DIM_ARTIKEL (Type 2 auf listenpreis), je mit Platzhalter -1 | DIM_DATUM 365 · DIM_KUNDE 116'683 Sätze, 94'044 aktuell · DIM_ARTIKEL 49'430 Sätze, 29'121 aktuell |

## Snowflake und DuckDB

| Thema | Snowflake | DuckDB lokal |
|---|---|---|
| Query Profile, Ergebnis-Cache, Warehouse | vorhanden | fehlt; `EXPLAIN` vor einer Abfrage zeigt den Plan |
| `GENERATOR`, `SEQ4`, `NEXTVAL`, Pfade wie `satz:date::DATE` | Snowflake-Syntax | übersetzt `local_duckdb.py` vor dem Ausführen |
| `COUNT_IF` | 0 für eine Gruppe ohne Treffer | NULL, wenn alle Bedingungen der Gruppe NULL sind; die Aufgaben zählen deshalb mit `SUM(CASE WHEN ... THEN 1 ELSE 0 END)` |
| Durchschnitt von Beträgen | `AVG` liefert eine Dezimalzahl, `ROUND(..., 2)` zeigt 60.30 | `AVG` liefert eine Gleitkommazahl, angezeigt als 60.3 |
| Surrogate Keys aus einer Sequenz | Lücken möglich | andere Werte und Lücken; Kontrollwerte zählen Sätze, nicht Schlüsselwerte |
| Fehlermeldungen | eigener Wortlaut | anderer Wortlaut, gleiche Ursache |

Ein Alias aus der Spaltenliste in WHERE (Aufgabe «Die drei stärksten Kategorien je Monat», Fassung 1) funktioniert in beiden Systemen, in PostgreSQL und SQL Server nicht.

## Störungen

| Meldung | Ursache und Behebung |
|---|---|
| `ALTER GIT REPOSITORY` oder `EXECUTE IMMEDIATE FROM` findet `WERKSTATT.GIT.KURSREPOSITORY` nicht | `Snowflake Setup/setup.sql` ist im eigenen Konto noch nicht gelaufen. Einmal ausführen, Anleitung in `Snowflake Setup/README.md`. |
| `Object 'ARBEIT.CORE.BESTELLUNG' does not exist or not authorized` | Vorbereitung 1 fehlt. Schritt 3 unter «Start in Snowflake» ausführen. |
| `Object 'ARBEIT.MART.DIM_KUNDE' does not exist or not authorized` | Vorbereitung 2 fehlt. Schritt 4 ausführen. |
| Fehler bei `???` | Eine Lücke ist noch offen. |
| Query Profile ohne TableScan | Das Ergebnis kam aus dem Cache. `ALTER SESSION SET USE_CACHED_RESULT = FALSE;` ausführen und die Abfrage wiederholen. |
| `uv: command not found` | Terminal neu öffnen oder uv installieren, danach `uv sync` im Hauptordner. |
