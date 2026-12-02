# Tag 6: Data Engineering mit Python

Die Übungen zu Tag 6 sind Jupyter-Notebooks. Alle arbeiten mit dem Datenbestand 2025 in
`daten/` und lesen die Dateien selbst ein. Jedes Notebook lässt sich für sich lösen;
braucht eine Aufgabe einen Zwischenstand, stellt das Notebook ihn bereit.

## Ablauf

| Nr. | Aufgabe | Worum es geht | Zeit | nach Teil |
|---:|---|---|---|---|
| 1 | Kurzübung 1: [Grenzfälle zwischen den Layers](kurzuebung-1_grenzfaelle-zwischen-layers.ipynb) | Für fünf offene Fälle festlegen, in welchem Layer sie behandelt werden | 12 Minuten, danach 8 Minuten im Plenum | 1 Aufgabe, Pipeline & Layers |
| 2 | Übung 1: [Eine Regel ändert sich rückwirkend](uebung-1_regel-aendert-sich.ipynb) | Prüfen, ob ETL-Job und ELT-Pipeline eine rückwirkende Regeländerung umsetzen können | 14 Minuten | 2 ETL, ELT & Streaming |
| 3 | Übung 1: [Ein Dashboard aus Micro-Batches](uebung-1_dashboard-aus-micro-batches.ipynb) | Die Toleranz für Late Events gegen die Wartezeit im Dashboard abwägen | 16 Minuten | 2 ETL, ELT & Streaming |
| 4 | Übung 1: [Pfund in Franken](uebung-1_pfund-in-franken.ipynb) | Die Umrechnung eines Praktikanten prüfen und korrigieren | 12 Minuten | 2 ETL, ELT & Streaming |
| 5 | Kurzübung 2: [Gegenbeispiele bauen](kurzuebung-2_gegenbeispiele-bauen.ipynb) | Vier Sätze der Betriebsdokumentation mit Gegenbeispielen prüfen | 12 Minuten, danach 8 Minuten im Plenum | 3 Change Detection & Historisierung |
| 6 | Übung 2: [Nachlieferungen laden](uebung-2_nachlieferungen-laden.ipynb) | Einen Ladejob bauen, der nichts verdoppelt und Late Events nachträgt | 12 Minuten | 4 Schema, Qualität & Übung 2 |
| 7 | Übung 2: [Vollabzug vergleichen](uebung-2_vollabzug-vergleichen.ipynb) | Herausfinden, welche Kunden zwischen zwei CRM-Abzügen neu oder geändert sind | 8 Minuten | 4 Schema, Qualität & Übung 2 |
| 8 | Übung 2: [Umsatz mit Neukunden](uebung-2_umsatz-mit-neukunden.ipynb) | Eine Kundenhistorie aufbauen und den Umsatz zum Bestellzeitpunkt rechnen | 12 Minuten | 4 Schema, Qualität & Übung 2 |
| 9 | Übung 2: [Neue Statuswerte](uebung-2_neue-statuswerte.ipynb) | Ein Quality Gate für geänderte Statuswerte einstellen | 8 Minuten | 4 Schema, Qualität & Übung 2 |
| 10 | Zusatzaufgabe: [Lagerbestand in Chunks](zusatz_lagerbestand-in-chunks.ipynb) | Jahresendbestand und Durchschnitt aus Dateien lesen, die nicht ganz in den Arbeitsspeicher passen sollen | 15 Minuten, freiwillig | 5 Grosse Datenmengen & Betrieb |
| 11 | Kurzübung 3: [Neu rechnen oder korrigieren](kurzuebung-3_neu-rechnen-oder-korrigieren.ipynb) | Entscheiden, was nach zwei Fehlern mit Datenbestand und Berichten geschieht | 15 Minuten, danach 8 Minuten im Plenum | 5 Grosse Datenmengen & Betrieb |

Übung 1 bearbeiten Sie in Gruppen zu dritt. Die drei Notebooks brauchen zusammen
42 Minuten, danach vergleichen die Gruppen ihre Ergebnisse 13 Minuten lang im Plenum;
die Vergleichstabelle dafür steht am Ende des Notebooks zum Dashboard. Übung 2
bearbeiten Sie zu zweit, die vier Notebooks in 40 Minuten, danach folgen 10 Minuten
Auflösung. Die Zusatzaufgabe ist für alle, die in Übung 2 früher fertig sind, oder zur
Nacharbeit. Die drei Kurzübungen brauchen zusammen rund 63 Minuten und kommen zum
Zeitplan des Tages hinzu; welche stattfinden, legt die Kursleitung fest.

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
Wo ein Notebook fragt, was Sie erwarten, notieren Sie Ihre Antwort, bevor Sie die
nächste Zelle ausführen. Notebooks, die Dateien schreiben, legen sie im Ordner
`ausgabe/` neben dem Notebook ab; er wird nicht versioniert und darf jederzeit gelöscht
werden.

> [!TIP]
> Tipps und Lösungen mit gleichem Dateinamen liegen in
> `Lösungen/tag06_data_engineering/`, dazu je ein ausgeführtes Lösungs-Notebook;
> jede Aufgabe verlinkt ihre Lösung. Wie die Hilfen aufgebaut sind, steht unter
> [Arbeiten mit Lösungen](../README.md#arbeiten-mit-lösungen).
