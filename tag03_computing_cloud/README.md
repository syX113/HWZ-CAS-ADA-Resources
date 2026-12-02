# Tag 3: Computing & Cloud Fundamentals

Papierübungen ohne Rechner; die Werkzeugarbeit beginnt an Tag 5. Alle Zahlen in
den Aufgaben stammen aus dem Kursstand 2025 im Ordner `daten/` und sind
nachgerechnet. Sie brauchen die Dateien heute nicht zu öffnen; was Sie wissen
müssen, steht in der Aufgabe.

## Ablauf

Der Tag hat vier Teile: 1 Architektur & Grundlagen, 2 Cloud als Betriebsmodell,
3 Speicherform, 4 Architekturmuster. Jeder Teil endet mit einem Übungsblock, der
nur den Stoff bis zu diesem Teil voraussetzt. Jede Aufgabe ist für sich lösbar;
die Sozialform steht in der Aufgabe.

| Nr. | Aufgabe | Format | Richtzeit | nach Teil |
|---:|---|---|---|---|
| 1 | [Cluster-Vorschlag prüfen](uebung-1_cluster-vorschlag-pruefen.md) | Schätzung, Fehlersuche | 15 min | 1 Architektur & Grundlagen |
| 2 | [Beschlüsse einordnen](uebung-1_beschluesse-einordnen.md) | Zuordnung, ADR ergänzen | 15 min | 1 Architektur & Grundlagen |
| 3 | [Dashboard vorberechnen](uebung-2_dashboard-vorberechnen.md) | Schätzung, Plausibilisierung | 15 min | 2 Cloud als Betriebsmodell |
| 4 | [Vorfälle zuordnen](uebung-2_vorfaelle-zuordnen.md) | Zuordnung im Raster | 15 min | 2 Cloud als Betriebsmodell |
| 5 | [Löschbegehren umsetzen](uebung-3_loeschbegehren.md) | Fall mit Entscheidung, Reihenfolge | 15 min | 3 Speicherform |
| 6 | [Leseweg vorhersagen](uebung-3_leseweg-vorhersagen.md) | Vorhersage | 15 min | 3 Speicherform |
| 7 | [Zonenplan prüfen](uebung-4_zonenplan-pruefen.md) | Fehlersuche, Zuordnung | 10 min | 4 Architekturmuster |
| 8 | [Zielarchitektur skizzieren](uebung-4_zielarchitektur-skizzieren.md) | Skizze mit Begründung | 30 min, dazu Vergleich im Plenum | 4 Architekturmuster |
| 9 | [ADR-Entwürfe vergleichen](uebung-4_adr-entwuerfe-vergleichen.md) | Vergleich zweier Lösungen | 10 min | 4 Architekturmuster |

Bewahren Sie die Skizze der Zielarchitektur auf: An Tag 8 bauen Sie in Teams
eine Datenplattform für denselben Händler und können sie mit Ihrer Skizze
vergleichen.

## Vorbereitung

Halten Sie die Ergebnisse auf Papier fest, die Zielarchitektur auf einem
A3-Blatt. Für Schätzungen genügen Kopfrechnen oder ein Taschenrechner.

> [!TIP]
> Tipps und Lösungen mit gleichem Dateinamen liegen in
> [Lösungen/tag03_computing_cloud/](../Lösungen/tag03_computing_cloud/). Wie die
> Hilfen aufgebaut sind, steht unter
> [Arbeiten mit Lösungen](../README.md#arbeiten-mit-lösungen).

## Zahlen nachrechnen

Ab Tag 5 können Sie jede Zahl dieser Aufgaben und Lösungen mit dem Skript
`Lösungen/tag03_computing_cloud/check_figures.py` nachrechnen. Eingerichtet wird
wie unter
[Einrichten für die Tage 5 und 6](../README.md#einrichten-für-die-tage-5-und-6)
beschrieben. Aus dem Hauptordner des Repositorys:

```bash
uv run python "Lösungen/tag03_computing_cloud/check_figures.py"
```
