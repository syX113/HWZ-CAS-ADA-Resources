# Befunde einordnen

| Format | Richtzeit | Sozialform |
|---|---|---|
| offene Analysefrage | 10 Minuten | Zweiergruppen |

## Ausgangslage

Die Leiterin Data & Analytics hat die Ergebnisse des Profilings über den Kursstand 2025 erhalten. Bevor sie Aufwand plant, will sie wissen: Welche Befunde sind Mängel, für welchen Zweck stören sie, und wo setzt man an?

## Material

- **B1:** 224'342 von 828'407 Web-Events (27.1 %) haben keine kunde_id. Alle stammen von Besuchern, die in keinem Event eine kunde_id tragen: 99'570 von 143'698 Besuchern.
- **B2:** 141 Bestellpositionen verweisen auf keine gültige Bestellung. 123 davon gehören zu 92 Bestellungen vom 12.2.2025; die Bestelldatei dieses Tages ist leer (0 Byte). 18 tragen Bestellnummern ab B99; die Bestellnummern reichen sonst bis B0125224.
- **B3:** 12 Einzelpreise stehen mit Dezimalkomma in der Datei, etwa «19,67». Werden diese Zeilen verworfen statt korrigiert, fehlen 985.52 im Umsatz.
- **B4:** Im Retourenbericht erscheint der Grund G1 als «Gr��e passt nicht». Die Datei ist in Latin-1 kodiert, die Pipeline liest UTF-8.
- **B5:** Kunde K035469 hat den Ort Beijing und die Region Shanghai. Von 2'056 Kunden mit Ort Beijing tragen 206 die Region Beijing und 277 die Region Shanghai.

## Aufgabe

1. Je Befund: Ist er ein Mangel? Für welchen Zweck stört er, für welchen nicht? Welche Dimension ist betroffen: Completeness, Uniqueness, Timeliness, Validity, Accuracy oder Consistency?
2. Je Befund: Greift Prävention, Erkennung oder Korrektur, und wo: an der Quelle, in der Pipeline oder im Bericht?
3. Formulieren Sie für einen Befund eine Qualitätsvorgabe mit Messgrösse, Schwelle, Reaktion und Zuständigkeit.

## Ergebnis

Tabelle mit fünf Zeilen und eine Vorgabe.

> [!TIP]
> Tipps und Lösung: [Lösungen/tag04_architektur_governance/uebung-2_befunde-einordnen.md](../Lösungen/tag04_architektur_governance/uebung-2_befunde-einordnen.md)
