# Cluster-Vorschlag prüfen

Aufgabe: [tag03_computing_cloud/uebung-1_cluster-vorschlag-pruefen.md](../../tag03_computing_cloud/uebung-1_cluster-vorschlag-pruefen.md)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Trennen Sie Rechnen und Warten. Das Rechnen dauert unter einer Sekunde, der
Bericht eine Minute. Womit verbringt er den Rest?

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Zählen Sie die Zugriffe: Tagesdateien, Aufrufe der Kurs-API, Export. Mal 0.05
Sekunden. Für (b): Wird Arbeit nach Ländern verteilt, bestimmt das grösste Stück
die Dauer.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

- 1'096 Zugriffe über das Netz, davon 54.8 Sekunden reines Warten. Der Bericht
  wartet, er rechnet kaum.
- (a), (b) und (c) treffen nicht zu, (d) trifft teilweise zu.
- Statt des Clusters: Kurse in einem Aufruf holen, Tagesdateien zu Monatsdateien
  zusammenfassen, auf einer Maschine bleiben. Neue Wartezeit rund 1.3 Sekunden.

### Begründung

#### 1. Schätzung

| Zugriffe | Anzahl | Warten bei 0.05 s |
|---|---:|---:|
| Tagesdateien Bestellung und Bestellposition | 730 | 36.5 s |
| Aufrufe der Kurs-API, einer je Tag | 365 | 18.3 s |
| Export des Altsystems | 1 | 0.05 s |
| Total | 1'096 | 54.8 s |

Die Datenmenge ist klein: 6.4 MB plus 7.2 MB, zusammen 13.6 MB. Selbst bei
bescheidenen 100 MB/s dauert die Übertragung rund 0.14 s, das Rechnen unter 1 s.
Von der Minute sind rund 55 Sekunden Warten auf einzelne Zugriffe. Bestimmende
Ressource ist das Network, das Problem ist die Latenz, nicht der Throughput.

#### 2. Aussagen

| Aussage | Urteil |
|---|---|
| (a) 20 Rechner, 20-mal schneller | nicht zutreffend |
| (b) nach Ländern aufteilen | nicht zutreffend |
| (c) Kurse Tag für Tag | nicht zutreffend |
| (d) gepackte Datei als Engpass | teilweise zutreffend |

- (a) Der Bericht wartet, er rechnet kaum. Schneller wird er nur, wenn Zugriffe
  gleichzeitig laufen. Das kann auch eine Maschine: 20 gleichzeitige Zugriffe
  schaffen 20-mal mehr Zugriffe pro Sekunde (Little's Law). Ein Cluster bringt
  Startzeit, Koordination und Kosten dazu.
- (b) 91.3 % der Zeilen sind United Kingdom. Ein Rechner erhält diesen Teil, die
  anderen sind schnell fertig und warten. Gewinn höchstens 1 ÷ 0.913 ≈ 1.1-fach
  (Skew). Zudem dauert die Verarbeitung des Exports ohnehin unter einer Sekunde.
- (c) Klein heisst nicht schnell. Jeder Aufruf zahlt die feste Wartezeit:
  365 × 0.05 s ≈ 18 s, ein Drittel der Laufzeit. Ein Aufruf für die ganze
  Zeitreihe des Jahres braucht 0.05 s.
- (d) gzip ist nicht splittbar, nur ein Prozess kann die Datei lesen. Bei 45 MB
  entpackt ist das unter einer Sekunde und kein Engpass. Bei mehreren GB würde
  es einer.

#### 3. Vorschlag

- Kurse als Zeitreihe in einem Aufruf holen: 1 statt 365 Zugriffe.
- Tagesdateien zu Monatsdateien zusammenfassen: 24 statt 730 Zugriffe.
  Alternative ohne Umbau der Ablage: 20 Dateien gleichzeitig öffnen,
  730 ÷ 20 ≈ 37 Runden.
- Auf einer Maschine bleiben.

Neue Wartezeit mit Monatsdateien: 24 + 1 + 1 = 26 Zugriffe × 0.05 s = 1.3 s. Mit
Übertragung und Rechnen läuft der Bericht in wenigen Sekunden statt in einer
Minute, ohne zusätzliche Rechner.

### Typische Denkfehler

- Mehr Rechner einsetzen, ohne den Engpass zu kennen. Hier ist es Warten, nicht
  Rechnen.
- Kleine Aufrufe für kostenlos halten. Jeder zahlt die Latenz.
- Nach einem Merkmal aufteilen, ohne die Verteilung anzusehen.
- Die Datenmenge überschätzen: 13.6 MB sind für eine Maschine wenig.

</details>
