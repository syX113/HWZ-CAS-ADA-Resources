# Zielarchitektur skizzieren

Aufgabe: [tag03_computing_cloud/uebung-4_zielarchitektur-skizzieren.md](../../tag03_computing_cloud/uebung-4_zielarchitektur-skizzieren.md)

<details>
<summary><strong>Tipp 1</strong></summary>

Gehen Sie von den Nutzungen rückwärts. Was braucht jede Anforderung, wie
aktuell, und aus welcher Quelle? Vergleichen Sie dann die nötige Aktualität mit
der heutigen Lieferung. Wo passt beides nicht zusammen?

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

- Anforderung 3 fragt einzelne Werte sofort ab, viele Male am Tag. Ist das ein
  operativer oder ein analytischer Zugriff?
- Anforderung 2 ist wöchentlich, das CRM liefert dreimal im Jahr.
- Das Altsystem wird abgelöst. Welche Zone schützt die Berichte vor einer neuen
  Quellstruktur?
- Ein Vector Index ist eine Ableitung der Dokumente, kein Original.
- 358.9 MB entpackt für ein ganzes Jahr: Passt das in das Memory einer Maschine?

</details>

<details>
<summary><strong>Lösung</strong></summary>

Das ist ein möglicher Entwurf. Andere sind ebenso richtig, wenn jede Zone eine
Regel und einen Owner hat und jeder Pfeil eine begründete Aktualität. Die Zahlen an
den Pfeilen verweisen auf die Pfeiltabelle.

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

### 1. Zonen

| Zone | Regel | Storage und Format | Owner |
|---|---|---|---|
| Bronze | wie geliefert, mit Herkunft; nur anfügen | Object Storage, Format wie geliefert (CSV, JSON Lines, gzip) | Datenteam |
| Silver | bereinigt, konformiert, in CHF | Parquet mit Table Format | Datenteam |
| Gold | je Zweck verdichtet, keine Bereinigung | Parquet mit Table Format oder Tabellen im Warehouse | fachlich die Nutzer, etwa Finanzen und Marketing; technisch das Datenteam |

In Bronze schreibt nur der Ladeprozess. In Silver ist der Ladeschnitt angewendet,
und das Modell hängt nicht an der Struktur der Quellen. Kommt für das Altsystem ein
neues System, ändert sich deshalb nur die Verarbeitung von Bronze nach Silver; Gold
und Berichte bleiben. Ein Table Format wie Delta Lake oder Iceberg erleichtert dort
Korrekturen und Löschbegehren. Die fachlichen Regeln in Silver stimmt das Datenteam
mit den Fachbereichen ab, und in Gold ist jede Kennzahl einmal definiert.

### 2. Pfeile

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

Auf der Plattform genügt überall Batch. Der Bericht ist monatlich, die Selektion
wöchentlich, und für beides reichen Tagesdateien, die nachts geladen werden.
Streaming würde das Team von zwei Personen binden, ohne dass eine Anforderung es
verlangt.

Beim CRM (Pfeil 2) reicht die heutige Lieferung nicht: 1'465 Bestellungen vom
17.11. bis 31.12. haben Kundennummern, die in keinem Abzug stehen. Bei den
Web-Events (Pfeil 7) ist es umgekehrt. Keine der vier Anforderungen braucht sie, und
sie enthalten Personendaten; aufgenommen werden sie deshalb erst, wenn ein Zweck
festgelegt ist. Die Artikelcodes des Altsystems (Pfeil 5) werden in Silver
zugeordnet.

### 3. Anforderung ausserhalb der Plattform

Der verfügbare Lagerbestand im Webshop (Anforderung 3) ist ein operativer Zugriff:
einzelne Werte, sofort und sehr oft. Er gehört an das Quellsystem. Die Plattform
erhält den Bestand als Monatsdatei, also bis zu einem Monat alt; auch mit einem
nächtlichen Batch wäre er noch einen Tag alt.

### 4. Baustein für den Assistenten

Der Vector Index enthält Abschnitte der Dokumente mit ihren Embeddings. Ändert sich
ein Dokument, wird er sofort aktualisiert, dazu kommt ein regelmässiger
Vollabgleich. Jede Garantiebedingung trägt ihr Gültigkeitsdatum als Metadatum, alte
Fassungen werden entfernt. Fehlt diese Regel, beantwortet der Assistent Fragen mit
veralteten Bedingungen.

Für die Zugriffsrechte trägt jedes Dokument seine Freigabestufe im Index. Beim Abruf
wird sie gegen die Rolle der fragenden Person geprüft, damit interne Unterlagen wie
Einkaufskonditionen nicht beim Kundendienst landen. Frage, verwendete Abschnitte und
Modellversion werden protokolliert. Kundendaten gehören nicht in den Index.

### 5. Prüfung an den mentalen Modellen

- 358.9 MB entpackt für das ganze Jahr passen in das Memory einer Maschine. Ein
  Cluster wäre für zwei Personen nur Betriebsaufwand; wird es eng, genügt eine
  grössere Maschine (Scale-up).
- Latenz zählt bei Anforderung 3, am Quellsystem, und beim Assistenten, der in
  Sekunden antworten soll. Throughput zählt bei den nächtlichen Ladeläufen.
- Nach Zeilen am grössten ist der Lagerbestand mit 1'782'501 Zeilen. Nach Monat
  partitioniert ergibt er zwölf Teile mit 129'818 bis 154'783 Zeilen, ohne Skew.
  Nach Lager wären die Teile ungleich (6.2 % bis 13.4 % je Lager), nach Tag
  entstünden viele kleine Dateien.
- Nach Bytes am grössten sind die Web-Events mit 73 Micro-Batches und 225.0 MB
  entpackt. Auch sie werden nach Monat partitioniert.

### Randbedingungen

Für das DSG liegt die Plattform in der Region Schweiz. Personendaten stehen nur
dort, wo eine Anforderung sie braucht, und auf die Kundenliste in Gold haben nur
wenige Zugriff. Dem kleinen Team helfen Managed Services und wenige Werkzeuge. Data
Mesh passt bei zwei Personen nicht, Data Contracts mit den Lieferanten der Quellen
dagegen schon.

### Varianten

- CRM per CDC statt wöchentlichem Vollabzug: Änderungen kommen laufend, aber das
  Team braucht Zugriff auf das Log der CRM-Datenbank und betreibt eine weitere
  Strecke. Für eine wöchentliche Selektion genügt der Vollabzug.
- Gold als Tabellen im Warehouse statt als Parquet mit Table Format: bequem für
  Berichte, aber eine Bindung an den Anbieter auf der Ebene der Daten. Mit einem
  offenen Table Format bleibt sie klein.
- Web-Events gar nicht aufnehmen statt in Bronze wie geliefert: keine
  Personendaten ohne Zweck, dafür fehlt die Historie, wenn später ein Zweck
  festgelegt wird. Beides ist vertretbar, wenn die Entscheidung dokumentiert ist.
- Zonen anders benannt, etwa RAW, CORE und MART wie an den Tagen 6 bis 8:
  gleichwertig, solange die Regeln dieselben sind.

### Für den Vergleich im Plenum

- Welche Anforderung hat Ihre Gruppe ausserhalb der Plattform gelöst, und woran
  haben Sie das erkannt?
- Wo haben Sie CDC oder Streaming gezeichnet, und welche Anforderung verlangt
  es?
- Welche Zone schützt die Berichte, wenn das Altsystem abgelöst wird?
- Wer ist Owner von Gold, und wer entscheidet über die Definition einer
  Kennzahl?
- Wie stellt Ihr Entwurf sicher, dass der Assistent keine internen Unterlagen
  zeigt?

</details>
