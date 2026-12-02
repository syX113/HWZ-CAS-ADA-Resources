# Vereinbarung für den Bestand «Kunde»

Zu zweit, 8 Minuten, danach 10 Minuten im Plenum für beide Aufgaben der Übung B.

## Ausgangslage

Das CRM-Team und das Plattformteam halten in einer Vereinbarung fest, wie der Bestand «Kunde» künftig geliefert wird. Ein erster Entwurf liegt vor. Er geht nächste Woche an den Data Owner für die Kundendaten. Vorher sollen Sie ihn prüfen und in Stichworten ergänzen. Ausformuliert wird die Vereinbarung später als Data Contract.

## Unterlagen

### Entwurf

| Punkt | Entwurf |
|---|---|
| Verantwortung | CRM-System |
| Grain und Key | Eine Zeile ist eine E-Mail-Adresse. Key: email. |
| Freshness | tägliche Lieferung, Stand des Vortags bis 07.00 Uhr verfügbar |
| Ankündigungsfrist | *(leer)* |
| Qualität | höchstens 0.5 % Bestellungen ohne Kundenstammsatz je Lieferung |

### Fakten aus dem Datenbestand 2025

- Das CRM liefert heute drei Vollabzüge im Jahr: 15.3., 15.7. und 15.11. Vom letzten Abzug bis zum Ladeschnitt am 1.1.2026 vergehen 47 Tage.
- 94'043 Kunden haben 79'600 verschiedene E-Mail-Adressen. 24'027 Kunden teilen ihre Adresse mit anderen.
- Je Abzug kommen 37 bis 39 Kundennummern doppelt vor.
- Anteil der Bestellungen ohne Kundenstammsatz: Januar bis Oktober 0.05 %, November 2.16 %, Dezember 16.50 %.
- Von den 1'495 Bestellungen ohne Kundenstammsatz stammen 1'465 von Kunden, die nach dem 15.11. angelegt wurden. Die übrigen 30 tragen eine Kundennummer ausserhalb des Nummernkreises.
- Bis zum 15.11. gibt es 24 Tage mit je einer solchen fehlerhaften Kundennummer. An 21 dieser Tage liegt ihr Anteil an den Bestellungen des Tages über 0.5 %. Je Monat gerechnet erreichen die fehlerhaften Kundennummern höchstens 0.09 % (Juli).

## Aufgabe

1. Welche Angabe des Entwurfs widerspricht den Fakten? Ersetzen Sie sie.
2. Welche Punkte fehlen oder lassen sich so nicht prüfen? Ergänzen Sie sie so, dass man sie prüfen kann.
3. Hält die Qualitätsvorgabe mit dem heutigen Liefertakt? Und mit der täglichen Lieferung, die der Entwurf vorsieht? Schlagen Sie eine Anpassung vor.

Schreiben Sie die fünf Punkte der Vereinbarung in Ihrer Fassung auf, eine halbe Seite Stichworte genügt.

> [!TIP]
> Tipps und Lösung: [Lösungen/tag04_architektur_governance/uebung-2_vereinbarung-kunde.md](../Lösungen/tag04_architektur_governance/uebung-2_vereinbarung-kunde.md)
