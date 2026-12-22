# Befunde einordnen

Aufgabe: [tag04_architektur_governance/uebung-2_befunde-einordnen.md](../../tag04_architektur_governance/uebung-2_befunde-einordnen.md)

<details>
<summary><strong>Tipp 1</strong></summary>

Daten sind gut genug, wenn sie sich für einen Zweck eignen. Suchen Sie deshalb für jeden Befund zuerst einen Zweck, für den er stört, und einen, für den er nicht stört. Die Dimension kommt danach.

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Zwei der fünf Befunde sind keine Mängel der gelieferten Daten. Beim einen liegt der Fehler beim Lesen, beim anderen gibt es den gesuchten Wert gar nicht. Prävention setzt dort an, wo der Fehler entsteht, und das ist selten die Plattform.

</details>

<details>
<summary><strong>Lösung</strong></summary>

| Nr. | Mangel? | stört für | stört nicht für | Dimension |
|---|---|---|---|---|
| B1 | ja | Umsatz | verkaufte Stück je Artikel | Validity |
| B2 | nein | keinen heutigen Zweck | Ansichten je Kanal, Weg zur Bestellung je Kunde | Completeness, hier erfüllt |
| B3 | ja | Auswertungen nach Region | Umsatz je Land | Consistency, Accuracy |
| B4 | ja | Umsatz, Positionen je Bestellung | Lagerbestand je Tag | Completeness, Consistency |
| B5 | nein | Anzeige des Grundes im Bericht | Zahl der Retouren je Code | keine, die Datei ist korrekt |

### B1: Dezimalkomma

Der Wert stimmt, nur die Schreibweise nicht. Die Pipeline wandelt das Komma in einen Punkt um, hält die Korrektur im Fehlerverzeichnis fest und meldet sie dem Shop-Team, damit der Export künftig stimmt. Werden die Zeilen verworfen, fehlen 985.52 Franken im Umsatz.

### B2: Events ohne kunde_id

Die 27.1 % stammen von Besuchern, die sich nie anmelden. Ihnen fehlt keine Kundennummer, sie haben keine. Ein Mangel wäre ein Event ohne kunde_id von einem Besucher, der in anderen Events eine trägt, und davon gibt es im Datenbestand keines. Vorbeugen kann das Team im Tracker: Ab der Anmeldung liefert er die kunde_id in jedem Event mit.

### B3: Beijing mit Region Shanghai

Nur 206 von 2'056 Kunden mit Ort Beijing tragen die Region Beijing, es ist also kein Einzelfall. Dass sich Ort und Region widersprechen, betrifft die Consistency. Welcher der beiden Werte stimmt, ist eine Frage der Accuracy und lässt sich nur mit einer Referenz von aussen klären, etwa einem Ortsverzeichnis mit Postleitzahlen. Damit erkennt die Plattform die Fälle. Korrigiert werden sie im CRM, sonst muss die Korrektur bei jeder Lieferung wiederholt werden, und andere Nutzer des CRM sehen weiter falsche Werte.

### B4: Positionen ohne Bestellung

Der Befund hat zwei Ursachen.

- 123 Positionen gehören zur leeren Bestelldatei vom 12.2. Die Bestellungen gibt es, sie sind nur nicht angekommen. Die Pipeline darf eine Datei mit 0 Byte nicht als «keine Bestellungen» verstehen. Sie meldet eine leere Bestelldatei bei gefüllter Positionsdatei als Fehler, und die Nachlieferung wird angefordert.
- 18 Positionen tragen Nummern ab B99, die ausserhalb des Nummernkreises liegen. Das sind Erfassungsfehler. Sie kommen ins Fehlerverzeichnis und werden an der Quelle korrigiert.

### B5: Falsch gelesene Zeichen

Die Datei ist in Ordnung, die Pipeline liest sie falsch. Mit dem Encoding Latin-1 gelesen, stimmt die Anzeige. Damit das bei der nächsten Datei nicht wieder passiert, wird das Encoding in der Vereinbarung mit der liefernden Stelle festgehalten.

### Beispiel für eine Vorgabe (B1)

| Teil | Inhalt |
|---|---|
| Messgrösse | Anteil der Bestellpositionen mit gültigem Einzelpreis je Tageslieferung; gültig heisst eine Zahl mit Dezimalpunkt, nicht negativ |
| Schwelle | 100 % |
| Reaktion | abweichende Zeile ins Fehlerverzeichnis, Komma automatisch korrigieren, Meldung an das Shop-Team |
| Zuständigkeit | Data Steward für die Shopdaten für die Regel, Plattformteam für die Umsetzung |

Eine Vorgabe für B2 dürfte sich nur auf Events nach einer Anmeldung beziehen, etwa so: Höchstens 0.1 % dieser Events je Lieferung sind ohne kunde_id, sonst geht eine Meldung an die Web-Analyse.

</details>
