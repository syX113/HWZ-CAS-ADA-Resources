# Tag 3: Computing & Cloud Fundamentals for Analytics

Papierübungen ohne Rechner. Die Werkzeugarbeit beginnt an Tag 5.

Alle Zahlen in den Aufgaben stammen aus dem Kursstand 2025 im Ordner
`daten/` und sind nachgerechnet. Sie brauchen die Dateien heute nicht zu
öffnen; was Sie wissen müssen, steht in der Aufgabe.

## So starten Sie

1. Aufgabe öffnen, Situation und Material lesen.
2. Ergebnis auf Papier festhalten, die Zielarchitektur auf einem A3-Blatt.
   Für Schätzungen genügen Kopfrechnen oder Taschenrechner.
3. Wenn Sie nicht weiterkommen: Im Ordner `Lösungen/tag03_computing_cloud/`
   liegt zu jeder Aufgabe eine Datei mit gleichem Namen. Zuerst Tipp 1
   aufklappen, dann Tipp 2, zuletzt die Lösung.

Die Übungen sind in vier Blöcke gegliedert. Jeder Block schliesst einen Teil
des Tages ab und setzt nur den Stoff bis zu diesem Teil voraus. Jede Aufgabe
ist für sich lösbar.

## Block 1: nach Teil 1 (Architektur & Grundlagen)

| Aufgabe | Format | Richtzeit | Sozialform | Zahlen aus | Datei |
|---|---|---|---|---|---|
| Cluster-Vorschlag prüfen | Schätzung, Fehlersuche | 15 min | einzeln, dann zu zweit | `shop/`, `altsystem/`, `referenz/wechselkurs_gbp_2025.json` | [uebung-1_cluster-vorschlag-pruefen.md](uebung-1_cluster-vorschlag-pruefen.md) |
| Beschlüsse einordnen | Zuordnung, ADR ergänzen | 15 min | zu zweit | `lager/`, `shop/` | [uebung-1_beschluesse-einordnen.md](uebung-1_beschluesse-einordnen.md) |

## Block 2: nach Teil 2 (Cloud, Ökonomie, Landing Zone)

| Aufgabe | Format | Richtzeit | Sozialform | Zahlen aus | Datei |
|---|---|---|---|---|---|
| Dashboard vorberechnen | Schätzung, Plausibilisierung | 15 min | zu zweit | `shop/` | [uebung-2_dashboard-vorberechnen.md](uebung-2_dashboard-vorberechnen.md) |
| Vorfälle zuordnen | Zuordnung im Raster | 15 min | einzeln, Abgleich im Plenum | `crm/`, `lager/` | [uebung-2_vorfaelle-zuordnen.md](uebung-2_vorfaelle-zuordnen.md) |

## Block 3: nach Teil 3 (Speicherform)

| Aufgabe | Format | Richtzeit | Sozialform | Zahlen aus | Datei |
|---|---|---|---|---|---|
| Löschbegehren umsetzen | Fall mit Entscheidung, Reihenfolge | 15 min | zu zweit | `crm/`, `shop/`, `retoure/`, `web/` | [uebung-3_loeschbegehren.md](uebung-3_loeschbegehren.md) |
| Leseweg vorhersagen | Vorhersage | 15 min | einzeln, dann zu zweit | `lager/` | [uebung-3_leseweg-vorhersagen.md](uebung-3_leseweg-vorhersagen.md) |

## Block 4: nach Teil 4 (Architekturmuster)

| Aufgabe | Format | Richtzeit | Sozialform | Zahlen aus | Datei |
|---|---|---|---|---|---|
| Zonenplan prüfen | Fehlersuche, Zuordnung | 10 min | zu zweit | `shop/`, `web/`, `crm/`, `referenz/` | [uebung-4_zonenplan-pruefen.md](uebung-4_zonenplan-pruefen.md) |
| Zielarchitektur skizzieren | Skizze mit Begründung | 30 min, danach Vergleich im Plenum | Gruppen zu drei, A3 | ganzer Kursstand | [uebung-4_zielarchitektur-skizzieren.md](uebung-4_zielarchitektur-skizzieren.md) |
| ADR-Entwürfe vergleichen | Vergleich zweier Lösungen | 10 min | dieselben Gruppen | `lager/`, ganzer Kursstand | [uebung-4_adr-entwuerfe-vergleichen.md](uebung-4_adr-entwuerfe-vergleichen.md) |

Die Skizze der Zielarchitektur wird aufbewahrt und an Tag 8 der gebauten
Plattform gegenübergestellt.

## Zahlen selbst nachrechnen

Ab Tag 5 können Sie jede Zahl dieser Aufgaben und Lösungen mit dem Skript
`Lösungen/tag03_computing_cloud/check_figures.py` nachrechnen. Aus dem
Hauptordner des Repositorys:

    uv run python "Lösungen/tag03_computing_cloud/check_figures.py"
