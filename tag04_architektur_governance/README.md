# Tag 4: Data Architecture & Governance

Übungen zum Kursstand 2025, gelöst auf Papier oder am Whiteboard in Zweier- oder
Dreiergruppen. Es wird kein Code geschrieben. Die Zahlen in den Aufgaben sind aus
`daten/` berechnet; Sie müssen die Dateien nicht öffnen. Wie die Quellen über ihre
Keys zusammenhängen, zeigt der Abschnitt
[Zusammenhänge](../daten/LIESMICH.md#zusammenhänge) im Datenbestand.

## Ablauf

Der Tag hat vier Teile: 1 Bedeutung & Modell, 2 Konzeptionelle Modellierung,
3 Übung A & Modellierungsansätze, 4 Governance & Datenqualität. Jede Aufgabe ist für sich
lösbar; die Sozialform steht in der Aufgabe.

| Nr. | Aufgabe | Format | Richtzeit | nach Teil |
|---:|---|---|---|---|
| 1 | Kurzaufgabe: [Kardinalitäten an den Daten prüfen](uebung-1_kardinalitaeten-pruefen.md) | Zahl plausibilisieren, Vorhersage | 10 min | 2 Konzeptionelle Modellierung |
| 2 | Kurzaufgabe: [Keys prüfen](uebung-1_keys-pruefen.md) | Vorhersage, dann Prüfung an Messwerten | 15 min | 2 Konzeptionelle Modellierung |
| 3 | Kurzaufgabe: [Session definieren](uebung-1_session-definieren.md) | Lücke im Gerüst ergänzen, Einordnung | 10 min | 2 Konzeptionelle Modellierung |
| 4 | Übung A: [Reparaturservice modellieren](uebung-1_reparaturservice-modellieren.md) | Skizze, ER-Modell in Crow's-Foot-Notation | 25 min | 3 Übung A & Modellierungsansätze |
| 5 | Übung A: [Zwei Entwürfe vergleichen](uebung-1_zwei-entwuerfe-vergleichen.md) | zwei Lösungen vergleichen, Entscheidung | 10 min | 3 Übung A & Modellierungsansätze |
| 6 | Kurzaufgabe: [Golden Record für Kunden](uebung-2_golden-record.md) | Fall mit Entscheidung | 12 min | 4 Governance & Datenqualität |
| 7 | Kurzaufgabe: [Umsatz je Land freigeben](uebung-2_umsatz-je-land-freigeben.md) | Fall mit Entscheidung | 8 min | 4 Governance & Datenqualität |
| 8 | Kurzaufgabe: [Befunde einordnen](uebung-2_befunde-einordnen.md) | offene Analysefrage | 10 min | 4 Governance & Datenqualität |
| 9 | Übung B: [Vorfälle zuordnen](uebung-2_vorfaelle-zuordnen.md) | Fehlersuche in einem Entwurf | 12 min | 4 Governance & Datenqualität |
| 10 | Übung B: [Vereinbarung für den Bestand «Kunde»](uebung-2_vereinbarung-kunde.md) | Entwurf prüfen, Lücken ergänzen | 8 min | 4 Governance & Datenqualität |

Übung A dauert 45 Minuten: 35 Minuten Arbeit in Dreiergruppen und zusammen
10 Minuten Auflösung im Plenum. Übung B dauert 30 Minuten: 20 Minuten Arbeit in Zweiergruppen,
beide Aufgaben zugleich, danach 10 Minuten Auflösung. Die Kurzaufgaben folgen direkt
auf das Kapitel, dessen Stoff sie voraussetzen. Ausnahme ist «Golden Record für Kunden»:
Sie eröffnet Teil 4 und wendet Master Data aus Teil 2 an.

## Arbeiten mit den Lösungen

> [!TIP]
> Tipps und Lösungen mit gleichem Dateinamen liegen in
> [Lösungen/tag04_architektur_governance/](../Lösungen/tag04_architektur_governance/).
> Wie die Hilfen aufgebaut sind, steht unter
> [Arbeiten mit Lösungen](../README.md#arbeiten-mit-lösungen).

Alle Zahlen in Aufgaben und Lösungen rechnet ein Skript aus `daten/` nach. Es
braucht das Virtual Environment aus
[Einrichten für die Tage 5 und 6](../README.md#einrichten-für-die-tage-5-und-6) und
läuft im Repository-Ordner, etwa eine Minute:

```bash
.venv/bin/python "Lösungen/tag04_architektur_governance/check_figures.py"
```

Je Zahl erscheint `OK` oder `Abweichung`, am Ende eine Zusammenfassung.
