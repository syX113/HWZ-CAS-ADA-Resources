# Kardinalitäten an den Daten prüfen

| Format | Richtzeit | Sozialform |
|---|---|---|
| Zahl plausibilisieren, Vorhersage | 10 Minuten | Zweiergruppen |

## Ausgangslage

Das Controlling lässt ein Modell für den Bericht «Umsatz je Kunde, Kategorie und Lager» erstellen. Die Modelliererin hat vier Kardinalitäten aus Gesprächen mit dem Fachbereich übernommen und den Kursstand 2025 dagegen geprüft. Bevor sie das Modell freigibt, will sie je Befund wissen: Ist die Regel falsch, sind die Daten falsch, oder liegt die Ursache woanders?

## Material

### R1: Jede Bestellung gehört zu genau einem Kunden im CRM

1'495 von 58'110 Bestellungen verweisen auf eine Kundennummer, die in keinem der drei CRM-Abzüge vom 15.3., 15.7. und 15.11.2025 steht. 30 davon beginnen mit K9 und sind über das Jahr verteilt. Das CRM vergibt Nummern von K000001 bis K100000.

| Monat | Bestellungen | ohne Stammsatz | Anteil |
|---|---:|---:|---:|
| Januar bis Oktober | 43'260 | 23 | 0.05 % |
| November | 6'820 | 147 | 2.16 % |
| Dezember | 8'030 | 1'325 | 16.50 % |

### R2: Jeder Artikel gehört zu genau einer Kategorie

60 von 29'120 Artikeln haben keine Kategorie (Abteilung Women 37, Men 23). Auf sie entfallen 126 gültige Bestellpositionen mit 8'376.48 Umsatz.

### R3: Jeder Artikel hat an jedem Tag einen Bestand

Der Lagerbestand hat 1'782'501 Zeilen: 4'993 Artikel an je 357 Tagen. Die übrigen 24'127 Artikel kommen an keinem Tag vor. An 8 Tagen fehlen die Daten für alle Artikel. Keine Zeile hat Bestand 0.

### R4: Ein Artikel hat einen oder mehrere Preisstände

Die Preishistorie hat 49'429 Preisstände: 13'106 Artikel mit einem, 11'719 mit zwei, 4'295 mit drei Ständen. Jeder Stand hat ein Datum `gueltig_ab`, aber kein Enddatum. Für den Bericht verbindet die Modelliererin die 71'633 gültigen Bestellpositionen mit einem Join über `artikel_id` mit der Preishistorie. Vor dem Join beträgt der Umsatz (Menge mal Einzelpreis) 4'299'423.38.

## Aufgabe

1. R1 bis R3: Gilt die Regel fachlich? Wenn ja, was verletzt sie, und wo setzen Sie an: Modell, Daten oder Lieferung? Wenn nein, wie lautet die richtige Kardinalität?
2. R4, Vorhersage: Wie gross ist der Umsatz nach dem Join ungefähr? Schätzen Sie aus den Angaben, bevor Sie weiterlesen.

   <details>
   <summary>Ergebnis des Joins, erst nach der Schätzung öffnen</summary>

   121'521 Zeilen, Umsatz 7'348'742.74.

   </details>

3. Wie muss der Join mit der Preishistorie lauten, damit jede Position genau einen Preisstand trifft?

## Ergebnis

Je Regel ein bis zwei Sätze. Eine Schätzung mit Rechenweg.

> [!TIP]
> Tipps und Lösung: [Lösungen/tag04_architektur_governance/uebung-1_kardinalitaeten-pruefen.md](../Lösungen/tag04_architektur_governance/uebung-1_kardinalitaeten-pruefen.md)
