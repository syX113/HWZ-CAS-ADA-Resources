# Tag 3: Computing & Cloud Fundamentals

Die Übungen von Tag 3 sind Papierübungen: Sie beurteilen Vorschläge, ordnen
Entscheidungen zu und skizzieren eine Architektur, ohne Code. Die Arbeit mit
Werkzeugen beginnt an Tag 5. Alle Zahlen stammen aus dem Datenbestand 2025 im
Ordner `daten/`; was Sie für eine Aufgabe wissen müssen, steht in der Aufgabe
selbst.

## Ablauf

Der Tag hat vier Teile. Jeder Teil endet mit einem Übungsblock, der nur den
Stoff bis dahin voraussetzt. Jede Aufgabe lässt sich für sich lösen.

| Nr. | Aufgabe | Worum es geht | Zeit | nach Teil |
|---:|---|---|---|---|
| 1 | [Monatsbericht beschleunigen](uebung-1_monatsbericht-beschleunigen.md) | Den Antrag auf einen Rechencluster anhand des Laufprotokolls beurteilen | 15 Minuten | 1 Architektur & Grundlagen |
| 2 | [Beschlüsse einordnen](uebung-1_beschluesse-einordnen.md) | Architekturentscheidungen erkennen, ihre Reichweite bestimmen und einen ADR ergänzen | 10 Minuten, danach 5 Minuten im Plenum | 1 Architektur & Grundlagen |
| 3 | [Dashboard vorberechnen](uebung-2_dashboard-vorberechnen.md) | Abwägen, ob sich die Vorberechnung lohnt, und die Jahreszeile prüfen | 10 Minuten, danach 5 Minuten im Plenum | 2 Cloud als Betriebsmodell |
| 4 | [Vorfälle zuordnen](uebung-2_vorfaelle-zuordnen.md) | Für sechs Vorfälle klären, wer verantwortlich war und was die Landing Zone hätte verhindern können | 10 Minuten, danach 5 Minuten im Plenum | 2 Cloud als Betriebsmodell |
| 5 | [Löschbegehren umsetzen](uebung-3_loeschbegehren.md) | Eine Löschung im Object Storage und im Table Format planen | 10 Minuten, danach 5 Minuten im Plenum | 3 Speicherform |
| 6 | [Lagerbestand sortieren](uebung-3_lagerbestand-sortieren.md) | Die Sortierung einer Parquet-Datei für zwei tägliche Abfragen wählen | 15 Minuten | 3 Speicherform |
| 7 | [Zonenplan prüfen](uebung-4_zonenplan-pruefen.md) | Den Plan eines Kollegen gegen die Regeln von Bronze, Silver und Gold prüfen | 7 Minuten, danach 3 Minuten im Plenum | 4 Architekturmuster |
| 8 | [Zielarchitektur skizzieren](uebung-4_zielarchitektur-skizzieren.md) | Eine analytische Zielarchitektur für vier Anforderungen auf A3 entwerfen | 30 Minuten, danach 10 Minuten im Plenum | 4 Architekturmuster |
| 9 | [ADR-Entwürfe vergleichen](uebung-4_adr-entwuerfe-vergleichen.md) | Zwei Entwürfe zum Format von Silver beurteilen und einen verbessern | 10 Minuten | 4 Architekturmuster |

Bewahren Sie die Skizze der Zielarchitektur auf. An Tag 8 bauen Sie in Teams
eine Datenplattform für denselben Händler und können sie mit Ihrem Entwurf
vergleichen.

## Vorbereitung

Halten Sie Ihre Antworten auf Papier fest, die Zielarchitektur auf einem
A3-Blatt.

> [!TIP]
> Tipps und Lösungen mit gleichem Dateinamen liegen in `Lösungen/tag03_computing_cloud/`; jede Aufgabe verlinkt ihre Lösung. Wie die Hilfen aufgebaut sind, steht unter [Arbeiten mit Lösungen](../README.md#arbeiten-mit-lösungen).

## Zahlen nachrechnen

Ab Tag 5 können Sie jede Zahl dieser Aufgaben und Lösungen mit dem Skript
`Lösungen/tag03_computing_cloud/check_figures.py` nachrechnen. Die Umgebung
dafür richten Sie ein, wie unter [Einrichten für die Tage 5 und
6](../README.md#einrichten-für-die-tage-5-und-6) beschrieben. Dann starten Sie
das Skript aus dem Hauptordner des Repositorys:

```bash
uv run python "Lösungen/tag03_computing_cloud/check_figures.py"
```
