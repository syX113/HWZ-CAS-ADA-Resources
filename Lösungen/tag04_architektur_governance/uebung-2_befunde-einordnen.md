# Befunde einordnen

Aufgabe: [tag04_architektur_governance/uebung-2_befunde-einordnen.md](../../tag04_architektur_governance/uebung-2_befunde-einordnen.md)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Qualität ist Eignung für einen Zweck. Suchen Sie für jeden Befund zuerst einen Zweck, für den er stört, und einen, für den er nicht stört. Erst dann lohnt sich die Frage nach der Dimension.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Zwei der fünf Befunde sind keine Mängel der gelieferten Daten. Bei einem liegt der Fehler beim Lesen, beim anderen gibt es den gesuchten Wert gar nicht. Prävention wirkt dort, wo der Fehler entsteht, und das ist selten die Plattform.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

| Nr. | Mangel? | Stört für | Dimension | Ansatz |
|---|---|---|---|---|
| B1 | ja | Umsatz | Validity | Korrektur in der Pipeline, Prävention am Export des Shops |
| B2 | nein | weder «Ansichten je Kanal» noch «Weg zur Bestellung je Kunde» | Completeness, hier erfüllt | Prävention im Tracker |
| B3 | ja | Auswertungen nach Region | Consistency, Accuracy | Erkennung mit einer Referenz, Korrektur im CRM |
| B4 | ja | Umsatz, Positionen je Bestellung | Completeness, Consistency | Erkennung in der Pipeline, Korrektur an der Quelle |
| B5 | nein | Retouren je Grund, Anzeige im Bericht | keine | Korrektur beim Lesen, Prävention in der Vereinbarung |

Bei B5 ist die Datei korrekt; die Pipeline liest sie falsch. Die einzelnen Ansätze sind unter «Begründung» erklärt.

#### Vorgabe für B1

| Teil | Inhalt |
|---|---|
| Messgrösse | Anteil der Bestellpositionen mit gültigem Einzelpreis je Tageslieferung |
| Schwelle | 100 % |
| Reaktion | abweichende Zeile ins Fehlerverzeichnis, Komma automatisch korrigieren, Meldung an das Shop-Team |
| Zuständigkeit | Data Steward für die Shopdaten für die Regel, Plattformteam für die Umsetzung |

Gültig heisst hier: eine Zahl mit Dezimalpunkt, nicht negativ.

Eine Vorgabe für B2 betrifft nur Events nach einer Anmeldung, etwa so: Höchstens 0.1 % dieser Events je Lieferung sind ohne kunde_id, sonst geht eine Meldung an die Web-Analyse.

### Begründung

#### B1: korrigieren statt verwerfen

Der Wert ist richtig, nur falsch geschrieben. Verwerfen kostet 985.52 Umsatz, Korrigieren nichts. Die Pipeline wandelt das Komma in einen Punkt um. Die Korrektur wird im Fehlerverzeichnis festgehalten und an das Shop-Team gemeldet, damit der Export künftig stimmt.

#### B2: kein Mangel

Die 27.1 % sind Events von Besuchern, die sich nie anmelden. Ihnen fehlt keine Kundennummer, sie haben keine. Ein Mangel wäre ein Event ohne kunde_id von einem Besucher, der in anderen Events eine trägt. Davon gibt es im Datenbestand keines.

Für «Weg zur Bestellung je Kunde» fehlen damit nur Besucher, die sich nie anmelden. Prävention im Tracker heisst: Die kunde_id wird ab der Anmeldung in jedem Event mitgeliefert.

#### B3: ein Muster, keine Einzelfälle

Nur 206 von 2'056 Kunden mit Ort Beijing tragen die Region Beijing. Ort und Region widersprechen sich, das betrifft die Consistency. Welcher der beiden Werte stimmt, betrifft die Accuracy, und das zeigt nur eine Referenz von aussen, etwa ein Ortsverzeichnis mit Postleitzahlen. In der Plattform zu raten, ersetzt eine Ungenauigkeit durch eine andere. Korrigiert wird an der Quelle im CRM.

#### B4: zwei Ursachen, zwei Ansätze

- 123 Positionen: Die leere Datei vom 12.2. ist eine unvollständige Lieferung. Die Bestellungen existieren, sind aber nicht angekommen. Eine Datei mit 0 Byte darf die Pipeline nicht als «keine Bestellungen» verstehen. Sie meldet eine leere Bestelldatei bei gefüllter Positionsdatei als Fehler, und die Nachlieferung wird angefordert.
- 18 Positionen: Die Nummern ab B99 liegen ausserhalb des Nummernkreises. Es sind Erfassungsfehler, die ins Leere verweisen. Sie kommen ins Fehlerverzeichnis und werden an der Quelle korrigiert.

#### B5: Fehler beim Lesen

Nicht jeder Befund ist ein Qualitätsmangel. Die Datei ist in sich korrekt; es fehlt die Angabe, wie sie zu lesen ist. Korrigiert wird, indem die Pipeline sie mit Latin-1 liest. Damit es nicht wieder vorkommt, wird das Encoding in der Vereinbarung mit der liefernden Stelle festgehalten.

### Typische Denkfehler

- Jeden Befund als Mangel behandeln (B2, B5). Dann fliesst Aufwand in Dinge, die für keinen Zweck stören.
- Mängel der Quelle in der Plattform beheben (B3, B4). Die Korrektur muss bei jeder Lieferung wiederholt werden, und andere Nutzer der Quelle sehen weiter falsche Werte.
- Zeilen mit ungültigem Format verwerfen (B1). Der Wert ist richtig; verworfen fehlen 985.52 im Umsatz.

</details>
