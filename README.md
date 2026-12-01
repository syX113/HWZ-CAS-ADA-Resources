# CAS Applied Data Analytics (HWZ): Übungen und Daten

Übungen, Lösungen und Datenbestand der Kurstage 3 bis 8 des CAS Applied Data
Analytics an der HWZ Hochschule für Wirtschaft Zürich. Alle Tage arbeiten mit
demselben Fall und demselben Datenbestand: Kursstand 2025 eines Onlinehändlers
für Bekleidung und Accessoires mit Sitz in Zürich, Geschäftsjahr 2025.

## Inhalt

| Ordner | Inhalt | Format |
|---|---|---|
| [`tag03_computing_cloud/`](tag03_computing_cloud/) | Tag 3, Computing und Cloud Fundamentals | Markdown, Skizzenvorlagen |
| [`tag04_architektur_governance/`](tag04_architektur_governance/) | Tag 4, Data Architecture und Governance | Markdown, Skizzenvorlagen |
| [`tag05_python/`](tag05_python/) | Tag 5, Python Basics für Analysten | Jupyter-Notebooks |
| [`tag06_data_engineering/`](tag06_data_engineering/) | Tag 6, Data Engineering mit Python | Jupyter-Notebooks |
| [`tag07_sql/`](tag07_sql/) | Tag 7, SQL Basics für Analysten | SQL (Snowflake) |
| [`tag08_datenplattform/`](tag08_datenplattform/) | Tag 8, Building a Data Platform | SQL (Snowflake), Vorlagen |
| [`Lösungen/`](Lösungen/) | Tipps und Lösungen zu allen Aufgaben, Kontrollwerte | Markdown, Notebooks, SQL |
| [`daten/`](daten/) | Datenbestand Geschäftsjahr 2025 in Originalform, Beschreibung in [`daten/LIESMICH.md`](daten/LIESMICH.md) | CSV, JSON Lines |
| [`tools/`](tools/) | Lesefunktionen und Selbstkontrolle für die Notebooks | Python |
| [`Snowflake Setup/`](Snowflake%20Setup/) | Snowflake-Konto für Tag 7 und 8 einrichten, ein Skript | SQL |

Jeder Tagesordner hat ein eigenes `README.md` mit den Aufgaben, der Richtzeit
und dem Einstieg.

## Arbeiten mit Lösungen

Zu jeder Aufgabe gibt es unter `Lösungen/` eine Datei mit demselben Namen. Die
Hilfen sind gestuft und aufklappbar: zuerst **Tipp 1** (Denkanstoss), dann
**Tipp 2** (konkreter Hinweis), zuletzt die **Lösung** mit Begründung. Wer nur
so weit aufklappt wie nötig, lernt am meisten.

## Einrichten für die Tage 5 und 6

Voraussetzungen: [Git](https://git-scm.com/downloads), [uv](https://docs.astral.sh/uv/getting-started/installation/)
und [Visual Studio Code](https://code.visualstudio.com/) mit den Erweiterungen
Python und Jupyter.

```bash
git clone https://github.com/syX113/hzw-ada-data-setup.git
cd hzw-ada-data-setup
uv sync                 # legt .venv an und installiert pandas, DuckDB und weitere Pakete
```

Danach ein Notebook in VS Code öffnen und oben rechts als Kernel die Umgebung
`.venv` wählen. Die Lesefunktionen stehen in jedem Notebook bereit:

```python
from tools.data import read_orders
orders = read_orders()
len(orders)             # 58110
```

Eigene Ergebnisse gehören in einen Ordner `ausgabe/`; er wird von Git
ignoriert.

## Tage 7 und 8: Snowflake

Die SQL-Aufgaben laufen in Snowflake. Vor Tag 7 richtet jede Person ihr
Trial-Konto mit einem Skript ein, das die Rohdaten aus diesem Repository lädt
(Datenbanken SHOP, CRM, PIM, LAGER, RETOURE, ALTSYSTEM, WEB, REFERENZ) und
Snowflake mit diesem Repository verbindet; im Snowsight lässt es sich danach als
Workspace öffnen. Anleitung: [`Snowflake Setup/README.md`](Snowflake%20Setup/README.md).
An Tag 8 arbeiten alle Teams auf einer gemeinsamen Instanz; die Zugangsdaten
dafür verteilt die Kursleitung.

## Datenbestand

Der Bestand ist synthetisch und enthält keine echten Personendaten. Er enthält
absichtlich Unregelmässigkeiten (leere Tagesdatei, Dubletten, fehlende
Stammsätze, Zeitzonen), die Teil des Lehrstoffs sind. Aufbau, Konventionen
und Herkunft: [`daten/LIESMICH.md`](daten/LIESMICH.md).
