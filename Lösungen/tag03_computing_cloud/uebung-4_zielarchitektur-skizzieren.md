# Zielarchitektur skizzieren

Aufgabe: [tag03_computing_cloud/uebung-4_zielarchitektur-skizzieren.md](../../tag03_computing_cloud/uebung-4_zielarchitektur-skizzieren.md)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Gehen Sie von den Nutzungen rückwärts. Was braucht jede Anforderung, wie
aktuell, und aus welcher Quelle? Vergleichen Sie dann die nötige Aktualität mit
der heutigen Lieferung. Wo passt beides nicht zusammen?

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

- Anforderung 3 fragt einzelne Werte sofort ab, viele Male am Tag. Welches
  Zugriffsprofil ist das, operativ oder analytisch?
- Anforderung 2 ist wöchentlich, das CRM liefert dreimal im Jahr.
- Das Altsystem wird abgelöst. Welche Zone schützt Berichte vor einer neuen
  Quellstruktur?
- Ein Vector Index ist eine Ableitung der Dokumente, kein Original.
- 358.9 MB entpackt für ein ganzes Jahr: Passt das in das Memory einer Maschine?

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Mögliche Lösungen

Ein möglicher Entwurf. Andere Entwürfe sind richtig, wenn jede Zone eine Regel
und einen Owner hat und jeder Pfeil eine begründete Aktualität. Die Zahlen an
den Pfeilen verweisen auf die Pfeiltabelle unten.

```mermaid
flowchart LR
    Q["Shop, CRM, PIM, Retouren,<br/>Altsystem, Kurs-API, Web"]
    L["Lager"]
    D["Dokumente"]
    subgraph P["Plattform, Region Schweiz"]
        B["Bronze<br/>wie geliefert, mit Herkunft"]
        S["Silver<br/>bereinigt, konformiert, in CHF"]
        G["Gold<br/>je Zweck verdichtet"]
    end
    V["Vector Index<br/>Ableitung, Rechte als Metadaten"]
    U1["1 Umsatzbericht"]
    U2["2 Kundenselektion"]
    U3["3 Webshop"]
    U4["4 Assistent"]
    Q -->|"1 bis 7"| B
    L -->|"8"| B
    B -->|"9"| S
    S -->|"10"| G
    G -->|"11"| U1
    G -->|"12"| U2
    L -->|"13 operativ"| U3
    D -->|"14"| V
    V -->|"15"| U4
```

#### 1. Zonen

| Zone | Regel | Storage und Format | Owner |
|---|---|---|---|
| Bronze | wie geliefert, mit Herkunft; nur anfügen | Object Storage, Format wie geliefert | Datenteam |
| Silver | bereinigt, konformiert, in CHF | Parquet mit Table Format | Datenteam |
| Gold | je Zweck verdichtet, keine Bereinigung | Parquet mit Table Format oder Tabellen im Warehouse | fachlich die Nutzer, technisch das Datenteam |

- Bronze: Lieferungen unverändert, mit Herkunft; nur anfügen, nie überschreiben.
  Format wie geliefert: CSV, JSON Lines, gzip. Schreibrecht nur für den
  Ladeprozess.
- Silver: bereinigt, typisiert, dedupliziert, in CHF umgerechnet, Ladeschnitt
  angewendet; Keys konformiert; Modell unabhängig von der Struktur der Quellen.
  Table Format (Delta Lake oder Iceberg) wegen Korrekturen und Löschbegehren.
  Fachliche Regeln mit den Fachbereichen abgestimmt.
- Gold: verdichtet je Zweck, keine Bereinigung; Kennzahlen einmal definiert.
  Fachlich gehört Gold den Nutzern, etwa Finanzen und Marketing.

#### 2. Pfeile

| Pfeil | von | nach | Weg | nötige Aktualität | Begründung |
|---:|---|---|---|---|---|
| 1 | Shop | Bronze | Batch, nachts | Vortag | Tagesdateien |
| 2 | CRM | Bronze | Batch, mindestens wöchentlich, oder CDC | Woche | dreimal im Jahr ist zu selten |
| 3 | PIM | Bronze | Batch, nachts | Vortag | Kategorie für Anforderung 1 |
| 4 | Retouren | Bronze | Batch, nachts | Vortag | ergänzt Umsatz und Kundenverhalten |
| 5 | Altsystem | Bronze | Batch, nachts | Vortag | Umsatz in GBP |
| 6 | Kurs-API | Bronze | Batch, täglich, ein Aufruf für die Zeitreihe | Vortag | Umrechnung in CHF |
| 7 | Web | Bronze | Micro-Batch wie geliefert | Tage | erst mit festgelegtem Zweck |
| 8 | Lager | Bronze | Batch, monatlich | Monat | nur für Auswertungen |
| 9 | Bronze | Silver | Batch, nachts | Vortag | eine Bereinigung für alle Nutzungen |
| 10 | Silver | Gold | Batch, nachts | Vortag | Star Schema Umsatz, Kundenliste |
| 11 | Gold | Umsatzbericht | Abruf | Monat | Anforderung 1 |
| 12 | Gold | Marketing | Abruf | Woche | Anforderung 2 |
| 13 | Lagersystem | Webshop | operativer Zugriff | unmittelbar | Anforderung 3, nicht über die Plattform |
| 14 | Dokumente | Vector Index | bei jeder Änderung, dazu wöchentlicher Abgleich | Stunden | Garantiebedingungen ändern sich selten, dann aber verbindlich |
| 15 | Vector Index | Assistent | auf Anfrage | Sekunden | Anforderung 4 |

- Pfeil 1: Der Bericht ist monatlich, die Selektion wöchentlich. Tagesdateien,
  nachts geladen, genügen für beides.
- Pfeil 2: 1'465 Bestellungen vom 17.11. bis 31.12. tragen Kundennummern, die in
  keinem Abzug stehen. Für Anforderung 2 muss das CRM mindestens wöchentlich
  liefern.
- Pfeil 5: Die Zuordnung der Artikelcodes geschieht in Silver.
- Pfeil 7: Keine der vier Anforderungen braucht die Events. Sie enthalten
  Personendaten; aufgenommen werden sie erst mit festgelegtem Zweck.

Batch genügt überall auf der Plattform. Streaming würde ein Team von zwei
Personen binden, ohne dass eine Anforderung es verlangt.

#### 3. Anforderung ausserhalb der Plattform

Anforderung 3, der verfügbare Lagerbestand im Webshop. Das ist ein operativer
Zugriff: einzelne Werte, sofort, sehr oft. Er gehört an das Quellsystem. Die
Plattform erhält den Bestand als Monatsdatei, also bis zu einem Monat alt;
selbst mit nächtlichem Batch wäre er einen Tag alt.

#### 4. Baustein für den Assistenten

- Vector Index: Abschnitte der Dokumente mit Embeddings, eine Ableitung, kein
  Original.
- Aktualisierung: bei jeder Änderung eines Dokuments neu erzeugen, dazu ein
  regelmässiger Vollabgleich. Gültigkeitsdatum je Garantiebedingung als
  Metadatum; alte Fassungen entfernen. Ohne Regel beantwortet der Assistent
  Fragen mit veralteten Bedingungen.
- Zugriffsrechte: Freigabestufe je Dokument als Metadatum im Index, ausgewertet
  beim Abruf nach der Rolle der fragenden Person. Interne Unterlagen wie
  Einkaufskonditionen erreichen den Kundendienst so nicht. Frage, verwendete
  Abschnitte und Modellversion protokollieren. Keine Kundendaten in den Index.

#### 5. Prüfung an den mentalen Modellen

- Ressource und Skalierung: 358.9 MB entpackt für das ganze Jahr passen in das
  Memory einer Maschine. Scale-up genügt; ein Cluster wäre Betriebsaufwand für
  zwei Personen ohne Nutzen.
- Latenz: nur bei Anforderung 3 (am Quellsystem) und beim Assistenten (Antwort
  in Sekunden). Throughput zählt bei den nächtlichen Ladeläufen.
- Partitionierung: Die grösste Tabelle nach Zeilen ist der Lagerbestand mit
  1'782'501 Zeilen. Nach Monat partitionieren: zwölf Teile mit 129'818 bis
  154'783 Zeilen, kein Skew. Nicht nach Lager (6.2 % bis 13.4 % je Lager), nicht
  nach Tag (viele kleine Dateien). Nach Bytes am grössten sind die Web-Events:
  73 Micro-Batches mit 225.0 MB entpackt. Auch sie nach Monat.

#### Randbedingungen im Entwurf

- DSG: Region Schweiz; Personendaten nur, wo eine Anforderung sie braucht;
  Kundenliste in Gold mit eingeschränktem Zugriff; Löschbegehren über das Table
  Format in Silver.
- Zwei Personen: Managed Services, Batch statt Streaming, wenige Werkzeuge. Data
  Mesh passt nicht; übernommen wird der Data Contract mit den Lieferanten der
  Quellen.
- Ablösung des Altsystems: Silver entkoppelt. Kommt das neue System, ändert sich
  nur die Verarbeitung von Bronze nach Silver; Gold und Berichte bleiben.

#### Varianten und ihre Folgen

- CRM per CDC statt wöchentlichem Vollabzug: Änderungen kommen laufend, aber das
  Team braucht Zugriff auf das Log der CRM-Datenbank und betreibt eine weitere
  Strecke. Für eine wöchentliche Selektion genügt der Vollabzug.
- Gold als Tabellen im Warehouse statt als Parquet mit Table Format: bequem für
  Berichte, aber eine Bindung auf der Datenebene an den Anbieter. Mit offenem
  Table Format bleibt sie klein.
- Web-Events gar nicht aufnehmen statt in Bronze wie geliefert: keine
  Personendaten ohne Zweck, dafür fehlt die Historie, wenn später ein Zweck
  festgelegt wird. Beide Wege sind vertretbar, wenn die Entscheidung
  dokumentiert ist.
- Zonen anders benannt, etwa RAW, CORE und MART wie an den Tagen 6 bis 8:
  gleichwertig, solange die Regeln dieselben sind.

### Leitfragen für die Besprechung

- Welche Anforderung hat Ihre Gruppe ausserhalb der Plattform gelöst, und woran
  haben Sie das erkannt?
- Wo haben Sie CDC oder Streaming gezeichnet, und welche Anforderung verlangt
  es?
- Welche Zone schützt die Berichte, wenn das Altsystem abgelöst wird?
- Wer ist Owner von Gold, und wer entscheidet über die Definition einer
  Kennzahl?
- Wie stellt Ihr Entwurf sicher, dass der Assistent keine internen Unterlagen
  zeigt?

### Typische Denkfehler

- Den Lagerbestand für den Webshop über die Plattform führen.
- Den Vector Index ohne Aktualisierungsregel und ohne Rechte zeichnen.
- «Wir skalieren horizontal» ohne Begründung. Bei 358.9 MB und zwei Personen ist
  eine grössere Maschine die erste Antwort.
- Pfeile ohne Aktualität. Erst die nötige Aktualität begründet Batch,
  Micro-Batch oder Streaming.

</details>
