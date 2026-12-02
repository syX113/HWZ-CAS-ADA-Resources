# Zonenplan prüfen

| Format | Richtzeit | Sozialform |
|---|---|---|
| Fehlersuche und Zuordnung | 10 Minuten (7 zu zweit, 3 Auswertung) | zu zweit |

## Ausgangslage

Der erste Ladelauf über das ganze Geschäftsjahr 2025 hat sechs Befunde ergeben.
Ein Kollege hat notiert, wie das Team damit umgehen soll. Bevor der Plan
umgesetzt wird, prüfen Sie ihn gegen die Regeln der Zonen.

## Material

### Regeln der Zonen

| Zone | Regel |
|---|---|
| Bronze | Lieferungen unverändert, mit Herkunft (Datei, Ladezeitpunkt) |
| Silver | bereinigt, typisiert, dedupliziert, konformiert; jede Regel gilt einmal für alle Nutzungen |
| Gold | verdichtet je Zweck, etwa je Bericht oder Modell; keine Bereinigung |

### Plan des Kollegen

| Nr. | Befund | geplante Behandlung | Zone |
|---:|---|---|---|
| 1 | Die Tagesdatei `bestellung_2025-02-12.csv` hat 0 Byte. Zu den 124 Positionen dieses Tages fehlen die Bestellungen. | leere Datei löschen, damit der Ladelauf nicht abbricht | Bronze |
| 2 | 12 Bestellpositionen haben ein Dezimalkomma im Einzelpreis. | diese Zeilen im Umsatzbericht weglassen | Gold |
| 3 | 1'500 Web-Events sind doppelt geliefert. | Dubletten über `event_id` entfernen | Silver |
| 4 | 250 Web-Events liegen nach dem Ladeschnitt 1.1.2026 00:00. | beim Laden verwerfen | Bronze |
| 5 | 1'495 Bestellungen tragen eine Kundennummer ohne Stammsatz im CRM. | einem Platzhalter-Kunden zuordnen und dem CRM melden | Silver |
| 6 | An 110 Tagen 2025 gibt es keinen Wechselkurs GBP/CHF. | im Bericht für fehlende Tage den Kurs des Vortags nehmen | Gold |

## Aufgabe

1. Welche Zeilen verletzen eine Zonenregel? Geben Sie für diese die richtige
   Zone und Behandlung an.
2. Wird Zeile 2 so umgesetzt, weist der Umsatzbericht 4'298'437.86 CHF aus. Ein
   anderer Gold-Bericht über dieselben Bestellungen zeigt 4'299'423.38 CHF.
   Woher kommt die Differenz?
3. Ordnen Sie jeder Anforderung eine Zone und einen Modellierungsansatz zu (3NF,
   Data Vault, dimensional, One Big Table):
   - (a) Nachweis gegenüber der Revision, welcher Wert wann aus welcher Quelle
     kam
   - (b) Umsatz je Kategorie und Monat für die Geschäftsleitung
   - (c) Datengrundlage für ein Prognosemodell mit 200 Merkmalen je Kunde

## Ergebnis

Markierte Tabelle mit Korrekturen, ein Satz zur Differenz, drei Zuordnungen.

> [!TIP]
> Tipps und Lösung: [Lösungen/tag03_computing_cloud/uebung-4_zonenplan-pruefen.md](../Lösungen/tag03_computing_cloud/uebung-4_zonenplan-pruefen.md)
