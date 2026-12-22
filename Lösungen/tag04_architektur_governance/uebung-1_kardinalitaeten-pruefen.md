# Kardinalitäten an den Daten prüfen

Aufgabe: [tag04_architektur_governance/uebung-1_kardinalitaeten-pruefen.md](../../tag04_architektur_governance/uebung-1_kardinalitaeten-pruefen.md)

<details>
<summary><strong>Tipp 1</strong></summary>

Trennen Sie zwei Fragen: Was soll fachlich gelten, und was liefern die Daten heute? Die Kardinalität beschreibt das Erste. Bei R3 hilft der Blick auf den Monatsverlauf und auf die Daten der drei CRM-Abzüge.

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

- R2: Ein Artikel fehlt entweder an allen Tagen oder an keinem. Spricht das eher für «Bestand 0» oder für «nicht am Lager geführt»?
- R4: Wie oft steht eine Position nach dem Join im Testbericht, wenn ihr Artikel drei Preisstände hat?

</details>

<details>
<summary><strong>Lösung</strong></summary>

R1, R3 und R4 gelten fachlich. R2 gilt nicht, dort ist das Modell falsch.

| Regel | Kardinalität | Daten 2025 | Wo ansetzen? |
|---|---|---|---|
| R1 | KATEGORIE (0,n) zu ARTIKEL (1,1) | 60 Artikel ohne Kategorie | bei den Daten im PIM |
| R2 | ARTIKEL (0,n) zu BESTAND (1,1) | 4'993 von 29'120 Artikeln mit Bestand | beim Modell |
| R3 | KUNDE (0,n) zu BESTELLUNG (1,1) | 1'465 Fälle durch den Liefertakt, 30 Erfassungsfehler | bei der Lieferung und an der Quelle |
| R4 | ARTIKEL (1,n) zu PREISSTAND (1,1) | in Ordnung | beim Join im Testbericht |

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

Bei einer durchgezogenen Linie enthält der Key des abhängigen Entitätstyps den des anderen, bei einer gestrichelten nicht.

### R1: Kategorie eines Artikels

Die 60 Artikel sind unvollständig erfasst. Der Data Steward für die Artikeldaten ergänzt ihre Kategorien im PIM. Bis dahin ordnet die Pipeline sie einer Platzhalterkategorie «ohne Kategorie» zu, sonst fehlen in der Summe über alle Kategorien 8'376.48 Franken.

Während der Erfassung im PIM kann ein Artikel kurz ohne Kategorie sein. Dort ist die Mindestkardinalität 0, im Bericht 1.

### R2: Bestand eines Artikels

Nur 4'993 von 29'120 Artikeln (17.1 %) haben Bestandszeilen. Diese erscheinen an allen 357 Tagen, die übrigen an keinem, und keine Zeile zeigt Bestand 0. Vermutlich werden die übrigen Artikel gar nicht am Lager geführt. Bestätigen kann das die Logistik, etwa mit der Sortimentsliste.

An den 8 Tagen ohne Daten ist der Bestand aller Artikel unbekannt. Diese Tage werden als Lieferlücke gemeldet. Mit 0 gefüllt, sähe es im Bericht aus, als wären alle Lager leer gewesen.

### R3: Kunde einer Bestellung

1'465 Bestellungen von 1'134 Kunden liegen alle zwischen dem 17.11. und dem 31.12.2025, und ihre Nummern gehören zum Nummernkreis des CRM. Diese Kunden wurden nach dem letzten Abzug vom 15.11. angelegt. Ursache ist der Liefertakt mit drei Vollabzügen im Jahr, und der wird mit dem CRM-Team neu vereinbart. Bis dahin verweist jede dieser Bestellungen auf einen Platzhaltersatz mit ihrer Kundennummer, den der nächste Abzug überschreibt.

Die anderen 30 Bestellungen tragen Nummern ab K9, die das CRM nicht vergibt. 24 davon fallen in die Zeit bis zum 15.11. Das sind Erfassungsfehler. Sie kommen in ein Fehlerverzeichnis und werden an der Quelle korrigiert.

Die Kardinalität wegen der fehlenden Kunden auf (0,1) zu lockern, hilft nicht. Eine Bestellung ohne Kunde wäre dann erlaubt, und keine Prüfung würde die beiden Fehler noch melden.

### R4: Testbericht und Preisstände

Der Join über `artikel_id` allein verbindet jede Position mit allen Preisständen ihres Artikels. Hat der Artikel drei Preisstände, steht die Position dreimal im Testbericht und zählt dreimal zum Umsatz. So werden aus 71'633 Zeilen 121'521, ohne dass eine Fehlermeldung erscheint. Stornierungen erklären die Differenz nicht, sie sind in den 71'633 gültigen Positionen nicht enthalten.

Eine Antwort an das Controlling könnte so lauten:

> Ein Artikel kann im Jahr bis zu drei Preise haben. Unser Testbericht hat jede Bestellposition mit jedem Preis ihres Artikels verbunden statt nur mit dem Preis, der am Bestelltag galt. Dadurch sind viele Positionen doppelt oder dreifach gezählt. Wir korrigieren die Abfrage; Ihr Kontrollwert von 4'299'423.38 Franken stimmt.

Der Join braucht neben `artikel_id` auch das Bestelldatum. Es muss am oder nach dem `gueltig_ab` des Preisstands liegen und vor dem `gueltig_ab` des nächsten Preisstands desselben Artikels. Damit trifft jede der 71'633 Positionen genau einen Preisstand, und die Summe ist wieder 4'299'423.38 Franken. Der Key eines Preisstands ist (artikel_id, gueltig_ab).

</details>
