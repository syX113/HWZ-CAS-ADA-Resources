# Befunde einordnen

<details>
<summary>Tipp 1</summary>

Qualität ist Eignung für einen Zweck. Nennen Sie je Befund zuerst einen Zweck, für den er stört, und einen, für den er nicht stört. Erst dann lohnt die Frage nach der Dimension.

</details>

<details>
<summary>Tipp 2</summary>

Zwei der fünf Befunde sind keine Mängel der gelieferten Daten. Bei einem liegt der Fehler beim Lesen, beim anderen gibt es den gesuchten Wert gar nicht. Prävention wirkt dort, wo der Fehler entsteht; das ist selten die Plattform.

</details>

<details>
<summary>Lösung</summary>

| Nr. | Mangel? | Stört für | Dimension | Ansatz |
|---|---|---|---|---|
| B1 | nein | nicht für «Ansichten je Kanal»; für «Weg zur Bestellung je Kunde» fehlen nur Besucher, die sich nie anmelden | Vollständigkeit, hier erfüllt | Prävention im Tracker: kunde_id ab der Anmeldung mitliefern; Vorgabe nur für angemeldete Besucher |
| B2 | ja | Umsatz, Positionen je Bestellung | 123: Vollständigkeit der Lieferung; 18: Konsistenz, Verweis ins Leere | Erkennung in der Strecke: leere Bestelldatei bei gefüllter Positionsdatei als Fehler melden, Nachlieferung anfordern; die 18 ins Fehlerverzeichnis, Korrektur an der Quelle |
| B3 | ja | Umsatz | Gültigkeit, Format | Korrektur in der Strecke: Komma in Punkt umwandeln statt verwerfen; Prävention am Export des Shops |
| B4 | kein Mangel der Daten | Retouren je Grund, Anzeige im Bericht | keine; die Datei ist korrekt, die Strecke liest sie falsch | Korrektur: mit Latin-1 lesen; Prävention: Kodierung in der Vereinbarung mit der liefernden Stelle festhalten |
| B5 | ja | Auswertungen nach Region | Konsistenz zwischen Ort und Region; welcher Wert stimmt, ist eine Frage der Genauigkeit | Erkennung mit einem Ortsverzeichnis als Referenz; Korrektur an der Quelle im CRM |

### Begründungen

**B1.** Die 27.1 % sind Ereignisse von Besuchern, die sich nie anmelden. Ihnen fehlt keine Kundennummer, sie haben keine. Ein Mangel wäre ein Ereignis ohne kunde_id von einem Besucher, der in anderen Ereignissen eine trägt. Davon gibt es im Kursstand keines.

**B2.** Zwei Ursachen, zwei Ansätze. Die leere Datei vom 12.2. ist eine unvollständige Lieferung; die Bestellungen existieren, sind aber nicht angekommen. Die Nummern ab B99 liegen ausserhalb des Nummernkreises und sind Erfassungsfehler. Eine Datei mit 0 Byte darf die Strecke nicht als «keine Bestellungen» verstehen.

**B3.** Der Wert ist richtig, nur falsch geschrieben. Verwerfen kostet 985.52 Umsatz, Korrigieren nichts. Die Korrektur wird im Fehlerverzeichnis festgehalten und an das Shop-Team gemeldet, damit der Export künftig stimmt.

**B4.** Nicht jeder Befund ist ein Qualitätsmangel. Die Datei ist in sich korrekt; es fehlt die Angabe, wie sie zu lesen ist. Das gehört in die Vereinbarung.

**B5.** Nur 206 von 2'056 Kunden mit Ort Beijing tragen die Region Beijing. Das ist kein Einzelfall, sondern ein Muster. Welcher der beiden Werte stimmt, zeigt nur eine Referenz von aussen, etwa ein Ortsverzeichnis mit Postleitzahlen. In der Plattform zu raten, ersetzt eine Ungenauigkeit durch eine andere.

### Beispiel einer Vorgabe (B3)

| Teil | Inhalt |
|---|---|
| Messgrösse | Anteil der Bestellpositionen mit gültigem Einzelpreis (Zahl mit Dezimalpunkt, nicht negativ) je Tageslieferung |
| Schwelle | 100 % |
| Reaktion | abweichende Zeile ins Fehlerverzeichnis; Komma automatisch korrigieren; Meldung an das Shop-Team |
| Zuständigkeit | Data Steward Shop für die Regel; Plattformteam für die Umsetzung |

Eine Vorgabe für B1 betrifft nur Ereignisse nach einer Anmeldung, etwa: Anteil dieser Ereignisse ohne kunde_id je Lieferung höchstens 0.1 %, Meldung an die Web-Analyse.

### Typische Denkfehler

- Jeden Befund als Mangel behandeln (B1, B4). Dann fliesst Aufwand in Dinge, die für keinen Zweck stören.
- Mängel der Quelle in der Plattform beheben (B2, B5). Die Korrektur muss bei jeder Lieferung wiederholt werden, und andere Nutzer der Quelle sehen weiter falsche Werte.

</details>
