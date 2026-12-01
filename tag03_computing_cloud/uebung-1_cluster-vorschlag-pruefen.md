# Cluster-Vorschlag prüfen

Schätzung und Fehlersuche · 15 Minuten (10 einzeln, 5 zu zweit)

## Situation

Der Monatsbericht Umsatz läuft jeden Morgen rund eine Minute. Die Leiterin
Controlling findet das zu langsam und schlägt einen Rechencluster vor. Bevor
der Vorschlag ins Budget geht, soll das Datenteam ihn prüfen.

## So arbeitet der Bericht heute

- Er liest die 730 Tagesdateien von Bestellungen und Bestellpositionen
  (zusammen 6.4 MB) einzeln aus dem Object Storage.
- Er fragt den Wechselkurs GBP/CHF beim Kursdienst für jeden Tag des Jahres
  einzeln ab: 365 Aufrufe.
- Er liest den Export des Altsystems: eine gzip-Datei, 7.2 MB gepackt,
  45.0 MB entpackt, 516'384 Rechnungszeilen.
- Er verdichtet alles auf Monatswerte. Das Rechnen allein dauert auf einem
  Laptop unter einer Sekunde.
- Alle Schritte laufen nacheinander auf einer virtuellen Maschine.

Länderanteile im Export des Altsystems (Anteil der Zeilen): United Kingdom
91.3 %, Germany 1.8 %, France 1.6 %, EIRE 1.5 %, die übrigen 34 Länderangaben
zusammen 3.8 %.

Annahme für die Schätzung: Jeder Zugriff über das Netz (eine Datei öffnen,
einen Kurs abfragen) wartet rund 0.05 Sekunden, bis das erste Byte ankommt.

## Nachricht der Leiterin Controlling

> Der Bericht ist zu langsam. Mein Vorschlag:
>
> (a) Wir mieten einen Cluster mit 20 Rechnern. Dann läuft der Bericht
> 20-mal schneller.
>
> (b) Den Export des Altsystems teilen wir nach Ländern auf, damit die
> 20 Rechner parallel daran arbeiten.
>
> (c) Die Kurse holen wir weiterhin Tag für Tag. Das sind kleine Abfragen,
> die kosten nichts.
>
> (d) Der eigentliche Engpass ist die gepackte Datei des Altsystems.

## Ihre Aufgabe

1. Schätzen Sie: Wie viele Zugriffe über das Netz macht der Bericht, und wie
   viele Sekunden davon sind reines Warten? Wofür braucht der Bericht seine
   Minute?
2. Beurteilen Sie die Aussagen (a) bis (d): zutreffend oder nicht, mit je
   einem Satz Begründung.
3. Schlagen Sie vor, was das Datenteam statt des Clusters ändert. Schätzen
   Sie die neue Wartezeit.

## Ergebnis

Rechnung zu 1, je eine Zeile zu (a) bis (d), ein Vorschlag mit geschätzter
Wartezeit.
