# Zwei Entwürfe vergleichen

| Format | Richtzeit | Sozialform |
|---|---|---|
| zwei Lösungen vergleichen, Entscheidung mit Begründung | 10 Minuten | Dreiergruppen |

## Ausgangslage

Für den Änderungs- und Reparaturservice legen zwei Softwareanbieter je ein Datenmodell vor. Die Leiterin des Service will einen Entwurf als Basis wählen und wissen, welche Korrekturen nötig sind.

## Material

### Anforderungen

<details>
<summary>Anforderungen in Kürze</summary>

- drei Ateliers; aus jeder Anmeldung eines Kleidungsstücks entsteht ein Auftrag an einem Atelier
- erfasst werden Kleidungsstück, Lieferdatum, Anliegen
- Arbeitsschritte je Auftrag nummeriert, je Schritt genau eine Schneiderin, Zeit erfasst
- Material je Arbeitsschritt mit Menge; Sets bestehen aus Material; ein Material kann in mehreren Sets stecken
- Schneiderinnen besitzen Qualifikationen; jeder Schritt setzt genau eine voraus
- Garantie oder Rechnung; bei Garantie die Bestellung des Kaufs, Frist 24 Monate ab Lieferung
- Zustände angemeldet, in Arbeit, wartet auf Material, abgeschlossen, storniert, mit Zeitpunkt jedes Wechsels
- auch Kleidung, die nicht beim Händler gekauft wurde

</details>

### Entwurf A

```mermaid
erDiagram
    KUNDE ||..o{ AUFTRAG : "erteilt"
    BESTELLUNG ||..o{ AUFTRAG : "belegt"
    "KLEIDUNGSSTÜCK" ||..|{ ANMELDUNG : "wird angemeldet"
    ANMELDUNG ||..|| AUFTRAG : "wird zu"
    ATELIER ||..o{ AUFTRAG : "bearbeitet"
    AUFTRAG ||--|{ ARBEITSSCHRITT : "umfasst"
    SCHNEIDERIN ||..o{ ARBEITSSCHRITT : "führt aus"
    QUALIFIKATION ||..o{ ARBEITSSCHRITT : "wird vorausgesetzt"
    SCHNEIDERIN ||--o{ QUALIFIKATIONSNACHWEIS : "besitzt"
    QUALIFIKATION ||--o{ QUALIFIKATIONSNACHWEIS : "ist belegt durch"
    ARBEITSSCHRITT ||--o{ MATERIALVERBRAUCH : "verbraucht"
    MATERIAL ||--o{ MATERIALVERBRAUCH : "wird verbraucht"
    MATERIAL |o..o{ MATERIAL : "Set enthält"
    AUFTRAG {
        text auftrag_nr PK
        text zustand "aktueller Zustand"
        text art "Garantie oder Rechnung"
    }
```

### Entwurf B

```mermaid
erDiagram
    KUNDE ||..o{ AUFTRAG : "erteilt"
    BESTELLUNG |o..o{ AUFTRAG : "belegt Garantie"
    ATELIER ||..o{ AUFTRAG : "bearbeitet"
    AUFTRAG ||--|{ ARBEITSSCHRITT : "umfasst"
    AUFTRAG ||--|{ ZUSTANDSWECHSEL : "durchläuft"
    SCHNEIDERIN ||..o{ ARBEITSSCHRITT : "führt aus"
    ARBEITSSCHRITT ||--o{ MATERIALVERBRAUCH : "verbraucht"
    MATERIAL ||--o{ MATERIALVERBRAUCH : "wird verbraucht"
    MATERIAL ||--o{ SET_BESTANDTEIL : "Rolle Set"
    MATERIAL ||--o{ SET_BESTANDTEIL : "Rolle Bestandteil"
    AUFTRAG {
        text auftrag_nr PK
        text kleidungsstueck "Beschreibung des Stücks"
        date lieferdatum
        text art "Garantie oder Rechnung"
    }
    SCHNEIDERIN {
        text personal_nr PK
        text name
        text qualifikationen "Liste, etwa Leder, Strick"
    }
    ARBEITSSCHRITT {
        text qualifikation "vorausgesetzte Qualifikation als Text"
    }
```

### Lesehilfe

`||` genau eins, `|o` keins oder eins, `|{` eins oder mehrere, `o{` keins, eins oder mehrere. Durchgezogene Linie: Der Key des abhängigen Entitätstyps enthält den des anderen. Gestrichelte Linie: einfacher Verweis.

### Vorlage für den Vergleich

| Frage der Leiterin | A | B |
|---|---|---|
| Wie lange warten Aufträge auf Material? | | |
| Wie oft wurde dieses Stück schon repariert? | | |
| Wer darf Lederarbeiten ausführen? | | |
| Kann der Service ein Stück annehmen, das nicht bei uns gekauft wurde? | | |
| In welchen Sets steckt der Reissverschluss 20 cm? | | |

## Aufgabe

1. Prüfen Sie beide Entwürfe an den fünf Fragen der Leiterin. Notieren Sie je Entwurf «ja» oder «nein» und ein Stichwort.
2. Welche Unterschiede sind Fehler, welcher ist vertretbar?
3. Welchen Entwurf empfehlen Sie als Basis, mit welchen Korrekturen?
4. Formulieren Sie die Regel «Nur wer die Qualifikation besitzt, führt den Arbeitsschritt aus» als vollständigen Satz mit Reaktion. In welchem Entwurf kann das Modell selbst die Regel durchsetzen?

## Ergebnis

Ausgefüllte Tabelle, Liste der Fehler, Empfehlung in zwei Sätzen, Regel als Satz.

> [!TIP]
> Tipps und Lösung: [Lösungen/tag04_architektur_governance/uebung-1_zwei-entwuerfe-vergleichen.md](../Lösungen/tag04_architektur_governance/uebung-1_zwei-entwuerfe-vergleichen.md)
