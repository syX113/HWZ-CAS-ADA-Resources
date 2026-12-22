# Zuständigkeitstabelle prüfen

Aufgabe: [tag04_architektur_governance/uebung-2_vorfaelle-zuordnen.md](../../tag04_architektur_governance/uebung-2_vorfaelle-zuordnen.md)

<details>
<summary><strong>Tipp 1</strong></summary>

Fragen Sie bei jeder Zeile: Ändert die Entscheidung, was eine Zahl oder ein Wert bedeutet, oder wer Daten erhält? Dann ist sie fachlich und gehört zum Owner. Bleibt die Bedeutung gleich und ändert sich nur die technische Umsetzung, darf die Technik entscheiden.

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Schauen Sie sich auch die Spalte «festgehalten in» an. Findet jemand, der den nächsten Bericht baut, die Entscheidung dort?

</details>

<details>
<summary><strong>Lösung</strong></summary>

| Nr. | entscheidet | behebt | Instrument | festgehalten in |
|---|---|---|---|---|
| V1 | Data Owner für den Umsatz, etwa die Leitung Controlling | Data Steward, Plattformteam | Glossareintrag mit Berechnungsvorschrift | Business Glossary, Kopf jedes Berichts |
| V2 | Plattformteam | Plattformteam | wie im Entwurf | wie im Entwurf |
| V3 | Data Owner für die Kundendaten, etwa die Leitung Vertrieb, mit der Datenschutzstelle | Unternehmen, Plattformteam | Einstufung, Zweckprüfung, Vertrag | Verzeichnis der Bearbeitungstätigkeiten, Freigabe |
| V4 | Data Owner der Referenzdaten «Land», etwa die Leitung Controlling | Data Steward, Plattformteam | Codeliste nach ISO 3166 | Data Dictionary, Codeliste im Data Catalog |

### V1: Zwei Umsätze

Welche Zahl «Umsatz» heisst, ist eine fachliche Frage. Im Entwurf entscheidet sie das Plattformteam mit einem Filter, und die Entscheidung steht nur im Code eines Berichts. Der nächste Bericht rechnet wieder anders.

Der Filter ergibt ausserdem eine dritte Zahl. Bei «Status ungleich storniert» fallen in SQL auch die 25 Bestellungen ohne Status weg, weil ein Vergleich mit einem fehlenden Wert weder wahr noch falsch ist. Der Bericht zeigt dann 4'297'460.03 statt 4'299'423.38, also 1'963.35 weniger.

Nach dem Entscheid des Owners schreibt der Data Steward den Glossareintrag mit zwei Benennungen, etwa «Umsatz» und «Umsatz einschliesslich Stornierungen». Zur Berechnungsvorschrift gehört, wie Bestellungen ohne Status zählen. Das Plattformteam setzt die Berechnung um.

### V2: Encoding

Diese Zeile ist richtig. Mit welchem Encoding eine Datei gelesen wird, ist eine technische Frage, die Bedeutung der Retourengründe bleibt gleich. Darum dürfen Entscheiden und Beheben hier bei derselben Stelle liegen. In den anderen drei Zeilen ändert sich, was eine Zahl bedeutet oder wer Daten erhält; dort würde die ausführende Stelle sich selbst kontrollieren.

Das Encoding steht in der Vereinbarung mit der liefernden Stelle, damit die nächste Datei nicht wieder falsch gelesen wird.

### V3: Kundenliste für die Agentur

Das Marketing ist hier Data Consumer und kann die Weitergabe nicht selbst freigeben. Das entscheidet der Owner der Kundendaten zusammen mit der Datenschutzstelle; die Liste wird als vertraulich eingestuft.

Auch das Plattformteam hat im Entwurf eine Aufgabe, die ihm nicht zusteht. Einen Vertrag kann nur das Unternehmen schliessen, hier als Verantwortlicher über die Auftragsbearbeitung (Art. 9 DSG, Art. 28 DSGVO). Das Plattformteam exportiert danach nur die Attribute, die der Zweck verlangt. Die ganze Kundentabelle verletzt die Datenminimierung, und eine E-Mail an die Agentur ist kein Nachweis.

Will die Agentur die Daten für eigene Zwecke nutzen, ist es keine Auftragsbearbeitung mehr. Dann werden sie einem Dritten bekannt gegeben, und dafür braucht es eine eigene Rechtfertigung.

### V4: Länder aus zwei Systemen

Im Entwurf entscheiden zwei Stellen. Sind sie sich nicht einig, entscheidet niemand. Die Zuordnung im Code gilt zudem nur für diesen einen Bericht.

Rein technisch ist sie nicht. «European Community» und «Unspecified» sind keine Länder, und «Channel Islands» umfasst Jersey und Guernsey, die in ISO 3166 eigene Codes haben. Wohin diese Werte gehören, bestimmt der Fachbereich. Der Data Steward ordnet danach jede gelieferte Bezeichnung einem Code zu, das Plattformteam setzt die Zuordnung als Referenztabelle um.

</details>
