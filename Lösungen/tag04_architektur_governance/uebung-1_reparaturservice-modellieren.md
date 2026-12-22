# Reparaturservice modellieren

Aufgabe: [tag04_architektur_governance/uebung-1_reparaturservice-modellieren.md](../../tag04_architektur_governance/uebung-1_reparaturservice-modellieren.md)

<details>
<summary><strong>Tipp 1</strong></summary>

Beginnen Sie bei den drei Fragen. Für F1 muss man ein einzelnes Stück wiedererkennen. F2 braucht Zeitpunkte, der aktuelle Zustand genügt dafür nicht. Bei F3 ist zu klären, ab welchem Datum die 24 Monate laufen.

Ein Substantiv im Text wird zum Entitätstyp, wenn mehrere davon unterschieden werden müssen und über sie etwas festgehalten wird.

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

- Satz 4 enthält zwei n:m-Beziehungen: Arbeitsschritt und Material mit dem Attribut Menge sowie Material und Material. Satz 5 enthält eine weitere. Jede wird ein eigener Entitätstyp.
- «Material besteht aus Material» ist die rekursive Beziehung, mit den Rollen Set und Bestandteil.
- Den Schritt Nr. 3 gibt es in vielen Aufträgen, eindeutig ist er nur zusammen mit seinem Auftrag. Für einen Zustandswechsel gilt dasselbe.
- Zum Nachzählen: 8 Entitätstypen stehen direkt im Text, 3 entstehen aus n:m-Beziehungen, 2 kommen aus dem Verkaufsmodell, zusammen 13.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Begriffe

| Begriff | Definition |
|---|---|
| Auftrag | Arbeit an einem Kleidungsstück, die aus einer Anmeldung entsteht und in einem Atelier ausgeführt wird |
| Kleidungsstück | das einzelne Stück, das die Kundin bringt |
| Atelier | Standort, an dem Aufträge bearbeitet werden |
| Arbeitsschritt | nummerierter Teil eines Auftrags, ausgeführt von einer Person |
| Schneiderin | Person, die Arbeitsschritte ausführt |
| Qualifikation | Fähigkeit, die ein Arbeitsschritt voraussetzt, etwa Lederarbeit |
| Material | Verbrauchsgut für Arbeitsschritte, einzeln oder als Set |
| Zustandswechsel | Übergang eines Auftrags in einen neuen Zustand zu einem Zeitpunkt |

Mehrdeutig sind fünf Begriffe. Kleidungsstück und Zeit sollten Sie gefunden haben, weil F1 und F2 davon abhängen.

| Begriff | Zwei Auslegungen | Was die Fragen brauchen |
|---|---|---|
| Kleidungsstück | Artikel, etwa Jeans Modell X in Grösse 32, oder das einzelne, eingebrachte Stück | F1 braucht das einzelne Stück. |
| Zeit | Durchlaufzeit des Auftrags oder Arbeitszeit je Schritt | F2 braucht die Durchlaufzeit. |
| Lieferdatum | Ablieferung an die Kundin oder Bestell- oder Versanddatum | F3 braucht die Ablieferung. |
| Material | einzelnes Stück aus dem Lager oder Materialart, etwa Reissverschluss 20 cm | Die Materialart genügt für F1 bis F3. Das einzelne Stück braucht nur, wer wissen will, welches Stück verbaut wurde. |
| Garantie | vertragliche Zusage des Händlers oder gesetzliche Gewährleistung | F3 meint die Zusage aus Satz 6 mit 24 Monaten. Die Gewährleistung nach Art. 210 OR, zwei Jahre ab Ablieferung, gilt daneben. |

Die gewählte Auslegung gehört ins Business Glossary, sonst modelliert jede Gruppe etwas anderes.

### Modell

```mermaid
erDiagram
    KUNDE ||..o{ AUFTRAG : "erteilt"
    BESTELLUNG |o..o{ AUFTRAG : "belegt Garantie"
    "KLEIDUNGSSTÜCK" ||..|{ AUFTRAG : "ist Gegenstand von"
    ATELIER ||..o{ AUFTRAG : "bearbeitet"
    AUFTRAG ||--|{ ARBEITSSCHRITT : "umfasst"
    AUFTRAG ||--|{ ZUSTANDSWECHSEL : "durchläuft"
    SCHNEIDERIN ||..o{ ARBEITSSCHRITT : "führt aus"
    QUALIFIKATION ||..o{ ARBEITSSCHRITT : "wird vorausgesetzt"
    SCHNEIDERIN ||--o{ QUALIFIKATIONSNACHWEIS : "besitzt"
    QUALIFIKATION ||--o{ QUALIFIKATIONSNACHWEIS : "ist belegt durch"
    ARBEITSSCHRITT ||--o{ MATERIALVERBRAUCH : "verbraucht"
    MATERIAL ||--o{ MATERIALVERBRAUCH : "wird verbraucht"
    MATERIAL ||--o{ SET_BESTANDTEIL : "Rolle Set"
    MATERIAL ||--o{ SET_BESTANDTEIL : "Rolle Bestandteil"
```

Eine durchgezogene Linie ist eine identifizierende Beziehung: Der Key des abhängigen Entitätstyps enthält den des anderen. Eine gestrichelte Linie ist ein einfacher Verweis.

| Entitätstyp | Herkunft | Key | Hinweis |
|---|---|---|---|
| KUNDE | Verkaufsmodell | Kundennummer | |
| BESTELLUNG | Verkaufsmodell | Bestellnummer | |
| KLEIDUNGSSTÜCK | Satz 2 | Stücknummer, etwa auf einem Etikett des Service | Exemplar; Attribut Lieferdatum (Ablieferung) |
| AUFTRAG | Satz 2 | Auftragsnummer | enthält die Anmeldung; Attribute Anliegen, Art (Garantie oder Rechnung) |
| ATELIER | Satz 1 | Ateliernummer | |
| ARBEITSSCHRITT | Satz 3 | Auftragsnummer + Schrittnummer | schwach; Attribut Arbeitszeit |
| ZUSTANDSWECHSEL | Satz 7 | Auftragsnummer + Zeitpunkt | schwach; Attribut Zustand aus einer Codeliste |
| SCHNEIDERIN | Satz 3 | Personalnummer | |
| QUALIFIKATION | Satz 5 | Qualifikationscode | |
| MATERIAL | Satz 4 | Materialnummer | Einzelmaterial und Set |
| MATERIALVERBRAUCH | n:m aus Satz 4 | Auftragsnummer + Schrittnummer + Materialnummer | Attribut Menge |
| QUALIFIKATIONSNACHWEIS | n:m aus Satz 5 | Personalnummer + Qualifikationscode | |
| SET_BESTANDTEIL | n:m aus Satz 4, rekursiv | Materialnummer Set + Materialnummer Bestandteil | Attribut Menge |

Schwach sind ARBEITSSCHRITT und ZUSTANDSWECHSEL, denn Schrittnummer und Zeitpunkt sind nur innerhalb eines Auftrags eindeutig. Wer jeden Entitätstyp dazuzählt, dessen Key einen fremden enthält, kommt auf 5.

Die Beziehungen in (min,max):

| Beziehung | Lesart | Satz |
|---|---|---|
| KUNDE (0,n) zu AUFTRAG (1,1) | ein Kunde: 0 bis n Aufträge; ein Auftrag: genau 1 Kunde | 2 |
| BESTELLUNG (0,n) zu AUFTRAG (0,1) | ein Auftrag verweist nur bei Garantie auf eine Bestellung | 6 |
| KLEIDUNGSSTÜCK (1,n) zu AUFTRAG (1,1) | ein Stück wird nur mit einer Anmeldung erfasst; mehrere Aufträge ergeben die Reparaturhistorie | 2 |
| ATELIER (0,n) zu AUFTRAG (1,1) | jeder Auftrag an genau einem Atelier | 1, 2 |
| AUFTRAG (1,n) zu ARBEITSSCHRITT (1,1) | Schritte je Auftrag nummeriert | 3 |
| AUFTRAG (1,n) zu ZUSTANDSWECHSEL (1,1) | jeder Auftrag hat mindestens den Wechsel nach «angemeldet» | 7 |
| SCHNEIDERIN (0,n) zu ARBEITSSCHRITT (1,1) | genau eine Person je Schritt | 3 |
| QUALIFIKATION (0,n) zu ARBEITSSCHRITT (1,1) | genau eine Qualifikation je Schritt | 5 |
| SCHNEIDERIN und QUALIFIKATION je (0,n) zu QUALIFIKATIONSNACHWEIS (1,1) | n:m aufgelöst | 5 |
| ARBEITSSCHRITT und MATERIAL je (0,n) zu MATERIALVERBRAUCH (1,1) | n:m aufgelöst, Menge je Verwendung | 4 |
| MATERIAL als Set und als Bestandteil je (0,n) zu SET_BESTANDTEIL (1,1) | rekursiv, n:m aufgelöst; ein Material kann in mehreren Sets stecken | 4 |

### Wege für F1 bis F3

F1 zählt die Aufträge je Stücknummer, vom KLEIDUNGSSTÜCK zum AUFTRAG. Steht das Kleidungsstück nur als Text im Auftrag, ist dasselbe Stück beim nächsten Mal nicht wiederzuerkennen.

F2 geht vom AUFTRAG zum ZUSTANDSWECHSEL und misst je Auftrag die Zeit vom Wechsel nach «wartet auf Material» bis zum nächsten Wechsel. Ein Attribut Zustand am Auftrag zeigt nur, was gerade gilt.

F3 vergleicht das Anmeldedatum, also den Zeitpunkt des Wechsels nach «angemeldet», mit dem Lieferdatum des Stücks. Bei Garantie belegt die Bestellung den Kauf. Der Verweis auf die Bestellung ist optional, weil Aufträge auch auf Rechnung laufen und der Service fremd gekaufte Kleidung annimmt.

### Andere Lösungen, die ebenfalls gehen

- Die Anmeldung ist ein eigener Entitätstyp, 1:1 zum Auftrag. Das ist sinnvoll, wenn es Anmeldungen ohne Auftrag gibt, etwa abgelehnte.
- AUFTRAG (0,n) zu ARBEITSSCHRITT, weil ein Auftrag direkt nach der Anmeldung noch keinen Schritt hat.
- Der Auftrag verweist auf die Bestellposition statt auf die Bestellung. Das ist genauer, weil die Position den gekauften Artikel nennt.

</details>
