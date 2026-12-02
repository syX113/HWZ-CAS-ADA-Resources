# Tag 4: Data Architecture & Governance

Die Übungen dieses Tages arbeiten mit dem Datenbestand 2025 und werden auf Papier oder
am Whiteboard gelöst, zu zweit oder zu dritt. Es wird kein Code geschrieben. Die Zahlen
in den Aufgaben sind aus `daten/` berechnet; Sie müssen die Dateien nicht öffnen. Wie die
Quellen über ihre Keys zusammenhängen, zeigt der Abschnitt
[Zusammenhänge](../daten/LIESMICH.md#zusammenhänge) im Datenbestand.

## Ablauf

Der Tag hat vier Teile: 1 Bedeutung & Modell, 2 Konzeptionelle Modellierung,
3 Übung A & Modellierungsansätze, 4 Governance & Datenqualität. Jede Aufgabe lässt sich
für sich lösen. Arbeitsform und Zeit stehen in der ersten Zeile der Aufgabe.

| Nr. | Aufgabe | Worum es geht | Zeit | nach Teil |
|---:|---|---|---|---|
| 1 | [Kardinalitäten an den Daten prüfen](uebung-1_kardinalitaeten-pruefen.md) | Regeln aus dem Fachgespräch prüfen und eine falsche Summe erklären | 10 Minuten | 2 Konzeptionelle Modellierung |
| 2 | [Keys prüfen](uebung-1_keys-pruefen.md) | Vorschläge für Primary Keys beurteilen, bevor sie deklariert werden | 15 Minuten | 2 Konzeptionelle Modellierung |
| 3 | [Session definieren](uebung-1_session-definieren.md) | Zwei korrekte Zahlen erklären und den Glossareintrag füllen | 10 Minuten | 2 Konzeptionelle Modellierung |
| 4 | [Reparaturservice modellieren](uebung-1_reparaturservice-modellieren.md) | Einen neuen Geschäftsbereich als ER-Modell entwerfen | 25 Minuten | 3 Übung A & Modellierungsansätze |
| 5 | [Zwei Entwürfe vergleichen](uebung-1_zwei-entwuerfe-vergleichen.md) | Zwei Offerten an den Fragen der Leiterin prüfen | 10 Minuten, danach 10 Minuten im Plenum | 3 Übung A & Modellierungsansätze |
| 6 | [Golden Record für Kunden](uebung-2_golden-record.md) | Drei offene Fälle aus den CRM-Abzügen entscheiden | 12 Minuten | 4 Governance & Datenqualität |
| 7 | [Umsatz je Land freigeben](uebung-2_umsatz-je-land-freigeben.md) | Eine Tabelle für das Intranet einstufen und freigeben | 8 Minuten | 4 Governance & Datenqualität |
| 8 | [Befunde einordnen](uebung-2_befunde-einordnen.md) | Fünf Befunde aus dem Profiling beurteilen, bevor Aufwand geplant wird | 10 Minuten | 4 Governance & Datenqualität |
| 9 | [Zuständigkeitstabelle prüfen](uebung-2_vorfaelle-zuordnen.md) | Eine Zuständigkeitstabelle vor dem Beschluss prüfen | 12 Minuten | 4 Governance & Datenqualität |
| 10 | [Vereinbarung für den Bestand «Kunde»](uebung-2_vereinbarung-kunde.md) | Den Entwurf einer Liefervereinbarung prüfen und ergänzen | 8 Minuten, danach 10 Minuten im Plenum | 4 Governance & Datenqualität |

Übung A besteht aus den Aufgaben 4 und 5 und dauert 45 Minuten, davon 10 Minuten
Auflösung im Plenum. Übung B besteht aus den Aufgaben 9 und 10 und dauert 30 Minuten.
Die Gruppen erhalten beide Aufgaben zugleich, danach folgen 10 Minuten Auflösung. Die
übrigen Aufgaben folgen direkt auf das Kapitel, dessen Stoff sie voraussetzen. Nur
«Golden Record für Kunden» steht am Anfang von Teil 4 und wendet Master Data aus Teil 2
an. Einige kurze Aufgaben stehen nur auf den Folien und haben keine Datei.

## Arbeiten mit den Lösungen

> [!TIP]
> Tipps und Lösungen mit gleichem Dateinamen liegen in
> `Lösungen/tag04_architektur_governance/`; jede Aufgabe verlinkt ihre Lösung.
> Wie die Hilfen aufgebaut sind, steht unter
> [Arbeiten mit Lösungen](../README.md#arbeiten-mit-lösungen).

Alle Zahlen in Aufgaben und Lösungen rechnet ein Skript aus `daten/` nach, auch die
Zahlen der Kurzaufgaben, die nur auf den Folien stehen. Es braucht das Virtual
Environment aus [Einrichten für die Tage 5 und 6](../README.md#einrichten-für-die-tage-5-und-6)
und läuft im Repository-Ordner weniger als eine Minute:

```bash
.venv/bin/python "Lösungen/tag04_architektur_governance/check_figures.py"
```

Für jede Zahl erscheint `OK` oder `Abweichung`, am Ende eine Zusammenfassung.
