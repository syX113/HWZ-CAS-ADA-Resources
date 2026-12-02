# Kardinalitäten an den Daten prüfen

Aufgabe: [tag04_architektur_governance/uebung-1_kardinalitaeten-pruefen.md](../../tag04_architektur_governance/uebung-1_kardinalitaeten-pruefen.md)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Trennen Sie zwei Fragen: Was soll fachlich gelten? Was liefern die Daten heute? Eine Kardinalität beschreibt das Erste. Bei R1 lohnt der Blick auf den Monatsverlauf und auf die Daten der CRM-Abzüge.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

- R3: Ein Artikel fehlt entweder an allen Tagen oder an keinem. Was spricht damit für «Bestand 0», was für «nicht am Lager geführt»?
- R4: Ein Artikel hat im Mittel 49'429 / 29'120 = 1.70 Preisstände. Wie oft erscheint eine Position nach dem Join?

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

R1 und R2 gelten fachlich, die Daten verletzen sie. R3 gilt nicht, das Modell wird korrigiert. R4 gilt; der Join braucht zusätzlich das Datum. Schätzung für R4: 4'299'423.38 × 1.70 ≈ 7.3 Mio.

| Beziehung | Kardinalität | Befund 2025 | Ansatz |
|---|---|---|---|
| KUNDE zu BESTELLUNG | (0,n) zu (1,1) | 1'465 durch Liefertakt, 30 Erfassungsfehler | Lieferung, Quelle |
| KATEGORIE zu ARTIKEL | (0,n) zu (1,1) | 60 Artikel ohne Kategorie | Daten im PIM |
| ARTIKEL zu BESTAND | (0,n) zu (1,1) | 4'993 von 29'120 Artikeln mit Bestand | Modell korrigieren |
| ARTIKEL zu PREISSTAND | (1,n) zu (1,1) | Fan-out ohne Gültigkeitszeitraum | Join über das Datum |

```mermaid
erDiagram
    KUNDE ||..o{ BESTELLUNG : "gibt auf"
    BESTELLUNG ||--|{ BESTELLPOSITION : "enthält"
    ARTIKEL ||..o{ BESTELLPOSITION : "wird bestellt"
    KATEGORIE ||..o{ ARTIKEL : "ordnet ein"
    ARTIKEL ||--|{ PREISSTAND : "hat"
    ARTIKEL ||--o{ BESTAND : "wird gelagert"
    LAGER ||..o{ BESTAND : "führt"
```

Durchgezogene Linie: Der Key des abhängigen Entitätstyps enthält den des anderen. Gestrichelte Linie: einfacher Verweis.

### Begründung

#### R1: Bestellung zu Kunde

Die Regel gilt fachlich: KUNDE (0,n) zu BESTELLUNG (1,1). Die Daten verletzen sie aus zwei Gründen.

- **1'465 Bestellungen** von 1'134 Kunden liegen alle zwischen dem 17.11. und dem 31.12.2025. Ihre Nummern liegen im Nummernkreis des CRM. Es sind Kunden, die nach dem letzten Abzug vom 15.11. angelegt wurden. Ursache ist der Liefertakt mit drei Vollabzügen im Jahr. Ansatz: Liefertakt mit dem CRM-Team vereinbaren. Bis dahin verweist jede solche Bestellung auf einen Platzhaltersatz mit ihrer Kundennummer, den der nächste Abzug überschreibt.
- **30 Bestellungen** mit Nummern ab K9 liegen ausserhalb des Nummernkreises, 24 davon bis zum 15.11. Das sind Erfassungsfehler. Ansatz: Fehlerverzeichnis, Korrektur an der Quelle.

#### R2: Artikel zu Kategorie

Die Regel gilt für den Bericht: KATEGORIE (0,n) zu ARTIKEL (1,1). Die 60 Artikel sind unvollständig erfasst. Ansatz: Der Data Steward Artikel ergänzt die Kategorien im PIM. Bis dahin ordnet die Pipeline sie einer Platzhalterkategorie «ohne Kategorie» zu, damit die 8'376.48 in der Summe über alle Kategorien nicht fehlen.

Im PIM selbst kann ein Artikel während der Erfassung kurz ohne Kategorie sein. Dieselbe Beziehung hat dann je Ort eine andere Mindestkardinalität: 0 bei der Erfassung, 1 im Bericht.

#### R3: Artikel zu Bestand

Die Regel gilt nicht. Richtig ist ARTIKEL (0,n) zu BESTAND (1,1). Nur 4'993 von 29'120 Artikeln (17.1 %) haben Bestandszeilen. Das Muster spricht für «nicht am Lager geführt» und gegen «Bestand 0»: Jeder dieser Artikel erscheint an allen 357 Tagen, die übrigen an keinem, und keine Zeile zeigt Bestand 0. Bestätigen muss es die Logistik, etwa mit der Sortimentsliste.

Die 8 fehlenden Tage sind ein anderer Fall. Dort ist der Bestand unbekannt, nicht 0. Diese Tage werden als Lieferlücke gemeldet und nicht mit 0 gefüllt.

#### R4: Artikel zu Preisstand

Schätzung: 4'299'423.38 × 1.70 ≈ 7.3 Mio. Ergebnis: 121'521 Zeilen statt 71'633 (Faktor 1.70) und 7'348'742.74 Umsatz (Faktor 1.71).

Ursache ist ARTIKEL (1,n) zu PREISSTAND (1,1). Jede Position wird mit allen Preisständen ihres Artikels kombiniert und mehrfach gezählt. Richtig ist ein Join über `artikel_id` und das Bestelldatum: Es muss zwischen `gueltig_ab` dieses Stands und `gueltig_ab` des nächsten Stands desselben Artikels liegen. Der Key eines Preisstands ist (artikel_id, gueltig_ab).

### Typische Denkfehler

- Die Kardinalität auf (0,1) lockern, weil Daten fehlen. Dann gilt eine Bestellung ohne Kunde als erlaubt, und beide Fehler aus R1 verschwinden aus jeder Prüfung.
- Die 8 fehlenden Lagertage mit Bestand 0 füllen. Dort ist der Bestand unbekannt, nicht 0.

</details>
