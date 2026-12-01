# Tag 4: Data Architecture und Governance

Übungen zum Kursstand 2025. Alle Aufgaben werden auf Papier oder am Whiteboard gelöst, in Zweier- oder Dreiergruppen. Es wird kein Code geschrieben. Die Zahlen in den Aufgaben sind aus `daten/` berechnet; Sie müssen die Dateien nicht öffnen.

## Start

1. Aufgabe öffnen, Situation und Fragen lesen.
2. In der Gruppe bearbeiten und das Ergebnis festhalten.
3. Erst danach die Lösung öffnen: gleicher Dateiname unter [`Lösungen/tag04_architektur_governance/`](../Lösungen/tag04_architektur_governance/). Grössere Lösungen haben Tipp 1, Tipp 2 und die Lösung, jeweils zum Aufklappen.

## Übungsblock 1: Modelle, Schlüssel, Begriffe

Stoff des Vormittags. Die ersten zwei Aufgaben bilden Übung A nach der Mittagspause (45 Minuten mit Besprechung). Die übrigen drei sind Kurzaufgaben im Lauf des Vormittags.

| Aufgabe | Format | Richtzeit | Daten | Datei |
|---|---|---|---|---|
| Reparaturservice modellieren | Skizze, ER-Modell in Krähenfussnotation | 25 min | Anforderungstext in der Aufgabe | [uebung-1_reparaturservice-modellieren.md](uebung-1_reparaturservice-modellieren.md) |
| Zwei Entwürfe vergleichen | zwei Lösungen vergleichen | 10 min | zwei Modelle in der Aufgabe | [uebung-1_zwei-entwuerfe-vergleichen.md](uebung-1_zwei-entwuerfe-vergleichen.md) |
| Schlüssel prüfen | Vorhersage, dann Prüfung an Messwerten | 15 min | Messwerte aus `crm/`, `altsystem/`, `lager/`, `web/` | [uebung-1_schluessel-pruefen.md](uebung-1_schluessel-pruefen.md) |
| Kardinalitäten an den Daten prüfen | Zahl plausibilisieren, Vorhersage | 10 min | Befunde aus `shop/`, `crm/`, `pim/`, `lager/` | [uebung-1_kardinalitaeten-pruefen.md](uebung-1_kardinalitaeten-pruefen.md) |
| Sitzung definieren | Lücke im Gerüst, Einordnung | 10 min | Ausschnitte aus `web/` | [uebung-1_sitzung-definieren.md](uebung-1_sitzung-definieren.md) |

## Übungsblock 2: Governance, Schutz, Qualität

Stoff des Nachmittags. Die ersten zwei Aufgaben bilden Übung B am Ende des Tages (20 Minuten). Die übrigen drei sind Kurzaufgaben im Lauf des Nachmittags.

| Aufgabe | Format | Richtzeit | Daten | Datei |
|---|---|---|---|---|
| Vorfälle zuordnen | Fehlersuche in einem Entwurf | 12 min | vier Vorfälle in der Aufgabe | [uebung-2_vorfaelle-zuordnen.md](uebung-2_vorfaelle-zuordnen.md) |
| Vereinbarung für den Bestand «Kunde» | Entwurf prüfen, Lücken ergänzen | 8 min | Fakten aus `crm/` und `shop/` | [uebung-2_vereinbarung-kunde.md](uebung-2_vereinbarung-kunde.md) |
| Befunde einordnen | offene Analysefrage | 10 min | fünf Befunde in der Aufgabe | [uebung-2_befunde-einordnen.md](uebung-2_befunde-einordnen.md) |
| Golden Record für Kunden | Fall mit Entscheidung | 12 min | Auszüge aus `crm/` | [uebung-2_golden-record.md](uebung-2_golden-record.md) |
| Umsatz je Land freigeben | Fall mit Entscheidung | 8 min | Auszug aus `altsystem/` | [uebung-2_umsatz-je-land-freigeben.md](uebung-2_umsatz-je-land-freigeben.md) |

## Zahlen nachrechnen

Alle Zahlen in Aufgaben und Lösungen lassen sich im Repository-Ordner nachrechnen:

```bash
.venv/bin/python "Lösungen/tag04_architektur_governance/check_figures.py"
```
