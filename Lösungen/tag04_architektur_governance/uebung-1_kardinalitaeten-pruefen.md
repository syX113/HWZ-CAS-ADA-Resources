# Kardinalitäten an den Daten prüfen

Aufgabe: [tag04_architektur_governance/uebung-1_kardinalitaeten-pruefen.md](../../tag04_architektur_governance/uebung-1_kardinalitaeten-pruefen.md)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Trennen Sie zwei Fragen: Was soll fachlich gelten? Was liefern die Daten heute? Eine Kardinalität beschreibt das Erste. Bei R3 lohnt der Blick auf den Monatsverlauf und auf die Daten der CRM-Abzüge.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

- R2: Ein Artikel fehlt entweder an allen Tagen oder an keinem. Was spricht damit für «Bestand 0», was für «nicht am Lager geführt»?
- R4: Wie oft steht eine Position nach dem Join im Testbericht, wenn ihr Artikel drei Preisstände hat?

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

R1 und R3 gelten fachlich, die Daten verstossen dagegen. R2 gilt nicht, das Modell wird korrigiert. R4 gilt; der Join braucht zusätzlich das Bestelldatum.

| Regel | Beziehung | Kardinalität | Daten 2025 | Ansatz |
|---|---|---|---|---|
| R1 | KATEGORIE zu ARTIKEL | (0,n) zu (1,1) | 60 Artikel ohne Kategorie | Daten im PIM |
| R2 | ARTIKEL zu BESTAND | (0,n) zu (1,1) | 4'993 von 29'120 Artikeln mit Bestand | Modell korrigieren |
| R3 | KUNDE zu BESTELLUNG | (0,n) zu (1,1) | 1'465 durch Liefertakt, 30 Erfassungsfehler | Lieferung, Quelle |
| R4 | ARTIKEL zu PREISSTAND | (1,n) zu (1,1) | Join ohne Gültigkeitszeitraum | Join über das Datum |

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

#### R1: Artikel zu Kategorie

Die Regel gilt für den Bericht: KATEGORIE (0,n) zu ARTIKEL (1,1). Die 60 Artikel sind unvollständig erfasst. Der Data Steward für die Artikeldaten ergänzt die Kategorien im PIM. Bis dahin ordnet die Pipeline sie einer Platzhalterkategorie «ohne Kategorie» zu, damit die 8'376.48 Franken in der Summe über alle Kategorien nicht fehlen.

Im PIM selbst kann ein Artikel während der Erfassung kurz ohne Kategorie sein. Dieselbe Beziehung hat dann je Ort eine andere Mindestkardinalität: 0 bei der Erfassung, 1 im Bericht.

#### R2: Artikel zu Bestand

Die Regel gilt nicht. Richtig ist ARTIKEL (0,n) zu BESTAND (1,1). Nur 4'993 von 29'120 Artikeln (17.1 %) haben Bestandszeilen. Das Muster spricht für «nicht am Lager geführt» und gegen «Bestand 0»: Jeder dieser Artikel erscheint an allen 357 Tagen, die übrigen an keinem, und keine Zeile zeigt Bestand 0. Bestätigen muss es die Logistik, etwa mit der Sortimentsliste.

Die 8 fehlenden Tage sind ein anderer Fall. Dort ist der Bestand unbekannt, nicht 0. Diese Tage werden als Lieferlücke gemeldet und nicht mit 0 gefüllt.

#### R3: Bestellung zu Kunde

Die Regel gilt fachlich: KUNDE (0,n) zu BESTELLUNG (1,1). Die Daten verstossen aus zwei Gründen dagegen.

- 1'465 Bestellungen von 1'134 Kunden liegen alle zwischen dem 17.11. und dem 31.12.2025. Ihre Nummern liegen im Nummernkreis des CRM. Es sind Kunden, die nach dem letzten Abzug vom 15.11. angelegt wurden. Die Ursache ist der Liefertakt mit drei Vollabzügen im Jahr, also setzen Sie bei der Lieferung an und vereinbaren den Takt mit dem CRM-Team. Bis dahin verweist jede solche Bestellung auf einen Platzhaltersatz mit ihrer Kundennummer, den der nächste Abzug überschreibt.
- 30 Bestellungen mit Nummern ab K9 liegen ausserhalb des Nummernkreises, 24 davon bis zum 15.11. Das sind Erfassungsfehler. Sie kommen in ein Fehlerverzeichnis und werden an der Quelle korrigiert.

#### R4: Artikel zu Preisstand

Die Regel gilt: ARTIKEL (1,n) zu PREISSTAND (1,1). Der Join über `artikel_id` allein verbindet aber jede Position mit allen Preisständen ihres Artikels. Eine Position eines Artikels mit drei Preisständen steht danach dreimal im Testbericht und zählt dreimal zum Umsatz. Darum hat das Ergebnis 121'521 statt 71'633 Zeilen. Die Query läuft trotzdem ohne Fehlermeldung durch.

Eine Antwort an das Controlling könnte so lauten: «Ein Artikel kann im Jahr bis zu drei Preise haben. Unser Testbericht hat jede Bestellposition mit jedem Preis ihres Artikels verbunden statt nur mit dem Preis, der am Bestelltag galt. Dadurch sind viele Positionen doppelt oder dreifach gezählt. Wir korrigieren die Abfrage; Ihr Kontrollwert von 4'299'423.38 Franken stimmt.»

Richtig ist ein Join über `artikel_id` und das Bestelldatum: Es muss zwischen `gueltig_ab` dieses Stands und `gueltig_ab` des nächsten Stands desselben Artikels liegen. Mit diesem Join trifft jede der 71'633 Positionen genau einen Preisstand, und die Summe ist wieder 4'299'423.38 Franken. Der Key eines Preisstands ist (artikel_id, gueltig_ab).

### Typische Denkfehler

- Die Kardinalität auf (0,1) lockern, weil Daten fehlen. Dann gilt eine Bestellung ohne Kunde als erlaubt, und beide Fehler aus R3 fallen aus jeder Prüfung heraus.
- Die 8 fehlenden Lagertage mit Bestand 0 füllen. Dort ist der Bestand unbekannt, nicht 0.
- Die Differenz im Testbericht mit stornierten Bestellungen erklären. Die Stornierungen machen 740'262.21 Franken aus und sind in den 71'633 gültigen Positionen gar nicht enthalten.

</details>
