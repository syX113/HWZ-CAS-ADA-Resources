# Tag 6 · Data Engineering mit Python

Übungen zum Kurstag. Alle Aufgaben arbeiten mit dem Kursstand 2025 im Ordner `daten/`
und lesen die Dateien selbst ein. Jedes Notebook ist für sich lösbar; wo eine Aufgabe
einen Zwischenstand braucht, stellt das Notebook ihn bereit.

## Übung 1 · Vormittag

Nach den Kapiteln zur Verarbeitungskette und zu ETL, ELT und Streaming.
42 Minuten in Dreiergruppen, danach 13 Minuten Vergleich im Plenum. Die
Vergleichstabelle steht am Ende des Notebooks zum Dashboard.

| Aufgabe | Format | Richtzeit | Daten | Datei |
|---|---|---|---|---|
| Eine Regel ändert sich rückwirkend | Fall mit Entscheidung | 14 min | `daten/shop/`, `daten/pim/artikel.csv` | [uebung-1_regel-aendert-sich.ipynb](uebung-1_regel-aendert-sich.ipynb) |
| Ein Dashboard aus Mikro-Batches | Vorhersage, Fehlersuche, Entscheidung | 16 min | `daten/web/` | [uebung-1_dashboard-aus-mikro-batches.ipynb](uebung-1_dashboard-aus-mikro-batches.ipynb) |
| Pfund in Franken | Fehlersuche | 12 min | `daten/altsystem/`, `daten/referenz/wechselkurs_gbp_2025.json` | [uebung-1_pfund-in-franken.ipynb](uebung-1_pfund-in-franken.ipynb) |

## Übung 2 · Nachmittag

Nach den Kapiteln zu Change Detection, Historisierung, Vertragsentwicklung und
Datenqualität. 40 Minuten in Partnerarbeit, danach 10 Minuten Auflösung.

| Aufgabe | Format | Richtzeit | Daten | Datei |
|---|---|---|---|---|
| Nachlieferungen laden | Vorhersage, Vergleich zweier Vorschläge | 12 min | `daten/web/` | [uebung-2_nachlieferungen-laden.ipynb](uebung-2_nachlieferungen-laden.ipynb) |
| Vollabzug vergleichen | Fehlersuche, Lücke im Gerüst | 8 min | `daten/crm/` | [uebung-2_vollabzug-vergleichen.ipynb](uebung-2_vollabzug-vergleichen.ipynb) |
| Umsatz mit Neukunden | Reihenfolge prüfen, Fehlersuche, Fall mit Entscheidung | 12 min | `daten/crm/`, `daten/shop/` | [uebung-2_umsatz-mit-neukunden.ipynb](uebung-2_umsatz-mit-neukunden.ipynb) |
| Neue Statuswerte | Vorhersage, Entscheidung, Lücke im Gerüst | 8 min | `daten/shop/` | [uebung-2_neue-statuswerte.ipynb](uebung-2_neue-statuswerte.ipynb) |

## Zusatzaufgabe

Zum Kapitel über grosse Datenmengen, freiwillig.

| Aufgabe | Format | Richtzeit | Daten | Datei |
|---|---|---|---|---|
| Lagerbestand in Blöcken | Zahl plausibilisieren, Fehlersuche, Entscheidung | 15 min | `daten/lager/` | [zusatz_lagerbestand-in-bloecken.ipynb](zusatz_lagerbestand-in-bloecken.ipynb) |

## So starten Sie

1. Richten Sie die Umgebung wie an Tag 5 ein: im Ordner des Repositorys `uv sync`.
2. Öffnen Sie das Repository in VS Code und darin das Notebook der Aufgabe.
3. Wählen Sie als Kernel die Python-Umgebung `.venv` des Repositorys.
4. Führen Sie die Zellen von oben nach unten aus. Wo eine Vorhersage verlangt ist,
   notieren Sie sie, bevor Sie die nächste Zelle ausführen.

Jede Zelle läuft in wenigen Sekunden. Notebooks, die Dateien schreiben, legen sie im
Ordner `ausgabe/` neben dem Notebook ab. Dieser Ordner wird nicht versioniert und darf
jederzeit gelöscht werden.

## Lösungen

Im Ordner [`Lösungen/tag06_data_engineering/`](../Lösungen/tag06_data_engineering/)
liegt zu jeder Aufgabe eine Datei mit zwei gestuften Tipps und dem Lösungsweg, dazu das
ausgeführte Lösungs-Notebook. Öffnen Sie zuerst den ersten Tipp.
