# Reparaturservice modellieren

<details>
<summary>Tipp 1</summary>

Beginnen Sie bei den drei Fragen. F1 verlangt, dass ein einzelnes Stück wiedererkannt wird. F2 verlangt Zeitpunkte, nicht nur den aktuellen Zustand. F3 verlangt ein Datum, ab dem die 24 Monate laufen.

Prüfen Sie jedes Substantiv im Text: Müssen mehrere davon unterschieden werden, und wird über sie etwas festgehalten? Dann ist es ein Entitätstyp.

</details>

<details>
<summary>Tipp 2</summary>

- Satz 4 enthält eine n:m-Beziehung mit dem Attribut Menge (Arbeitsschritt und Material) und eine zweite zwischen Material und Material. Satz 5 enthält eine weitere n:m-Beziehung. Jede wird ein eigener Entitätstyp.
- «Material besteht aus Material» ist die rekursive Beziehung. Rollen: Set und Bestandteil.
- Schritt Nr. 3 gibt es in vielen Aufträgen. Er ist nur zusammen mit seinem Auftrag eindeutig. Dasselbe gilt für einen Zustandswechsel.
- Zählhilfe: 8 Entitätstypen stehen direkt im Text, 3 entstehen aus n:m-Beziehungen, 2 kommen aus dem Verkaufsmodell. Zusammen 13.

</details>

<details>
<summary>Lösung</summary>

### Schritt 1: Begriffe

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

| Begriff | Auslegung A | Auslegung B | Nur mit B beantwortbar |
|---|---|---|---|
| Kleidungsstück | Artikel, etwa Jeans Modell X in Grösse 32 | das einzelne, eingebrachte Stück | F1 Reparaturhistorie |
| Zeit | Arbeitszeit je Schritt | Durchlaufzeit des Auftrags | F2 Wartezeit auf Material |
| Lieferdatum | Bestell- oder Versanddatum | Ablieferung an die Kundin | F3 Garantiefrist |
| Material | Materialart, etwa Reissverschluss 20 cm | einzelnes Stück aus dem Lager | welches Stück verbaut wurde (selten nötig) |
| Garantie | vertragliche Zusage des Händlers | gesetzliche Gewährleistung | welche Frist rechtlich gilt (Art. 210 OR, zwei Jahre ab Ablieferung) |

Erwartet sind mindestens Kleidungsstück und Zeit. Die gewählte Auslegung gehört ins Glossar, sonst modelliert jede Gruppe etwas anderes.

### Schritt 2: Modell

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

Durchgezogene Linie: identifizierende Beziehung. Der Schlüssel des abhängigen Entitätstyps enthält den Schlüssel des anderen. Gestrichelte Linie: einfacher Verweis.

Entitätstypen und Schlüssel:

| Entitätstyp | Herkunft | Schlüssel | Hinweis |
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

Beziehungen in (min,max), gelesen je Entitätstyp:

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

Kontrollwerte mit Zählregel:

| Grösse | Wert | Zählregel |
|---|---|---|
| Neue Entitätstypen aus dem Text | 8 | Kleidungsstück, Auftrag, Atelier, Arbeitsschritt, Schneiderin, Qualifikation, Material, Zustandswechsel |
| Aus n:m-Auflösung | 3 | Materialverbrauch, Qualifikationsnachweis, Set-Bestandteil |
| Aus dem Verkaufsmodell | 2 | Kunde, Bestellung |
| Entitätstypen im Diagramm | 13 | 8 + 3 + 2 |
| Schwache Entitätstypen | 2 | Teilschlüssel plus Schlüssel des Eigentümers. Zählt man jeden Entitätstyp, dessen Schlüssel einen fremden enthält, sind es 5. |
| Rekursive Beziehung | 1 | Material besteht aus Material |
| Im Text ausdrücklich optional | 3 | Auftrag zu Bestellung, Arbeitsschritt zu Material, Material zu Set |

### Weg durch das Modell

- **F1:** KLEIDUNGSSTÜCK zu AUFTRAG, Aufträge je Stücknummer zählen. Das geht nur, wenn das Stück ein eigener Entitätstyp mit eigener Nummer ist.
- **F2:** AUFTRAG zu ZUSTANDSWECHSEL. Je Auftrag die Zeit vom Wechsel nach «wartet auf Material» bis zum nächsten Wechsel. Ein Attribut «Zustand» am Auftrag zeigt nur den aktuellen Zustand.
- **F3:** Anmeldedatum (Zeitpunkt des Wechsels nach «angemeldet») gegen das Lieferdatum des Stücks, verstanden als Ablieferung. Bei Garantie belegt die Bestellung den Kauf.

### Typische Abweichungen

| Abweichung | Bewertung |
|---|---|
| Zustand als Attribut des Auftrags | falsch; F2 ist nicht beantwortbar, Satz 7 verlangt die Zeitpunkte |
| Kleidungsstück als Attribut des Auftrags | falsch bei Auslegung «Exemplar» (F1), vertretbar bei «Artikel»; die Wahl gehört ins Glossar |
| Set als 1:n statt n:m | falsch; Satz 4 sagt, ein Material kann in mehreren Sets stecken |
| Anmeldung als eigener Entitätstyp, 1:1 zum Auftrag | vertretbar, wenn es Anmeldungen ohne Auftrag gibt, etwa abgelehnte |
| AUFTRAG (0,n) zu ARBEITSSCHRITT | vertretbar; direkt nach der Anmeldung hat ein Auftrag noch keinen Schritt |
| Verweis auf die Bestellung statt auf die Bestellposition | vertretbar; die Position wäre genauer, weil sie den gekauften Artikel nennt |

</details>
