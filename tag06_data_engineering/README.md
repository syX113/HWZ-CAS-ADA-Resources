# Tag 6: Data Engineering mit Python

Übungen zum Kurstag als Jupyter-Notebooks. Alle Aufgaben arbeiten mit dem Kursstand
2025 in `daten/` und lesen die Dateien selbst ein. Jedes Notebook ist für sich lösbar;
wo eine Aufgabe einen Zwischenstand braucht, stellt das Notebook ihn bereit.

## Ablauf

| Nr. | Aufgabe | Format | Richtzeit | nach Teil |
|---:|---|---|---|---|
| 1 | Kurzübung 1: [Grenzfälle zwischen den Layers](kurzuebung-1_grenzfaelle-zwischen-layers.ipynb) | Grenzfälle zuordnen, Abwägung | 12 min, dazu 8 min Plenum | 1 Aufgabe, Pipeline & Layers |
| 2 | Übung 1: [Eine Regel ändert sich rückwirkend](uebung-1_regel-aendert-sich.ipynb) | Fall mit Entscheidung | 14 min | 2 ETL, ELT & Streaming |
| 3 | Übung 1: [Ein Dashboard aus Micro-Batches](uebung-1_dashboard-aus-micro-batches.ipynb) | Vorhersage, Fehlersuche, Entscheidung | 16 min | 2 ETL, ELT & Streaming |
| 4 | Übung 1: [Pfund in Franken](uebung-1_pfund-in-franken.ipynb) | Fehlersuche | 12 min | 2 ETL, ELT & Streaming |
| 5 | Kurzübung 2: [Gegenbeispiele bauen](kurzuebung-2_gegenbeispiele-bauen.ipynb) | Gegenbeispiel bauen | 12 min, dazu 8 min Plenum | 3 Change Detection & Historisierung |
| 6 | Übung 2: [Nachlieferungen laden](uebung-2_nachlieferungen-laden.ipynb) | Vorhersage, Vergleich zweier Vorschläge | 12 min | 4 Schema, Qualität & Übung 2 |
| 7 | Übung 2: [Vollabzug vergleichen](uebung-2_vollabzug-vergleichen.ipynb) | Fehlersuche, Lücke im Gerüst | 8 min | 4 Schema, Qualität & Übung 2 |
| 8 | Übung 2: [Umsatz mit Neukunden](uebung-2_umsatz-mit-neukunden.ipynb) | Reihenfolge prüfen, Fehlersuche, Fall mit Entscheidung | 12 min | 4 Schema, Qualität & Übung 2 |
| 9 | Übung 2: [Neue Statuswerte](uebung-2_neue-statuswerte.ipynb) | Vorhersage, Entscheidung, Lücke im Gerüst | 8 min | 4 Schema, Qualität & Übung 2 |
| 10 | Zusatzaufgabe: [Lagerbestand in Chunks](zusatz_lagerbestand-in-chunks.ipynb) | Zahl plausibilisieren, Fehlersuche, Entscheidung | 15 min, freiwillig | 5 Grosse Datenmengen & Betrieb |
| 11 | Kurzübung 3: [Neu rechnen oder korrigieren](kurzuebung-3_neu-rechnen-oder-korrigieren.ipynb) | Abwägung mit Kipppunkt, Erklärung für die Fachabteilung | 15 min, dazu 8 min Plenum | 5 Grosse Datenmengen & Betrieb |

Übung 1 bearbeiten Dreiergruppen in 42 Minuten, danach folgen 13 Minuten Vergleich im
Plenum; die Vergleichstabelle steht am Ende des Notebooks zum Dashboard. Übung 2
bearbeiten Paare in 40 Minuten, danach folgen 10 Minuten Auflösung. Die Zusatzaufgabe
ist für Paare, die in Übung 2 früher fertig sind, oder zur Nacharbeit. Die drei
Kurzübungen brauchen zusammen rund 63 Minuten, 39 für die Bearbeitung und 24 im Plenum,
und kommen zum Zeitplan des Tages hinzu; welche stattfinden, legt die Kursleitung fest.

Das Diagramm zeigt, an welcher Stelle der Pipeline die Aufgaben ansetzen.

```mermaid
flowchart LR
    Q["Quellen in daten/<br/>Zusatzaufgabe: Lagerbestand in Chunks"] --> R["Raw Layer<br/>Übung 1: ETL, ELT, Stream"]
    R --> C["Core Layer<br/>Kurzübung 1: Grenzfälle<br/>Übung 2, Kurzübung 2"]
    C --> M["Mart<br/>Kurzübung 3: Backfill und Berichte"]
```

## Vorbereitung

Eingerichtet wird wie für Tag 5, siehe
[Einrichten für die Tage 5 und 6](../README.md#einrichten-für-die-tage-5-und-6).
Wo ein Notebook eine Vorhersage verlangt, notieren Sie sie, bevor Sie die nächste Zelle
ausführen. Notebooks, die Dateien schreiben, legen sie im Ordner `ausgabe/` neben dem
Notebook ab; er wird nicht versioniert und darf jederzeit gelöscht werden.

> [!TIP]
> Tipps und Lösungen mit gleichem Dateinamen liegen in
> [Lösungen/tag06_data_engineering/](../Lösungen/tag06_data_engineering/), dazu je ein
> ausgeführtes Lösungs-Notebook. Wie die Hilfen aufgebaut sind, steht unter
> [Arbeiten mit Lösungen](../README.md#arbeiten-mit-lösungen).
