# Reparaturservice modellieren

Aufgabe: [tag04_architektur_governance/uebung-1_reparaturservice-modellieren.md](../../tag04_architektur_governance/uebung-1_reparaturservice-modellieren.md)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Beginnen Sie bei den drei Fragen. F1 verlangt, dass ein einzelnes Stück wiedererkannt wird. F2 verlangt Zeitpunkte, nicht nur den aktuellen Zustand. F3 verlangt ein Datum, ab dem die 24 Monate laufen.

Prüfen Sie jedes Substantiv im Text: Müssen mehrere davon unterschieden werden, und wird über sie etwas festgehalten? Dann ist es ein Entitätstyp.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

- Satz 4 enthält eine n:m-Beziehung mit dem Attribut Menge (Arbeitsschritt und Material) und eine zweite zwischen Material und Material. Satz 5 enthält eine weitere n:m-Beziehung. Jede wird ein eigener Entitätstyp.
- «Material besteht aus Material» ist die rekursive Beziehung. Rollen: Set und Bestandteil.
- Schritt Nr. 3 gibt es in vielen Aufträgen. Er ist nur zusammen mit seinem Auftrag eindeutig. Dasselbe gilt für einen Zustandswechsel.
- Zählhilfe: 8 Entitätstypen stehen direkt im Text, 3 entstehen aus n:m-Beziehungen, 2 kommen aus dem Verkaufsmodell. Zusammen 13.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

#### Begriffe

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

Mehrdeutige Begriffe:

| Begriff | Zwei Auslegungen | Welche Frage welche Auslegung braucht |
|---|---|---|
| Kleidungsstück | Artikel, etwa Jeans Modell X in Grösse 32, oder das einzelne, eingebrachte Stück | F1 braucht das einzelne Stück. |
| Zeit | Durchlaufzeit des Auftrags oder Arbeitszeit je Schritt | F2 braucht die Durchlaufzeit. |
| Lieferdatum | Ablieferung an die Kundin oder Bestell- oder Versanddatum | F3 braucht die Ablieferung. |
| Material | einzelnes Stück aus dem Lager oder Materialart, etwa Reissverschluss 20 cm | Für F1 bis F3 genügt die Materialart; das einzelne Stück braucht nur, wer wissen will, welches Stück verbaut wurde. |
| Garantie | vertragliche Zusage des Händlers oder gesetzliche Gewährleistung | F3 meint die Zusage aus Satz 6 mit 24 Monaten; die Gewährleistung gilt daneben. |

Erwartet sind mindestens Kleidungsstück und Zeit. Die gesetzliche Gewährleistung beträgt nach Art. 210 OR zwei Jahre ab Ablieferung. Die gewählte Auslegung gehört ins Business Glossary, sonst modelliert jede Gruppe etwas anderes.

#### Modell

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

Durchgezogene Linie: identifizierende Beziehung. Der Key des abhängigen Entitätstyps enthält den Key des anderen. Gestrichelte Linie: einfacher Verweis.

#### Entitätstypen und Keys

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

#### Beziehungen in (min,max)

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
| MATERIAL als Set und als Bestandteil je (0,n) zu SET_BESTANDTEIL (1,1) | rekursiv, n:m aufgelöst | 4 |

#### Kontrollwerte

| Grösse | Wert | Zählregel |
|---|---:|---|
| Neue Entitätstypen aus dem Text | 8 | Kleidungsstück, Auftrag, Atelier, Arbeitsschritt, Schneiderin, Qualifikation, Material, Zustandswechsel |
| Aus n:m-Auflösung | 3 | Materialverbrauch, Qualifikationsnachweis, Set-Bestandteil |
| Aus dem Verkaufsmodell | 2 | Kunde, Bestellung |
| Entitätstypen im Diagramm | 13 | 8 + 3 + 2 |
| Schwache Entitätstypen | 2 | Partial Key plus Key des Eigentümers |
| Rekursive Beziehung | 1 | Material besteht aus Material |
| Im Text ausdrücklich optional | 3 | Auftrag zu Bestellung, Arbeitsschritt zu Material, Material zu Set |

Zählt man jeden Entitätstyp, dessen Key einen fremden enthält, sind es 5 statt 2 schwache Entitätstypen.

#### Wege durch das Modell

- F1: KLEIDUNGSSTÜCK zu AUFTRAG, Aufträge je Stücknummer zählen. Das geht nur, wenn das Stück ein eigener Entitätstyp mit eigener Nummer ist.
- F2: AUFTRAG zu ZUSTANDSWECHSEL. Je Auftrag die Zeit vom Wechsel nach «wartet auf Material» bis zum nächsten Wechsel. Ein Attribut «Zustand» am Auftrag zeigt nur den aktuellen Zustand.
- F3: Anmeldedatum (Zeitpunkt des Wechsels nach «angemeldet») gegen das Lieferdatum des Stücks, verstanden als Ablieferung. Bei Garantie belegt die Bestellung den Kauf.

### Begründung

Die wichtigsten Entscheidungen im Modell folgen aus den drei Fragen. F1 macht das Kleidungsstück zum Exemplar mit eigener Nummer, F2 verlangt Zustandswechsel mit Zeitpunkt statt eines Zustands am Auftrag, F3 verlangt das Lieferdatum als Ablieferung. Die Bestellung ist optional, weil Aufträge auch auf Rechnung laufen und der Service fremd gekaufte Kleidung annimmt.

Nicht jede Abweichung von der Musterlösung ist ein Fehler. Vertretbar sind:

- Anmeldung als eigener Entitätstyp, 1:1 zum Auftrag, wenn es Anmeldungen ohne Auftrag gibt, etwa abgelehnte.
- AUFTRAG (0,n) zu ARBEITSSCHRITT; direkt nach der Anmeldung hat ein Auftrag noch keinen Schritt.
- Verweis auf die Bestellung statt auf die Bestellposition; die Position wäre genauer, weil sie den gekauften Artikel nennt.

### Typische Denkfehler

- Zustand als Attribut des Auftrags. F2 ist dann nicht beantwortbar, Satz 7 verlangt die Zeitpunkte.
- Kleidungsstück als Attribut des Auftrags. Falsch bei der Auslegung «Exemplar», die F1 verlangt; vertretbar nur bei «Artikel». Die Wahl gehört ins Business Glossary.
- Set als 1:n statt n:m. Satz 4 sagt, ein Material kann in mehreren Sets stecken.

</details>
