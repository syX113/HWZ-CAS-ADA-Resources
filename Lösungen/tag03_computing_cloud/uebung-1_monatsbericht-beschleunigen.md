# Monatsbericht beschleunigen

Aufgabe: [tag03_computing_cloud/uebung-1_monatsbericht-beschleunigen.md](../../tag03_computing_cloud/uebung-1_monatsbericht-beschleunigen.md)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Vergleichen Sie im Protokoll die Tagesdateien mit dem Export des Altsystems.
Welcher Schritt bewegt mehr Daten, und welcher dauert länger?

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Jeder Zugriff über das Network wartet zuerst auf die Antwort, egal wie klein die
Datei ist. Für die Aussagen helfen die Folien zu Latenz und Throughput, zu
Amdahl und Gunther und zu Skew und Small Files.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

- Der Bericht wartet fast die ganze Minute auf einzelne Zugriffe über das
  Network. 730 Tagesdateien und 365 Kursabfragen brauchen zusammen 55 der rund
  57 Sekunden, gerechnet wird weniger als eine Sekunde. Die Laufzeit bestimmt
  das Network, genauer die Latenz je Zugriff, nicht die Datenmenge und nicht die
  CPU.
- Die Aussagen (a), (d) und (f) treffen zu, (b), (c) und (e) treffen nicht zu.
- Statt eines Clusters holt das Datenteam die Kurse mit einem Aufruf für das
  ganze Jahr und fasst die Tagesdateien zu Monatsdateien zusammen oder liest sie
  gleichzeitig. Der Bericht läuft dann auf der heutigen Maschine in wenigen
  Sekunden.

### Begründung

#### 1. Wofür die Minute gebraucht wird

Die Tagesdateien enthalten zusammen 6.4 MB und brauchen 37 Sekunden. Der Export
des Altsystems ist mit 7.2 MB grösser und braucht eine Sekunde. Die Dauer hängt
also nicht an der Datenmenge, sondern an der Zahl der Zugriffe. Jeder Zugriff
auf den Object Storage oder die Kurs-API wartet rund 0.05 Sekunden auf die
Antwort, auch wenn er nur wenige KB holt. Bei über tausend Zugriffen
nacheinander ergibt das fast eine Minute.

- CPU: Das Rechnen dauert unter einer Sekunde.
- Memory: Der Bericht hält rund 51 MB, die Maschine hat 16 GB.
- Network: Es bestimmt die Laufzeit, und zwar über die Latenz je Zugriff. Der
  Throughput des Networks ist kaum ausgelastet.

#### 2. Aussagen

| Aussage | Urteil |
|---|---|
| (a) Monatsdateien statt Tagesdateien | trifft zu |
| (b) 20 Rechner, 20-mal schneller | trifft nicht zu |
| (c) Kurse Tag für Tag | trifft nicht zu |
| (d) Daten passen in das Memory | trifft zu |
| (e) Aufteilung nach Ländern | trifft nicht zu |
| (f) 20 Dateien gleichzeitig lesen | trifft zu |

- (a) Zwölf Monatsdateien für Bestellungen und zwölf für Positionen enthalten
  dieselben Daten wie die 730 Tagesdateien. Der Bericht wartet dann 24-mal statt
  730-mal (Small Files). Die gelieferten Tagesdateien bleiben erhalten; die
  Monatsdateien entstehen jede Nacht als zusätzliche Ablage für den Bericht.
- (b) Der Bericht rechnet kaum, er wartet. Ein Cluster könnte die Zugriffe auf
  mehrere Rechner verteilen, aber der Export bleibt eine unteilbare Datei, Start
  und Koordination der Rechner kosten Zeit, und das Ergebnis muss wieder
  zusammengeführt werden. Der Gewinn bleibt weit unter 20 (Amdahl, Gunther).
  Dieselbe Wirkung erreicht eine einzige Maschine mit gleichzeitigen Zugriffen,
  siehe (f).
- (c) Klein heisst nicht schnell. Jeder Aufruf wartet auf seine Antwort, und die
  365 Aufrufe brauchen 18 Sekunden, fast ein Drittel des Laufs. Ein Aufruf für
  die Kurse des ganzen Jahres braucht einen Bruchteil einer Sekunde. Vergangene
  Kurse ändern sich zudem nicht mehr; sie lassen sich einmal holen und ablegen.
- (d) Die Tagesdateien mit 6.4 MB und der entpackte Export mit 45.0 MB ergeben
  zusammen rund 51 MB. Die Maschine hat 16 GB Memory. Für diese Datenmenge
  braucht es keine zusätzlichen Rechner.
- (e) 91.3 % der Zeilen haben die Länderangabe United Kingdom. Ein Rechner
  erhielte fast die ganze Arbeit, die anderen wären rasch fertig und würden
  warten (Skew). Der Gewinn läge höchstens beim 1.1-Fachen. Zudem ist der Export
  eine gzip-Datei, die sich nicht in Teilen lesen lässt, und er braucht ohnehin
  nur eine Sekunde.
- (f) Throughput = gleichzeitige Requests ÷ Latenz (Little). Mit 20
  gleichzeitigen Zugriffen kommen in derselben Zeit 20-mal mehr Dateien an. Aus
  37 Sekunden werden rund 2 Sekunden, ohne zusätzlichen Rechner.

#### 3. Antwort an die Leiterin Controlling

Ein möglicher Entwurf:

> Ein Cluster würde den Monatsbericht kaum beschleunigen. Der Bericht rechnet
> weniger als eine Sekunde und wartet den Rest der Minute auf über tausend
> einzelne Abrufe von Dateien und Kursen. Wir holen die Kurse künftig mit einem
> Abruf für das ganze Jahr und fassen die Tagesdateien jede Nacht zu
> Monatsdateien zusammen. Damit läuft der Bericht auf der heutigen Maschine in
> wenigen Sekunden, auch im Abschluss, und für das Budget braucht es keinen
> Cluster.

Eine gute Antwort nennt die Ursache in der Sprache des Controllings, sagt, was
das Datenteam ändert, und was das für den Abschluss bedeutet. Fachbegriffe wie
Latenz oder Skew braucht die Leiterin Controlling dafür nicht.

### Typische Denkfehler

- Mehr Rechner beantragen, ohne zu wissen, worauf der Bericht wartet.
- Kleine Aufrufe für kostenlos halten. Jeder Aufruf wartet auf seine Antwort.
- Die Datenmenge für das Mass nehmen. 6.4 MB in 730 Dateien dauern länger als
  7.2 MB in einer Datei.
- Nach Ländern aufteilen, ohne die Verteilung anzusehen.

</details>
