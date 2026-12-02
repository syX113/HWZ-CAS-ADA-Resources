# Kardinalitäten an den Daten prüfen

Zu zweit, 10 Minuten.

## Ausgangslage

Das Controlling hat beim Datenteam den Bericht «Umsatz je Kunde, Kategorie und Lager» bestellt; er soll Ende Januar zum ersten Mal erscheinen. Die Modelliererin hat vier Regeln aus Gesprächen mit dem Fachbereich ins Modell übernommen und am Datenbestand 2025 geprüft. Inzwischen liegt auch ein erster Testbericht vor, und das Controlling hat dazu eine Mail geschickt. Bevor die Modelliererin das Modell freigibt, will sie für jede Regel wissen: Ist die Regel falsch, sind die Daten falsch, oder liegt die Ursache woanders?

## Unterlagen

### R1: Jeder Artikel gehört zu genau einer Kategorie

60 von 29'120 Artikeln haben keine Kategorie (Abteilung Women 37, Men 23). Auf sie entfallen 126 gültige Bestellpositionen mit 8'376.48 Franken Umsatz.

### R2: Jeder Artikel hat an jedem Tag einen Bestand

Der Lagerbestand hat 1'782'501 Zeilen: 4'993 Artikel an je 357 Tagen. Die übrigen 24'127 Artikel kommen an keinem Tag vor. An 8 Tagen fehlen die Daten für alle Artikel. Keine Zeile hat Bestand 0.

### R3: Jede Bestellung gehört zu genau einem Kunden im CRM

1'495 von 58'110 Bestellungen verweisen auf eine Kundennummer, die in keinem der drei CRM-Abzüge vom 15.3., 15.7. und 15.11.2025 steht. 30 davon beginnen mit K9 und sind über das Jahr verteilt. Das CRM vergibt Nummern von K000001 bis K100000.

| Monat | Bestellungen | ohne Stammsatz | Anteil |
|---|---:|---:|---:|
| Januar bis Oktober | 43'260 | 23 | 0.05 % |
| November | 6'820 | 147 | 2.16 % |
| Dezember | 8'030 | 1'325 | 16.50 % |

### R4: Ein Artikel hat einen oder mehrere Preisstände

Die Preishistorie hat 49'429 Preisstände: 13'106 Artikel mit einem, 11'719 mit zwei, 4'295 mit drei Ständen. Jeder Stand hat ein Datum `gueltig_ab`, aber kein Enddatum. Für den Testbericht hat die Modelliererin die 71'633 gültigen Bestellpositionen über `artikel_id` mit der Preishistorie verbunden. Das Ergebnis hat 121'521 Zeilen.

Mail des Controllings vom 8.1.2026:

> Im Testbericht steht für 2025 ein Umsatz von 7'348'742.74 Franken. Unser Kontrollwert für dieselben Bestellpositionen ist 4'299'423.38 Franken. Woher kommt die Differenz?

## Aufgabe

1. Gelten die Regeln R1, R2 und R3 fachlich? Wenn eine Regel nicht gilt: Wie lautet die richtige Kardinalität?
2. Wo eine Regel gilt und die Daten dagegen verstossen: Setzen Sie beim Modell, bei den Daten oder bei der Lieferung an?
3. Erklären Sie dem Controlling in zwei bis drei Sätzen, woher die Differenz im Testbericht kommt.
4. Wie muss der Join mit der Preishistorie lauten, damit jede Position genau einen Preisstand trifft?

Notieren Sie zu jeder Regel ein bis zwei Sätze und dazu die Antwort an das Controlling.

> [!TIP]
> Tipps und Lösung: [Lösungen/tag04_architektur_governance/uebung-1_kardinalitaeten-pruefen.md](../Lösungen/tag04_architektur_governance/uebung-1_kardinalitaeten-pruefen.md)
