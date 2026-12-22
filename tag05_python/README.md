# Tag 5: Python Basics für Analysten

Der Tag führt von der Geschäftsfrage zur geprüften Zahl: Sprachelemente von Python, Dateien
und APIs, pandas, Abbildungen und Tests. Übung 1 arbeitet vor dem Mittag ohne pandas mit
einem kleinen Auszug, Übung 2 am Nachmittag mit pandas auf dem ganzen Datenbestand 2025.
Drei Kurzübungen mit wenig Code schliessen je ein Kapitel ab und werden im Plenum besprochen.

## Ablauf

Während der Vorlesung klicken Sie im [Begleitnotebook](begleitnotebook.ipynb) mit. Seine
Abschnitte heissen wie die Folien der Vorlesung und enthalten deren Python- und pandas-Code
zum Ausprobieren. Ohne eigene Installation läuft es auch in
[Google Colab](https://colab.research.google.com/github/syX113/HWZ-CAS-ADA-Resources/blob/main/tag05_python/begleitnotebook.ipynb).

Der Tag hat vier Teile: «Denkweise und Arbeitsumgebung», «Sprachelemente», «Daten beschaffen
und transformieren» und «Darstellen und absichern». Die Übungen liegen so:

```mermaid
flowchart LR
    subgraph T1["Teil 1"]
        V["Vorbereitung"] --> K1["Kurzübung 1"]
    end
    subgraph T2["Teil 2"]
        U1["Übung 1<br/>ohne pandas"]
    end
    subgraph T3["Teil 3"]
        K2["Kurzübung 2"]
    end
    subgraph T4["Teil 4"]
        U2["Übung 2<br/>mit pandas"] --> K3["Kurzübung 3"]
    end
    T1 --> T2 --> T3 --> T4
```

| Nr. | Aufgabe | Worum es geht | Zeit | nach Teil |
|---:|---|---|---|---:|
| 1 | [Vorbereitung: Einrichtung prüfen](vorbereitung.ipynb) | Prüfen, ob Python, Packages und Daten bereitstehen | 10 Minuten | 1 |
| 2 | [Kurzübung 1: Jahreswerte aus Monatswerten](kurzuebung-1_jahreswerte-aus-monatswerten.ipynb) | Entscheiden, welche Monatswerte sich zum Jahreswert summieren lassen | 12 Minuten, danach 6 Minuten im Plenum | 1 |
| 3 | [Übung 1: Frage präzisieren](uebung-1_frage-praezisieren.ipynb) | Klären, was drei Fragen der Leiterin CRM offen lassen | 8 Minuten | 2 |
| 4 | [Übung 1: Umsatz je Kunde](uebung-1_umsatz-je-kunde.ipynb) | Den Umsatz je Kunde programmieren und über drei Datenmängel entscheiden | 8 Minuten | 2 |
| 5 | [Übung 1: Drei Fassungen, drei Zahlen](uebung-1_drei-fassungen.ipynb) | Drei falsche Umsätze ihrem Fehler im Code zuordnen | 6 Minuten | 2 |
| 6 | [Kurzübung 2: Anleitung zum Einlesen prüfen](kurzuebung-2_anleitung-zum-einlesen.ipynb) | Eine Anleitung aus dem Wiki prüfen und richtigstellen | 12 Minuten, danach 6 Minuten im Plenum | 3 |
| 7 | [Übung 2: Vier Zahlen für den Umsatz 2025](uebung-2_vier-zahlen-fuer-den-umsatz.ipynb) | Herausfinden, welche von vier Umsatzzahlen in den Bericht gehört | 9 Minuten | 4 |
| 8 | [Übung 2: Fehlersuche in der Preishistorie](uebung-2_fehlersuche-preishistorie.ipynb) | Mit dem Debugger die Zeile finden, die Positionen vervielfacht | 8 Minuten | 4 |
| 9 | [Übung 2: Bestellungen je Tag und Feiertage](uebung-2_bestellungen-je-tag.ipynb) | Feiertage über eine API holen, eine Abbildung erstellen und eine Frage beantworten | 9 Minuten | 4 |
| 10 | [Übung 2: Tests für einen KI-Vorschlag](uebung-2_tests-fuer-den-ki-vorschlag.ipynb) | Eine Funktion mit Tests prüfen und korrigieren | 8 Minuten | 4 |
| 11 | [Kurzübung 3: Anhalten oder warnen](kurzuebung-3_anhalten-oder-warnen.ipynb) | Festlegen, wann eine Pipeline bei einer fehlerhaften Lieferung anhält | 15 Minuten, danach 8 Minuten im Plenum | 4 |

Die drei Notebooks von Übung 1 bearbeiten Sie zu zweit, danach folgen 8 Minuten Besprechung.
In Übung 2 arbeiten Sie zuerst allein und vergleichen dann zu zweit, danach folgen 11 Minuten
Besprechung. Reicht die Zeit in Übung 2 nicht, folgt «Tests für einen KI-Vorschlag» im
praktischen Teil des Kapitels Testing.

> [!TIP]
> Tipps und Lösungen liegen unter `Lösungen/tag05_python/`, je Aufgabe eine Datei mit
> demselben Namen, verlinkt in der Aufgabe. Wie die Hilfen gestuft sind, steht im
> [Haupt-README](../README.md#arbeiten-mit-lösungen).

## Vorbereitung

Richten Sie das Repository ein, wie im [Haupt-README](../README.md#einrichten-für-die-tage-5-und-6)
beschrieben. Öffnen Sie danach [`vorbereitung.ipynb`](vorbereitung.ipynb) in VS Code, wählen
Sie oben rechts «Select Kernel», dann «Python Environments» und den Eintrag mit `.venv`, und
führen Sie «Run All» aus. Jede Prüfung meldet `OK` oder `Abweichung`. Bei einer Abweichung
hilft die Tabelle [Störungen](#störungen).

## Arbeiten mit den Notebooks

- Führen Sie die Zellen von oben nach unten aus (Umschalt+Enter). Jede Aufgabe ist einzeln
  lösbar und liest ihre Daten selbst.
- `TODO` im Code markiert eine Lücke. Eine Zelle mit `TODO` bricht mit `NameError` ab, bis
  die Lücke gefüllt ist.
- Schätzungen und Begründungen gehören in die Markdown-Zellen mit «Ihre ...», bevor Sie die
  nächste Codezelle ausführen.
- Eigene Stände sichern Sie mit `git add tag05_python` und `git commit -m "Übung 1"`. Vor
  einem `git pull` committen Sie Ihre Änderungen.

## Daten

- Kleiner Auszug für Übung 1: `tag05_python/daten/bestellung_klein.csv` (33 Bestellungen
  von 12 Kunden) und `tag05_python/daten/bestellposition_klein.csv` (61 Positionen). Wie er
  zusammengestellt ist, steht in [daten/README.md](daten/README.md), das Skript dazu ist
  [daten/make_extract.py](daten/make_extract.py).
- Übung 2 und die Kurzübungen lesen den Datenbestand 2025 aus `daten/` im Hauptordner:
  Bestellungen und Positionen (je 365 Tagesdateien), Artikel, Preishistorie und
  Lagerbestand, für Kurzübung 2 auch Altsystem, CRM-Abzüge und Event Stream. Die Notebooks
  lesen die Dateien selbst mit `pd.read_csv`. Ab Tag 6 übernehmen das die Lesefunktionen in
  `tools/data.py`.
- Die Feiertage kommen von der API Nager.Date. Ist sie nicht erreichbar, liest das Notebook
  die gesicherte Response `daten/referenz/feiertage_ch_2025.json`.

## Ausgaben

Abbildungen und gesicherte Raw Responses landen in `tag05_python/ausgabe/`. Git ignoriert
den Ordner.

## Störungen

| Meldung | Ursache und Behebung |
|---|---|
| `Abweichung` in `vorbereitung.ipynb` | Die Zeile nennt den erhaltenen und den erwarteten Wert. Bei Python oder Packages den Kernel prüfen und `uv sync` ausführen, bei den Daten den Stand mit `git pull` holen. |
| `ModuleNotFoundError: No module named 'pandas'` oder `'tools'` | Falscher Kernel oder falscher Ordner. Den ganzen Ordner des Repositorys öffnen und oben rechts den Kernel mit `.venv` wählen. Fehlt er, im Terminal `uv sync` ausführen und das Fenster neu laden. |
| Kernel mit `.venv` erscheint nicht | «Select Kernel», «Python Environments», «Enter interpreter path» und `.venv/bin/python` angeben (Windows: `.venv\Scripts\python.exe`). |
| `NameError: name 'TODO' is not defined` | Eine Lücke ist noch offen. |
| «API nicht erreichbar» in der Aufgabe zu den Feiertagen | Kein Netz, oder die API ist gestört oder abgeschaltet (Version v3 läuft laut Anbieter bis 31.1.2027). Das Notebook arbeitet mit der gesicherten Datei weiter. |
| `uv: command not found` | uv fehlt, oder das Terminal kennt den Pfad noch nicht. Terminal neu öffnen, sonst uv installieren. |
