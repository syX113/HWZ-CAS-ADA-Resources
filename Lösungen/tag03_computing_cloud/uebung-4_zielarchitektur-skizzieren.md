# Zielarchitektur skizzieren

<details>
<summary>Tipp 1</summary>

Gehen Sie von den Nutzungen rückwärts. Was braucht jede Anforderung, wie
aktuell, und aus welcher Quelle? Vergleichen Sie dann die nötige Aktualität
mit der heutigen Lieferung. Wo passt beides nicht zusammen?

</details>

<details>
<summary>Tipp 2</summary>

- Anforderung 3 fragt einzelne Werte sofort ab, viele Male am Tag. Welches
  Zugriffsprofil ist das, operativ oder analytisch?
- Anforderung 2 ist wöchentlich, das CRM liefert dreimal im Jahr.
- Das Altsystem wird abgelöst. Welche Zone schützt Berichte vor einer
  neuen Quellstruktur?
- Ein Vector Index ist eine Ableitung der Dokumente, kein Original.
- 358.9 MB entpackt für ein ganzes Jahr: Passt das in den Arbeitsspeicher
  einer Maschine?

</details>

<details>
<summary>Lösung</summary>

Ein möglicher Entwurf. Andere Entwürfe sind richtig, wenn jede Zone eine
Regel und einen Besitzer hat und jeder Pfeil eine begründete Aktualität.

```
QUELLEN           PLATTFORM (Region Schweiz)                                 NUTZUNG

Shop       --1-->  +-------------+       +-------------+       +-------------+
CRM        --2-->  | Bronze      |       | Silber      |       | Gold        | --11--> 1 Umsatzbericht
PIM        --3-->  | wie         | --9-> | bereinigt,  | -10-> | je Zweck    | --12--> 2 Kundenselektion
Retouren   --4-->  | geliefert,  |       | konformiert,|       | verdichtet  |
Altsystem  --5-->  | mit Herkunft|       | in CHF      |       |             |
Kurse      --6-->  +-------------+       +-------------+       +-------------+
Web        --7-->      (Bronze)
Lager      --8-->      (Bronze, nur für Auswertungen)

Lager      ----------------------------- 13 -----------------------------------> 3 Webshop
                                     operativ, am Quellsystem

Dokumente  --14--> Vector Index (Ableitung, Rechte als Metadaten) ------15-----> 4 Assistent
```

**1. Zonen**

| Zone | Regel | Speicher und Format | Besitzer |
|---|---|---|---|
| Bronze | Lieferungen unverändert, mit Herkunft; nur anfügen, nie überschreiben | Object Storage, Format wie geliefert (CSV, JSON Lines, gzip) | Datenteam; Schreibrecht nur für den Ladeprozess |
| Silber | bereinigt, typisiert, dedupliziert, in CHF umgerechnet, Ladeschnitt angewendet; Schlüssel konformiert; Modell unabhängig von der Struktur der Quellen | Parquet mit Table Format (Delta Lake oder Iceberg), wegen Korrekturen und Löschbegehren | Datenteam; fachliche Regeln mit den Fachbereichen abgestimmt |
| Gold | verdichtet je Zweck, keine Bereinigung; Kennzahlen einmal definiert | Parquet mit Table Format oder Tabellen im Warehouse | fachlich die Nutzer (Finanzen, Marketing), technisch das Datenteam |

**2. Pfeile**

| Pfeil | von | nach | Weg | nötige Aktualität | Begründung |
|---|---|---|---|---|---|
| 1 | Shop | Bronze | Batch, nachts | Vortag | Tagesdateien; Bericht monatlich, Selektion wöchentlich |
| 2 | CRM | Bronze | Batch, mindestens wöchentlich, oder CDC | Woche | Heute dreimal im Jahr, zu selten für Anforderung 2: 1'465 Bestellungen vom 17.11. bis 31.12. tragen Kundennummern, die in keinem Abzug stehen |
| 3 | PIM | Bronze | Batch, nachts | Vortag | Kategorie für Anforderung 1 |
| 4 | Retouren | Bronze | Batch, nachts | Vortag | Ergänzt Umsatz und Kundenverhalten |
| 5 | Altsystem | Bronze | Batch, nachts | Vortag | Umsatz in GBP, Zuordnung der Artikelcodes in Silber |
| 6 | Kursdienst | Bronze | Batch, täglich, ein Aufruf für die Zeitreihe | Vortag | Umrechnung in CHF |
| 7 | Web | Bronze | Mikro-Batch wie geliefert | Tage | Keine der vier Anforderungen braucht die Ereignisse. Aufnahme erst mit festgelegtem Zweck, da Personendaten |
| 8 | Lager | Bronze | Batch, monatlich | Monat | nur für Auswertungen, nicht für den Webshop |
| 9 | Bronze | Silber | Batch, nachts | Vortag | eine Bereinigung für alle Nutzungen |
| 10 | Silber | Gold | Batch, nachts | Vortag | Sternschema Umsatz, Kundenliste |
| 11 | Gold | Umsatzbericht | Abruf | Monat | Anforderung 1 |
| 12 | Gold | Marketing | Abruf | Woche | Anforderung 2 |
| 13 | Lagersystem | Webshop | operativer Zugriff | unmittelbar | Anforderung 3, nicht über die Plattform |
| 14 | Dokumente | Vector Index | bei jeder Änderung, dazu wöchentlicher Abgleich | Stunden | Garantiebedingungen ändern sich selten, dann aber verbindlich |
| 15 | Vector Index | Assistent | auf Anfrage | Sekunden | Anforderung 4 |

Batch genügt überall auf der Plattform. Streaming würde ein Team von zwei
Personen binden, ohne dass eine Anforderung es verlangt.

**3. Anforderung ausserhalb der Plattform**

Anforderung 3, der verfügbare Lagerbestand im Webshop. Das ist ein
operativer Zugriff: einzelne Werte, sofort, sehr oft. Er gehört an das
Quellsystem. Die Plattform erhält den Bestand als Monatsdatei, also bis zu
einem Monat alt; selbst mit nächtlichem Batch wäre er einen Tag alt.

**4. Baustein für den Assistenten**

- Vector Index: Abschnitte der Dokumente mit Embeddings, eine Ableitung,
  kein Original.
- Aktualisierung: bei jeder Änderung eines Dokuments neu erzeugen, dazu ein
  regelmässiger Vollabgleich. Gültigkeitsdatum je Garantiebedingung als
  Metadatum; alte Fassungen entfernen. Ohne Regel beantwortet der Assistent
  Fragen mit veralteten Bedingungen.
- Zugriffsrechte: Freigabestufe je Dokument als Metadatum im Index,
  ausgewertet beim Abruf nach der Rolle der fragenden Person. Interne
  Unterlagen wie Einkaufskonditionen erreichen den Kundendienst so nicht.
  Frage, verwendete Abschnitte und Modellversion protokollieren. Keine
  Kundendaten in den Index.

**5. Prüfung an den mentalen Modellen**

- Ressource und Skalierung: 358.9 MB entpackt für das ganze Jahr passen in
  den Arbeitsspeicher einer Maschine. Hochskalieren genügt; ein Cluster
  wäre Betriebsaufwand für zwei Personen ohne Nutzen.
- Latenz: nur bei Anforderung 3 (am Quellsystem) und beim Assistenten
  (Antwort in Sekunden). Throughput zählt bei den nächtlichen Ladeläufen.
- Partitionierung: Die grösste Tabelle nach Zeilen ist der Lagerbestand
  mit 1'782'501 Zeilen. Nach Monat partitionieren: zwölf Teile mit 129'818
  bis 154'783 Zeilen, kein Skew. Nicht nach Lager (6.2 % bis 13.4 % je
  Lager), nicht nach Tag (viele kleine Dateien). Nach Bytes am grössten
  sind die Web-Ereignisse: 73 Mikro-Batches mit 225.0 MB entpackt. Auch sie
  nach Monat.

**Randbedingungen im Entwurf**

- DSG: Region Schweiz; Personendaten nur, wo eine Anforderung sie braucht;
  Kundenliste in Gold mit eingeschränktem Zugriff; Löschbegehren über das
  Table Format in Silber.
- Zwei Personen: verwaltete Dienste, Batch statt Streaming, wenige
  Werkzeuge. Data Mesh passt nicht; übernommen wird der Data Contract mit
  den Lieferanten der Quellen.
- Ablösung des Altsystems: Silber entkoppelt. Kommt das neue System, ändert
  sich nur die Verarbeitung von Bronze nach Silber; Gold und Berichte
  bleiben.

**Typische Denkfehler**

- Den Lagerbestand für den Webshop über die Plattform führen.
- Den Vector Index ohne Aktualisierungsregel und ohne Rechte zeichnen.
- «Wir skalieren horizontal» ohne Begründung. Bei 358.9 MB und zwei
  Personen ist eine grössere Maschine die erste Antwort.
- Pfeile ohne Aktualität. Erst die nötige Aktualität begründet Batch,
  Mikro-Batch oder Streaming.

</details>
