# Zonenplan prüfen

Zu zweit, 7 Minuten, danach 3 Minuten im Plenum.

## Ausgangslage

Der erste Ladelauf über das ganze Geschäftsjahr 2025 hat fünf Auffälligkeiten
gezeigt, und die Logistik hat eine neue Auswertung bestellt. Ein Kollege hat
notiert, wie das Datenteam damit umgehen soll. Bevor der Plan umgesetzt wird,
prüfen Sie ihn gegen die Regeln der Zonen.

## Unterlagen

### Regeln der Zonen

| Zone | Regel |
|---|---|
| Bronze | Lieferungen unverändert, mit Herkunft (Datei, Ladezeitpunkt) |
| Silver | bereinigt, typisiert, dedupliziert und konformiert, aber nicht verdichtet; jede Regel gilt einmal für alle Nutzungen |
| Gold | verdichtet je Zweck, etwa je Bericht oder Modell; keine Bereinigung |

### Plan des Kollegen

| Nr. | Auffälligkeit oder Anforderung | geplante Behandlung | Zone |
|---:|---|---|---|
| 1 | Die Tagesdatei `bestellung_2025-02-12.csv` hat 0 Byte. Zu den 124 Positionen dieses Tages fehlen die Bestellungen. | leere Datei löschen, damit der Ladelauf nicht abbricht | Bronze |
| 2 | 12 Bestellpositionen haben ein Dezimalkomma im Einzelpreis. | diese Zeilen im Umsatzbericht weglassen | Gold |
| 3 | 1'500 Web-Events sind doppelt geliefert. | Dubletten über `event_id` entfernen | Silver |
| 4 | 250 Web-Events liegen nach dem Ladeschnitt vom 1.1.2026, 0.00 Uhr. | beim Laden verwerfen | Bronze |
| 5 | 1'495 Bestellungen haben eine Kundennummer ohne Stammsatz im CRM. | einem Platzhalter-Kunden zuordnen und dem CRM melden | Silver |
| 6 | Die Logistik will für ihren Monatsbericht den Bestand je Lager am letzten Tag jedes Monats. | den Tagesbestand je Lager und Monatsende verdichten | Gold |

## Aufgabe

1. Welche Zeilen verletzen eine Zonenregel? Geben Sie für diese die richtige
   Zone und die richtige Behandlung an.
2. Wird Zeile 2 so umgesetzt, weist der Umsatzbericht 4'298'437.86 CHF aus. Ein
   anderer Gold-Bericht über dieselben Bestellungen zeigt 4'299'423.38 CHF.
   Woher kommt die Differenz?
3. Welche Zone und welcher Modellierungsansatz passen zu den drei Anforderungen?
   Zur Wahl stehen 3NF, Data Vault, dimensional und One Big Table.
   - (a) Datengrundlage für ein Prognosemodell mit 200 Merkmalen je Kunde
   - (b) Nachweis gegenüber der Revision, welcher Wert wann aus welcher Quelle
     kam
   - (c) Umsatz je Kategorie und Monat für die Geschäftsleitung

> [!TIP]
> Tipps und Lösung: [Lösungen/tag03_computing_cloud/uebung-4_zonenplan-pruefen.md](../Lösungen/tag03_computing_cloud/uebung-4_zonenplan-pruefen.md)
