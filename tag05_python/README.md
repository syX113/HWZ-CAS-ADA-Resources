# Tag 5: Python Basics für Analysten

Der Tag führt von der Geschäftsfrage zur geprüften Zahl: Sprachelemente von Python,
Dateien und APIs, pandas, Abbildungen und Tests. Übung 1 arbeitet vor dem Mittag ohne
pandas auf einem Handauszug, Übung 2 am Nachmittag mit pandas auf dem ganzen
Kursstand 2025. Drei Kurzübungen mit wenig Code schliessen je ein Kapitel ab und werden
im Plenum besprochen.

## Ablauf

| Nr. | Aufgabe | Format | Richtzeit | Teil |
|---:|---|---|---:|---:|
| 1 | [Vorbereitung: Einrichtung prüfen](vorbereitung.ipynb) | Selbstkontrolle der Einrichtung | 10 min | 1 |
| 2 | [Kurzübung 1: Jahreswerte aus Monatswerten](kurzuebung-1_jahreswerte-aus-monatswerten.ipynb) | Gegenbeispiel bauen | 12 + 6 min | 1 |
| 3 | [Übung 1: Frage präzisieren](uebung-1_frage-praezisieren.ipynb) | Skizze, Vorhersage | 8 min | 2 |
| 4 | [Übung 1: Umsatz je Kunde](uebung-1_umsatz-je-kunde.ipynb) | Lücke im Gerüst, Entscheidung | 8 min | 2 |
| 5 | [Übung 1: Drei Fassungen, drei Zahlen](uebung-1_drei-fassungen.ipynb) | Code lesen, Lösungen vergleichen | 6 min | 2 |
| 6 | [Kurzübung 2: Anleitung zum Einlesen prüfen](kurzuebung-2_anleitung-zum-einlesen.ipynb) | Fehlvorstellungen in einer Anleitung finden | 12 + 6 min | 3 |
| 7 | [Übung 2: Vier Zahlen für den Umsatz 2025](uebung-2_vier-zahlen-fuer-den-umsatz.ipynb) | Lösungen vergleichen, Zahl plausibilisieren | 9 min | 4 |
| 8 | [Übung 2: Fehlersuche Preishistorie](uebung-2_fehlersuche-preishistorie.ipynb) | Fehlersuche mit Debugger, Entscheidung | 8 min | 4 |
| 9 | [Übung 2: Bestellungen je Tag und Feiertage](uebung-2_bestellungen-je-tag.ipynb) | API, Abbildung, offene Analysefrage | 9 min | 4 |
| 10 | [Übung 2: Tests für einen KI-Vorschlag](uebung-2_tests-fuer-den-ki-vorschlag.ipynb) | Tests ergänzen, Fehlersuche | 8 min | 4 |
| 11 | [Kurzübung 3: Anhalten oder warnen](kurzuebung-3_anhalten-oder-warnen.ipynb) | Abwägung mit Kipppunkt | 15 + 8 min | 4 |

Teil 1: Denkweise und Arbeitsumgebung, Teil 2: Sprachelemente, Teil 3: Daten beschaffen
und transformieren, Teil 4: Darstellen und absichern. Übung 1 umfasst 22 Minuten
Bearbeitung und 8 Minuten Besprechung, Übung 2 34 Minuten Bearbeitung und 11 Minuten
Besprechung. Bei den Kurzübungen nennt die zweite Zahl die Besprechung im Plenum.
Reicht die Zeit in Übung 2 nicht, folgt «Tests für einen KI-Vorschlag» im praktischen
Teil des Kapitels Testing.

> [!TIP]
> Tipps und Lösungen liegen unter [`Lösungen/tag05_python/`](../Lösungen/tag05_python/),
> je Aufgabe eine Datei mit demselben Namen; wie die Hilfen gestuft sind, steht im
> [Haupt-README](../README.md#arbeiten-mit-lösungen).

## Vorbereitung

Einrichtung wie im [Haupt-README](../README.md#einrichten-für-die-tage-5-und-6)
beschrieben. Danach [`vorbereitung.ipynb`](vorbereitung.ipynb) in VS Code öffnen, oben
rechts «Select Kernel», dann «Python Environments» und den Eintrag mit `.venv` wählen und
«Run All» ausführen. Jede Prüfung meldet `OK` oder `Abweichung`; bei einer Abweichung
hilft die Tabelle [Störungen](#störungen).

## Arbeiten mit den Notebooks

- Zellen von oben nach unten ausführen (Umschalt+Enter). Jede Aufgabe ist einzeln lösbar
  und liest ihre Daten selbst.
- `TODO` im Code markiert eine Lücke. Eine Zelle mit `TODO` bricht mit `NameError` ab,
  bis die Lücke gefüllt ist.
- Vorhersagen und Begründungen gehören in die Markdown-Zellen mit «Ihre ...», bevor Sie
  die nächste Codezelle ausführen.
- Eigene Stände sichern Sie mit `git add tag05_python` und `git commit -m "Übung 1"`. Vor
  einem `git pull` eigene Änderungen committen.

## Daten

- Handauszug für Übung 1: `tag05_python/daten/bestellung_klein.csv` (33 Bestellungen von
  12 Kunden) und `tag05_python/daten/bestellposition_klein.csv` (61 Positionen). Auswahl
  und Ableitung: [daten/README.md](daten/README.md), Skript
  [daten/make_extract.py](daten/make_extract.py).
- Übung 2 und die Kurzübungen lesen den Kursstand 2025 aus `daten/` im Hauptordner:
  Bestellungen und Positionen (je 365 Tagesdateien), Artikel, Preishistorie und
  Lagerbestand, für Kurzübung 2 auch Altsystem, CRM-Abzüge und Event Stream. Die
  Notebooks lesen die Dateien selbst mit `pd.read_csv`; ab Tag 6 übernehmen das die
  Lesefunktionen in `tools/data.py`.
- Feiertage: API Nager.Date. Ist sie nicht erreichbar, liest das Notebook die gesicherte
  Response `daten/referenz/feiertage_ch_2025.json`.

## Ausgaben

Abbildungen und gesicherte Raw Responses landen in `tag05_python/ausgabe/`. Git ignoriert
den Ordner.

## Störungen

| Meldung | Ursache und Behebung |
|---|---|
| `Abweichung` in `vorbereitung.ipynb` | Die Zeile nennt den erhaltenen und den erwarteten Wert. Bei Python oder Packages den Kernel prüfen und `uv sync` ausführen, bei den Daten den Stand mit `git pull` holen. |
| `ModuleNotFoundError: No module named 'pandas'` oder `'tools'` | Falscher Kernel oder falscher Ordner. Den ganzen Repository-Ordner öffnen und oben rechts den Kernel mit `.venv` wählen; fehlt er, im Terminal `uv sync` ausführen und das Fenster neu laden. |
| Kernel mit `.venv` erscheint nicht | «Select Kernel», «Python Environments», «Enter interpreter path» und `.venv/bin/python` angeben (Windows: `.venv\Scripts\python.exe`). |
| `NameError: name 'TODO' is not defined` | Eine Lücke ist noch offen. |
| «API nicht erreichbar» in der Feiertagsaufgabe | Kein Netz oder die API ist gestört; das Notebook arbeitet mit der gesicherten Datei weiter. |
| `uv: command not found` | uv fehlt oder das Terminal kennt den Pfad noch nicht; Terminal neu öffnen, sonst uv installieren. |
