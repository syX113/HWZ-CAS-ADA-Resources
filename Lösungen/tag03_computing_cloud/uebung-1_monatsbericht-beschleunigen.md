# Monatsbericht beschleunigen

Aufgabe: [tag03_computing_cloud/uebung-1_monatsbericht-beschleunigen.md](../../tag03_computing_cloud/uebung-1_monatsbericht-beschleunigen.md)

<details>
<summary><strong>Tipp 1</strong></summary>

Vergleichen Sie im Protokoll die Tagesdateien mit dem Export des Altsystems.
Welcher Schritt bewegt mehr Daten, und welcher dauert länger?

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Jeder Zugriff über das Network wartet zuerst auf die Antwort, egal wie klein die
Datei ist. Für die Aussagen helfen die Folien zu Latenz und Throughput, zu
Amdahl und Gunther und zu Skew und Small Files.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Wofür der Bericht seine Minute braucht

Der Bericht wartet fast die ganze Zeit auf das Network. 730 Tagesdateien und 365
Kursabfragen brauchen zusammen 55 der rund 57 Sekunden. Jeder dieser Zugriffe
wartet rund 0.05 Sekunden auf die Antwort, auch wenn er nur wenige KB holt, und
sie laufen alle nacheinander.

Dass es an der Zahl der Zugriffe liegt, zeigt der Vergleich im Protokoll: Der
Export des Altsystems ist mit 7.2 MB grösser als alle Tagesdateien zusammen (6.4
MB) und ist trotzdem in einer Sekunde gelesen statt in 37. Es fehlt also nicht
an Throughput, die Latenz je Zugriff bestimmt die Laufzeit.

Die übrigen Ressourcen sind kaum belastet. Das Rechnen auf der CPU dauert weniger
als eine Sekunde, im Memory liegen rund 51 MB von 16 GB, und der Storage liefert
die 7.2 MB des Exports ohne Mühe in einem Zug.

### Die Aussagen (a) bis (f)

(a), (d) und (f) treffen zu.

- (a) trifft zu. Zwölf Monatsdateien für Bestellungen und zwölf für Positionen
  enthalten dieselben Daten wie die 730 Tagesdateien, und der Bericht wartet noch
  24-mal (Small Files). Die gelieferten Tagesdateien bleiben erhalten; die
  Monatsdateien entstehen jede Nacht als zusätzliche Ablage für den Bericht.
- (b) trifft nicht zu. Der Bericht rechnet kaum. Ein Cluster könnte zwar die
  Zugriffe auf mehrere Rechner verteilen, aber der Export bleibt eine unteilbare
  Datei, Start und Koordination der Rechner kosten Zeit, und das Ergebnis muss
  wieder zusammengeführt werden. Der Gewinn bleibt weit unter 20 (Amdahl,
  Gunther). Gleichzeitige Zugriffe einer einzigen Maschine wirken gleich gut,
  siehe (f).
- (c) trifft nicht zu. Jeder Aufruf wartet auf seine Antwort, auch ein kleiner.
  Die 365 Aufrufe brauchen 18 Sekunden, fast ein Drittel des Laufs. Ein Aufruf
  für die Kurse des ganzen Jahres braucht einen Bruchteil einer Sekunde.
  Vergangene Kurse ändern sich zudem nicht mehr und lassen sich einmal holen und
  ablegen.
- (d) trifft zu. Die Tagesdateien mit 6.4 MB und der entpackte Export mit 45.0 MB
  ergeben rund 51 MB, die Maschine hat 16 GB Memory. Wegen der Datenmenge braucht
  es keine zusätzlichen Rechner.
- (e) trifft nicht zu. 91.3 % der Zeilen haben die Länderangabe United Kingdom.
  Ein Rechner erhielte fast die ganze Arbeit, die anderen wären rasch fertig und
  würden warten (Skew); schneller würde es höchstens um das 1.1-Fache. Der Export
  ist ausserdem eine gzip-Datei, die sich nicht in Teilen lesen lässt, und er
  braucht ohnehin nur eine Sekunde.
- (f) trifft zu. Throughput = gleichzeitige Requests ÷ Latenz (Little). Mit 20
  gleichzeitigen Zugriffen kommen in derselben Zeit 20-mal mehr Dateien an. Aus
  37 Sekunden werden rund 2, auf derselben Maschine.

### Antwort an die Leiterin Controlling

Ein möglicher Entwurf:

> Ein Cluster würde den Monatsbericht kaum beschleunigen. Der Bericht rechnet
> weniger als eine Sekunde und wartet den Rest der Minute auf über tausend
> einzelne Abrufe von Dateien und Kursen. Wir holen die Kurse künftig mit einem
> Abruf für das ganze Jahr und fassen die Tagesdateien jede Nacht zu
> Monatsdateien zusammen. Damit läuft der Bericht auf der heutigen Maschine in
> wenigen Sekunden, auch im Abschluss, und für das Budget braucht es keinen
> Cluster.

Die Antwort nennt die Ursache, sagt, was das Datenteam ändert, und was das für den
Abschluss heisst. Wörter wie Latenz oder Skew braucht die Leiterin Controlling
dafür nicht.

</details>
