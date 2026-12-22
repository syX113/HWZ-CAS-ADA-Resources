# CAS Applied Data Analytics (HWZ): Übungen und Daten

Übungen, Lösungen und Datenbestand der Kurstage 3 bis 8 des CAS Applied Data
Analytics an der HWZ Hochschule für Wirtschaft Zürich. Alle Tage arbeiten mit
demselben Fall und denselben Daten: dem Geschäftsjahr 2025 eines Onlinehändlers
für Bekleidung und Accessoires mit Sitz in Zürich.

```mermaid
flowchart LR
    D["daten/<br/>Geschäftsjahr 2025"] --> T34["Tag 3 und 4<br/>Papierübungen"]
    D --> T56["Tag 5 und 6<br/>Python, lokal"]
    D --> S["Snowflake Setup<br/>setup.sql"]
    S --> T7["Tag 7<br/>SQL"]
    T7 --> T8["Tag 8<br/>Datenplattform"]
```

## Inhalt

| Ordner | Inhalt | Format |
|---|---|---|
| [`tag03_computing_cloud/`](tag03_computing_cloud/README.md) | Tag 3, Computing & Cloud Fundamentals | Markdown, Skizzenvorlagen |
| [`tag04_architektur_governance/`](tag04_architektur_governance/README.md) | Tag 4, Data Architecture & Governance | Markdown |
| [`tag05_python/`](tag05_python/README.md) | Tag 5, Python Basics für Analysten | Jupyter-Notebooks |
| [`tag06_data_engineering/`](tag06_data_engineering/README.md) | Tag 6, Data Engineering mit Python | Jupyter-Notebooks |
| [`tag07_sql/`](tag07_sql/README.md) | Tag 7, SQL Basics für Analysten | SQL (Snowflake) |
| [`tag08_datenplattform/`](tag08_datenplattform/README.md) | Tag 8, Building a Data Platform | SQL (Snowflake), Vorlagen |
| [`Lösungen/`](#arbeiten-mit-lösungen) | Tipps und Lösungen zu allen Aufgaben, [Kontrollwerte](Lösungen/KONTROLLWERTE.md) | Markdown, Notebooks, SQL |
| [`daten/`](daten/LIESMICH.md) | Datenbestand Geschäftsjahr 2025 in Originalform, beschrieben in `daten/LIESMICH.md` | CSV, JSON Lines |
| `tools/` | [Lesefunktionen](tools/data.py) und [Selbstkontrolle](tools/checks.py) für die Notebooks | Python |
| [`Snowflake Setup/`](Snowflake%20Setup/README.md) | Snowflake-Konto für Tag 7 und 8 einrichten, ein Skript | SQL |

Jeder Tagesordner hat ein eigenes `README.md` mit den Aufgaben des Tages, der
Zeit dafür und dem Einstieg.

## Arbeiten mit Lösungen

Zu jeder Aufgabe gibt es unter `Lösungen/` eine Datei mit demselben Namen.
Darin lassen sich der Reihe nach zwei Tipps und die Lösung aufklappen; der
zweite Tipp verrät mehr als der erste. Am besten öffnen Sie nur so viel, wie Sie
zum Weiterkommen brauchen.

Bei Notebooks und SQL-Aufgaben liegt die vollständige Lösung daneben, als
`<aufgabe>_loesung.ipynb` oder `<aufgabe>_loesung.sql`.

## Einrichten für die Tage 5 und 6

Voraussetzungen: [Git](https://git-scm.com/downloads),
[uv](https://docs.astral.sh/uv/getting-started/installation/) und
[Visual Studio Code](https://code.visualstudio.com/) mit den Extensions Python
und Jupyter.

```bash
git clone https://github.com/syX113/HWZ-CAS-ADA-Resources.git
cd HWZ-CAS-ADA-Resources
uv sync                 # legt das Virtual Environment .venv an und installiert pandas, DuckDB und weitere Packages
```

Danach ein Notebook in VS Code öffnen und oben rechts als Kernel das Virtual
Environment `.venv` wählen. Die Lesefunktionen stehen in jedem Notebook
bereit:

```python
from tools.data import read_orders
orders = read_orders()
len(orders)             # 58110
```

Eigene Ergebnisse gehören in einen Ordner `ausgabe/`; Git ignoriert ihn.

## Tage 7 und 8: Snowflake

Die SQL-Aufgaben laufen in Snowflake. Vor Tag 7 richtet jede Person ihr
Trial-Konto mit einem Skript ein. Es lädt die Rohdaten aus diesem Repository
in die Datenbanken `SHOP`, `CRM`, `PIM`, `LAGER`, `RETOURE`, `ALTSYSTEM`, `WEB`
und `REFERENZ` und verbindet Snowflake mit dem Repository; in Snowsight lässt es
sich danach als Workspace öffnen. Anleitung:
[`Snowflake Setup/README.md`](Snowflake%20Setup/README.md).

An Tag 8 arbeiten alle Teams auf einer gemeinsamen Instanz. Die Zugangsdaten
dafür verteilt die Kursleitung.

## Datenbestand

Shop, CRM, PIM, Lager, Retouren und Web-Tracking sind synthetisch erzeugt, das
Altsystem stammt aus einem öffentlichen Datensatz mit echten Transaktionen.
Echte Personendaten enthält der Bestand nicht. Er enthält absichtlich
Unregelmässigkeiten (leere Tagesdatei, Dubletten, fehlende Stammsätze,
Zeitzonen), die Teil des Lehrstoffs sind. Aufbau, Konventionen und Herkunft:
[`daten/LIESMICH.md`](daten/LIESMICH.md).
