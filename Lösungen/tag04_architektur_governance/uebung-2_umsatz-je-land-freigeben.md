# Umsatz je Land freigeben

<details>
<summary>Tipp 1</summary>

Lesen Sie die Tabelle zeilenweise. Was erfährt eine Leserin über einen einzelnen Kunden, wenn hinter einem Land nur eine Kundennummer steht? Die Stufe einer Tabelle richtet sich nach ihrer empfindlichsten Zeile.

</details>

<details>
<summary>Lösung</summary>

### 1. Einstufung: vertraulich

In 9 Ländern steht genau eine Kundennummer hinter der Zeile. Die Zeile zeigt dann den Jahresumsatz eines bestimmten Kunden, etwa Singapore mit 21'279.29 GBP. Das ist ein Geschäftsgeheimnis gegenüber diesem Kunden. Ist der Kunde eine natürliche Person, etwa eine Einzelfirma, sind es zudem Personendaten. Ob das zutrifft, ist im Altsystem nicht erkennbar; im Zweifel werden die Zeilen wie Personendaten behandelt. Besonders schützenswerte Daten sind es nicht, deshalb vertraulich und nicht streng vertraulich.

Nach dem Maximumprinzip bestimmt die empfindlichste Zeile die Stufe der ganzen Tabelle. Vertrauliche Daten gehören nicht in ein Intranet für alle Mitarbeitenden.

### 2. Regel mit Mindestgrösse 5

- 19 Länder mit mindestens 5 Kundennummern bleiben einzeln.
- 18 Länder mit 1 bis 4 Kundennummern und Hong Kong werden zur Zeile «übrige Länder» zusammengefasst, zusammen 353'651.22 GBP.
- Die Tabelle hat danach 20 statt 38 Zeilen und kann als intern gelten.

Hong Kong: Ohne Kundennummer lässt sich nicht zeigen, dass mindestens 5 Kunden dahinterstehen. Wer es nicht zeigen kann, fasst zusammen. Unspecified (4) und European Community (1) fallen schon unter die Schwelle; sie sind zudem keine Länder und gehören in der Codeliste zu «nicht zuordenbar». EIRE verschwindet trotz 276'113.07 GBP als eigene Zeile, weil nur 3 Kundennummern dahinterstehen. Die Regel fragt nach der Zahl der Kunden, nicht nach der Höhe des Umsatzes.

### 3. Rollen

| Rolle | Aufgabe |
|---|---|
| Data Owner des Altsystem-Umsatzes, etwa Leitung Controlling | genehmigt Regel und Einstufung, berät sich mit der Datenschutzstelle |
| Data Custodian, Plattformteam | setzt die zusammengefasste Sicht um; nur sie wird im Intranet freigegeben |
| Data Steward | hält Einstufung und Regel im Datenkatalog fest, damit andere Berichte dieselbe Regel anwenden |

### Typischer Denkfehler

Die Mindestgrösse für ausreichend halten. Hinter Netherlands stehen 9 Kundennummern, aber ein einzelner Kunde trägt 98.1 % des Umsatzes; die Zeile zeigt faktisch seinen Umsatz. Bei Australia sind es 90.2 %. Eine zweite Regel begrenzt deshalb den Anteil des grössten Kunden, etwa auf 85 % einer Zeile. Die Schwelle legt der Owner fest. Mit 85 % würden Netherlands und Australia ebenfalls zusammengefasst, und die Tabelle hätte 18 Zeilen.

</details>
