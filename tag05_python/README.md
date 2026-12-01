# Tag 5 · Python Basics für Analysten

Übungen als Jupyter-Notebooks. Übung 1 (vor dem Mittag) arbeitet ohne pandas auf einem Handauszug, Übung 2 (Nachmittag) mit pandas auf dem ganzen Kursstand 2025. Lösungen mit gestuften Tipps liegen in [`Lösungen/tag05_python/`](../Lösungen/tag05_python/).

## Einrichtung (einmal, vor dem Kurstag)

Voraussetzungen: Git, uv und Visual Studio Code sind installiert.

1. Repository klonen und in den Ordner wechseln:

   ```bash
   git clone https://github.com/syX113/hzw-ada-data-setup.git
   cd hzw-ada-data-setup
   ```

2. Umgebung herstellen. `uv sync` legt den Ordner `.venv` an und installiert die Pakete in den Versionen aus `uv.lock`:

   ```bash
   uv sync
   ```

3. Den Ordner in VS Code öffnen: im Terminal `code .` oder im Menü «File» den Eintrag «Open Folder». Die Erweiterungen «Python» und «Jupyter» von Microsoft installieren, falls VS Code sie nicht selbst anbietet.
4. [`vorbereitung.ipynb`](vorbereitung.ipynb) öffnen, oben rechts «Select Kernel» wählen, dann «Python Environments» und den Eintrag mit `.venv`.
5. «Run All» ausführen. Alle Prüfungen müssen erfüllt sein.

## Arbeiten mit den Notebooks

- Zellen von oben nach unten ausführen (Umschalt+Enter). Jede Aufgabe ist einzeln lösbar und liest ihre Daten selbst.
- `TODO` im Code markiert eine Lücke. Eine Zelle mit `TODO` bricht mit `NameError` ab, bis die Lücke gefüllt ist.
- Vorhersagen und Begründungen gehören in die Markdown-Zellen mit «Ihre ...», bevor Sie die nächste Codezelle ausführen.
- Eigene Stände sichern Sie mit `git add tag05_python` und `git commit -m "Übung 1"`. Vor einem `git pull` eigene Änderungen committen.

## Aufgaben

| Block | Aufgabe | Format | Richtzeit | Daten | Datei |
|---|---|---|---|---|---|
| Übung 1, vor dem Mittag | Frage präzisieren | Skizze, Vorhersage | 8 min | Handauszug | [uebung-1_frage-praezisieren.ipynb](uebung-1_frage-praezisieren.ipynb) |
| Übung 1 | Umsatz je Kunde | Lücke im Gerüst, Entscheidung | 8 min | Handauszug | [uebung-1_umsatz-je-kunde.ipynb](uebung-1_umsatz-je-kunde.ipynb) |
| Übung 1 | Drei Fassungen, drei Zahlen | Code lesen, Lösungen vergleichen | 6 min | Handauszug | [uebung-1_drei-fassungen.ipynb](uebung-1_drei-fassungen.ipynb) |
| Übung 2, Nachmittag | Vier Zahlen für den Umsatz 2025 | Lösungen vergleichen, Zahl plausibilisieren | 9 min | Bestellungen, Positionen | [uebung-2_vier-zahlen-fuer-den-umsatz.ipynb](uebung-2_vier-zahlen-fuer-den-umsatz.ipynb) |
| Übung 2 | Fehlersuche: Preisänderungen 2025 | Fehlersuche mit Debugger, Entscheidung | 8 min | Bestellungen, Positionen, Preishistorie | [uebung-2_fehlersuche-preishistorie.ipynb](uebung-2_fehlersuche-preishistorie.ipynb) |
| Übung 2 | Bestellungen je Tag und Feiertage | Schnittstelle, Abbildung, offene Analysefrage | 9 min | Bestellungen, Nager.Date | [uebung-2_bestellungen-je-tag.ipynb](uebung-2_bestellungen-je-tag.ipynb) |
| Übung 2 | Tests für einen KI-Vorschlag | Tests ergänzen, Fehlersuche | 8 min | Testdaten im Notebook, Positionen, Artikel | [uebung-2_tests-fuer-den-ki-vorschlag.ipynb](uebung-2_tests-fuer-den-ki-vorschlag.ipynb) |

Übung 1 umfasst 22 Minuten Bearbeitung und 8 Minuten Besprechung, Übung 2 34 Minuten Bearbeitung und 11 Minuten Besprechung. Reicht die Zeit in Übung 2 nicht, folgt «Tests für einen KI-Vorschlag» im praktischen Teil des Kapitels Testing.

## Daten

- Handauszug für Übung 1: `tag05_python/daten/bestellung_klein.csv` (33 Bestellungen von 12 Kunden) und `tag05_python/daten/bestellposition_klein.csv` (61 Positionen). Auswahl und Ableitung: [daten/README.md](daten/README.md).
- Übung 2 liest den Kursstand 2025 aus `daten/` im Hauptordner: Bestellungen und Positionen (je 365 Tagesdateien), Artikel und Preishistorie. Die Notebooks lesen die Dateien selbst mit `pd.read_csv`; ab Tag 6 übernehmen das die Lesefunktionen in `tools/data.py`.
- Feiertage: Schnittstelle Nager.Date. Ist sie nicht erreichbar, liest das Notebook die gesicherte Antwort `daten/referenz/feiertage_ch_2025.json`.

## Ausgaben

Abbildungen und gesicherte Rohantworten landen in `tag05_python/ausgabe/`. Der Ordner wird nicht versioniert.

## Störungen

| Meldung | Ursache und Behebung |
|---|---|
| `ModuleNotFoundError: No module named 'pandas'` oder `'tools'` | Falscher Kernel. Oben rechts den Kernel mit `.venv` wählen; fehlt er, im Terminal `uv sync` ausführen und das Fenster neu laden. |
| Kernel mit `.venv` erscheint nicht | «Select Kernel», «Python Environments», «Enter interpreter path» und `.venv/bin/python` angeben (Windows: `.venv\Scripts\python.exe`). |
| `NameError: name 'TODO' is not defined` | Eine Lücke ist noch offen. |
| «Dienst nicht erreichbar» in der Feiertagsaufgabe | Kein Netz oder Dienst gestört; das Notebook arbeitet mit der gesicherten Datei weiter. |
| `uv: command not found` | uv fehlt oder das Terminal kennt den Pfad noch nicht; Terminal neu öffnen, sonst uv installieren. |
