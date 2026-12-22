# Monatsbericht beschleunigen

Zuerst allein, dann zu zweit, 15 Minuten.

## Ausgangslage

Das Controlling erstellt den Monatsbericht Umsatz mit einem Skript des
Datenteams. Im Monatsabschluss lässt es den Bericht nach jeder Korrektur neu
laufen, an manchen Tagen zwanzigmal, und jeder Lauf dauert rund eine Minute. Die
Leiterin Controlling will deshalb einen Rechencluster beantragen und bittet das
Datenteam um eine Einschätzung. Das Datenteam hat dafür das Protokoll eines
Laufs ausgewertet.

## Unterlagen

### Mail der Leiterin Controlling

> Der Monatsbericht ist im Abschluss viel zu langsam. Ich möchte für das nächste
> Budget einen Cluster mit 20 Rechnern beantragen. Können Sie mir bis Freitag
> sagen, ob das etwas bringt?

### Protokoll eines Laufs

Der Bericht liest die Daten des ganzen Jahres 2025 und verdichtet sie auf
Monatswerte in CHF. Die Schritte laufen nacheinander auf einer virtuellen
Maschine mit 4 Kernen und 16 GB Memory.

| Schritt | Zugriffe | Daten | Dauer |
|---|---:|---|---:|
| Tagesdateien lesen | 730 | 6.4 MB | 37 s |
| Kurse abfragen | 365 | je Aufruf ein Kurs | 18 s |
| Export des Altsystems lesen | 1 | 7.2 MB gepackt, 45.0 MB entpackt | 1 s |
| Monatswerte berechnen | 0 | | unter 1 s |
| Total | 1'096 | | rund 57 s |

- Tagesdateien: je Tag eine Datei mit Bestellungen und eine mit
  Bestellpositionen, eine nach der anderen aus dem Object Storage gelesen.
- Kurse: Wechselkurs GBP/CHF, für jeden Tag des Jahres ein eigener Aufruf der
  Kurs-API.
- Export des Altsystems: eine einzige gzip-Datei mit 516'384 Rechnungszeilen.

### Länderangaben im Export des Altsystems

| Länderangabe | Anteil der Zeilen |
|---|---:|
| United Kingdom | 91.3 % |
| Germany | 1.8 % |
| France | 1.6 % |
| EIRE | 1.5 % |
| übrige 34 Länderangaben | 3.8 % |

### Aussagen aus der Besprechung

In der Besprechung mit dem Controlling fallen sechs Aussagen:

- (a) «Fassen wir die Tagesdateien zu Monatsdateien zusammen, liest der Bericht
  dieselben Daten mit 24 statt 730 Zugriffen.»
- (b) «Mit 20 Rechnern läuft der Bericht 20-mal schneller.»
- (c) «Die Kurse holen wir weiter Tag für Tag. Solche kleinen Aufrufe kosten
  fast nichts.»
- (d) «Alle Daten, die der Bericht liest, passen entpackt in das Memory der
  heutigen Maschine.»
- (e) «Teilen wir den Export des Altsystems nach Ländern auf, arbeiten die 20
  Rechner etwa gleich viel.»
- (f) «Liest der Bericht 20 Tagesdateien gleichzeitig statt nacheinander, wartet
  er auch ohne zusätzliche Rechner viel kürzer.»

## Aufgabe

1. Wofür braucht der Bericht seine Minute? Lesen Sie am Protokoll ab, welche
   Ressource die Laufzeit bestimmt: CPU, Memory, Storage oder Network. Woran
   erkennen Sie das?
2. Welche der Aussagen (a) bis (f) treffen zu? Notieren Sie zu jeder kurz, warum
   oder warum nicht.
3. Entwerfen Sie die Antwort an die Leiterin Controlling in drei bis vier
   Sätzen: Was empfiehlt das Datenteam statt des Clusters, und was ändert sich
   für das Controlling?

> [!TIP]
> Tipps und Lösung: [Lösungen/tag03_computing_cloud/uebung-1_monatsbericht-beschleunigen.md](../Lösungen/tag03_computing_cloud/uebung-1_monatsbericht-beschleunigen.md)
