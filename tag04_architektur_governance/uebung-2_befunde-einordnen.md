# Befunde einordnen

Zu zweit, 10 Minuten.

## Ausgangslage

Das Datenteam hat den Datenbestand 2025 profiliert und fünf Befunde notiert. Die Leiterin Data & Analytics plant am Montag den Aufwand für das nächste Quartal. Vorher will sie wissen, welche Befunde echte Mängel sind, für welchen Zweck sie stören und wo man ansetzt.

## Unterlagen

Die fünf Befunde aus dem Profiling:

- **B1:** 12 Einzelpreise stehen mit Dezimalkomma in der Datei, etwa «19,67». Werden diese Zeilen verworfen statt korrigiert, fehlen 985.52 im Umsatz.
- **B2:** 224'342 von 828'407 Web-Events (27.1 %) haben keine kunde_id. Alle stammen von Besuchern, die in keinem Event eine kunde_id tragen: 99'570 von 143'698 Besuchern.
- **B3:** Kunde K035469 hat den Ort Beijing und die Region Shanghai. Von 2'056 Kunden mit Ort Beijing tragen 206 die Region Beijing und 277 die Region Shanghai.
- **B4:** 141 Bestellpositionen verweisen auf keine gültige Bestellung. 123 davon gehören zu 92 Bestellungen vom 12.2.2025; die Bestelldatei dieses Tages ist leer (0 Byte). 18 tragen Bestellnummern ab B99; die Bestellnummern reichen sonst bis B0125224.
- **B5:** Im Retourenbericht erscheint der Grund G1 als «Gr��e passt nicht». Die Datei ist in Latin-1 kodiert, die Pipeline liest sie als UTF-8.

## Aufgabe

1. Ist der Befund ein Mangel? Nennen Sie einen Zweck, für den er stört, und einen, für den er nicht stört.
2. Welche Dimension ist betroffen: Completeness, Uniqueness, Timeliness, Validity, Accuracy oder Consistency?
3. Wo setzen Sie an? Wählen Sie Prävention, Erkennung oder Korrektur und den Ort: an der Quelle, in der Pipeline oder im Bericht.
4. Formulieren Sie für einen der Befunde eine Qualitätsvorgabe mit Messgrösse, Schwelle, Reaktion und Zuständigkeit.

Beantworten Sie die Fragen 1 bis 3 für jeden Befund in einer Tabelle mit fünf Zeilen, und schreiben Sie die Vorgabe darunter.

> [!TIP]
> Tipps und Lösung: [Lösungen/tag04_architektur_governance/uebung-2_befunde-einordnen.md](../Lösungen/tag04_architektur_governance/uebung-2_befunde-einordnen.md)
