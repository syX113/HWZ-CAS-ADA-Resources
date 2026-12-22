# Umsatz je Land freigeben

Aufgabe: [tag04_architektur_governance/uebung-2_umsatz-je-land-freigeben.md](../../tag04_architektur_governance/uebung-2_umsatz-je-land-freigeben.md)

<details>
<summary><strong>Tipp 1</strong></summary>

Lesen Sie die Tabelle Zeile für Zeile. Was erfährt eine Mitarbeiterin über einen einzelnen Kunden, wenn hinter einem Land nur eine Kundennummer steht? Die Stufe einer Tabelle richtet sich nach ihrer empfindlichsten Zeile.

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Der Vorschlag fragt nach der Zahl der Kunden, die Höhe des Umsatzes spielt keine Rolle. Lässt sich bei Hong Kong zeigen, dass mindestens 5 Kunden dahinterstehen? Und wessen Umsatz zeigt die Zeile Netherlands eigentlich?

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Einstufung

Die Tabelle ist in der heutigen Form vertraulich. In 9 Ländern steht genau eine Kundennummer hinter der Zeile, etwa bei Singapore mit 21'279.29 GBP oder bei Iceland mit 4'085.18 GBP. Die Zeile zeigt dann den Jahresumsatz eines bestimmten Kunden, und das ist gegenüber diesem Kunden ein Geschäftsgeheimnis. Ist der Kunde eine natürliche Person, etwa eine Einzelfirma, sind es zudem Personendaten. Ob das so ist, zeigt das Altsystem nicht; im Zweifel werden die Zeilen wie Personendaten behandelt. Besonders schützenswert sind die Daten nicht, deshalb genügt die Stufe vertraulich.

Nach dem Maximumprinzip bestimmen diese Zeilen die Stufe der ganzen Tabelle. In ein Intranet für alle Mitarbeitenden gehört sie so nicht.

### Die drei Länder nach dem Vorschlag

| Land | Entscheidung | Grund |
|---|---|---|
| EIRE | in «übrige Länder» | nur 3 Kundennummern |
| Hong Kong | in «übrige Länder» | ohne Kundennummer lässt sich die Mindestgrösse nicht zeigen |
| Netherlands | bleibt einzeln | 9 Kundennummern |

EIRE fällt weg, obwohl es nach United Kingdom den grössten Umsatz hat. Hinter den 276'113.07 GBP stehen nur 3 Kunden, die Zeile verrät also viel über jeden von ihnen.

Bei Hong Kong fehlt die Kundennummer in allen 288 Rechnungszeilen. Es könnten viele Kunden sein oder ein einziger. Die Zeile wirkt anonym, nachweisen lässt sich das aber nicht.

Auch Unspecified (4) und European Community (1) gehen in «übrige Länder» auf. Beide sind keine Länder und gehören in der Codeliste ohnehin zu «nicht zuordenbar».

### Eine zweite Regel

Der Vorschlag schützt nicht in jeder Zeile. In Netherlands entfallen 98.1 % des Umsatzes auf eine Kundennummer. Die Zeile zeigt damit fast genau den Umsatz dieses Kunden, auch wenn 8 weitere dahinterstehen. Es braucht zusätzlich eine Grenze für den Anteil des grössten Kunden, etwa 85 %. Die Schwelle legt der Data Owner fest. Im ganzen Bestand betrifft die zweite Regel auch Australia mit 90.2 %.

Mit der Mindestgrösse allein hat die Tabelle noch 20 statt 38 Zeilen, die Zeile «übrige Länder» umfasst 353'651.22 GBP. Mit beiden Regeln bleiben 18 Zeilen.

### Rollen

- Der Data Owner für den Umsatz des Altsystems, etwa die Leitung Controlling, genehmigt Regel und Einstufung, nachdem er die Datenschutzstelle angehört hat.
- Das Plattformteam als Data Custodian setzt die zusammengefasste View um. Nur diese View wird im Intranet freigegeben.
- Der Data Steward hält Einstufung und Regel im Data Catalog fest, damit andere Berichte dieselbe Regel anwenden.

</details>
