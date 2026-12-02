# Umsatz je Land freigeben

Aufgabe: [tag04_architektur_governance/uebung-2_umsatz-je-land-freigeben.md](../../tag04_architektur_governance/uebung-2_umsatz-je-land-freigeben.md)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Lesen Sie die Tabelle Zeile für Zeile. Was erfährt eine Mitarbeiterin über einen einzelnen Kunden, wenn hinter einem Land nur eine Kundennummer steht? Die Stufe einer Tabelle richtet sich nach ihrer empfindlichsten Zeile.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Der Vorschlag fragt nach der Zahl der Kunden, nicht nach der Höhe des Umsatzes. Überlegen Sie bei Hong Kong, ob sich zeigen lässt, dass mindestens 5 Kunden dahinterstehen. Bei Netherlands hilft die Frage, wessen Umsatz die Zeile eigentlich zeigt.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

| Frage | Antwort |
|---|---|
| Stufe heute | vertraulich, wegen der Zeilen mit genau einer Kundennummer, etwa Singapore |
| EIRE | geht in «übrige Länder» auf; nur 3 Kundennummern, trotz 276'113.07 GBP |
| Hong Kong | geht in «übrige Länder» auf; ohne Kundennummer lässt sich die Mindestgrösse nicht zeigen |
| Netherlands | bleibt nach dem Vorschlag einzeln, 9 Kundennummern |
| Schutz genügt? | nein; Netherlands zeigt faktisch den Umsatz eines Kunden, deshalb eine zweite Regel für den Anteil des grössten Kunden |

Rollen:

| Rolle | Aufgabe |
|---|---|
| Data Owner des Altsystem-Umsatzes, etwa die Leitung Controlling | genehmigt Regel und Einstufung, nachdem sie die Datenschutzstelle angehört hat |
| Data Custodian, das Plattformteam | setzt die zusammengefasste View um; nur sie wird im Intranet freigegeben |
| Data Steward | hält Einstufung und Regel im Data Catalog fest, damit andere Berichte dieselbe Regel anwenden |

### Begründung

#### Einstufung

In 9 Ländern steht genau eine Kundennummer hinter der Zeile. Die Zeile zeigt dann den Jahresumsatz eines bestimmten Kunden, etwa Singapore mit 21'279.29 GBP oder Iceland mit 4'085.18 GBP. Gegenüber diesem Kunden ist das ein Geschäftsgeheimnis. Ist der Kunde eine natürliche Person, etwa eine Einzelfirma, sind es zudem Personendaten. Das Altsystem zeigt nicht, ob es so ist; im Zweifel werden die Zeilen wie Personendaten behandelt. Besonders schützenswerte Daten sind es nicht, deshalb vertraulich und nicht streng vertraulich.

Nach dem Maximumprinzip bestimmt die empfindlichste Zeile die Stufe der ganzen Tabelle. Vertrauliche Daten gehören nicht in ein Intranet für alle Mitarbeitenden.

#### Die drei Länder

EIRE verschwindet als eigene Zeile, obwohl es nach United Kingdom den grössten Umsatz hat. Gerade weil nur 3 Kunden dahinterstehen, verrät die Zeile viel über jeden von ihnen.

Hong Kong hat 288 Rechnungszeilen, aber keine Kundennummer. Es könnten viele Kunden sein oder einer. Wer die Mindestgrösse nicht zeigen kann, fasst zusammen.

Netherlands erfüllt den Vorschlag mit 9 Kundennummern und bleibt einzeln.

Aus demselben Grund wie EIRE gehen auch Unspecified (4) und European Community (1) in «übrige Länder» auf. Beide sind keine Länder und gehören in der Codeliste ohnehin zu «nicht zuordenbar».

#### Zweite Regel

In Netherlands entfallen 98.1 % des Umsatzes auf eine Kundennummer. Die Zeile zeigt damit fast genau den Umsatz dieses Kunden, auch wenn 8 weitere dahinterstehen. Die Mindestgrösse schützt hier nicht. Eine zweite Regel begrenzt deshalb den Anteil des grössten Kunden an einer Zeile, etwa auf 85 %. Die Schwelle legt der Data Owner fest. Im ganzen Bestand betrifft sie auch Australia, wo der grösste Kunde 90.2 % des Umsatzes ausmacht.

Zum Umfang: Nach der Mindestgrösse allein hat die Tabelle 20 statt 38 Zeilen, die Zeile «übrige Länder» umfasst 353'651.22 GBP. Mit der zweiten Regel bei 85 % bleiben 18 Zeilen. Für die Antworten braucht es diese Zahlen nicht.

### Typische Denkfehler

- EIRE wegen des hohen Umsatzes einzeln lassen. Die Regel fragt nach der Zahl der Kunden; ein hoher Umsatz bei wenigen Kunden ist besonders aufschlussreich.
- Hong Kong einzeln lassen, weil keine Kundennummer da ist und die Zeile deshalb anonym wirke. Fehlt die Kundennummer, ist die Zahl der Kunden unbekannt, nicht gross.
- Die Mindestgrösse für ausreichend halten. Netherlands zeigt, dass eine Zeile mit 9 Kunden praktisch einen einzigen beschreiben kann.

</details>
