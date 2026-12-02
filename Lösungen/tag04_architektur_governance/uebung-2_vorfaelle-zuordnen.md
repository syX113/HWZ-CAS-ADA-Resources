# Zuständigkeitstabelle prüfen

Aufgabe: [tag04_architektur_governance/uebung-2_vorfaelle-zuordnen.md](../../tag04_architektur_governance/uebung-2_vorfaelle-zuordnen.md)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Fragen Sie bei jeder Zeile: Ändert die Entscheidung, was eine Zahl oder ein Wert bedeutet, oder wer Daten erhält? Dann ist sie fachlich und gehört zum Owner. Bleibt die Bedeutung gleich und ändert sich nur die technische Umsetzung, darf die Technik entscheiden.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Prüfen Sie die Spalte «festgehalten in»: Findet jemand, der den nächsten Bericht baut, die Entscheidung dort? Den SQL-Code eines einzelnen Berichts und eine E-Mail findet niemand.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

| Nr. | entscheidet | behebt | Instrument | festgehalten in |
|---|---|---|---|---|
| V1 | Data Owner für den Umsatz | Data Steward, Plattformteam | Glossareintrag mit Berechnungsvorschrift | Business Glossary, Kopf jedes Berichts |
| V2 | Plattformteam | Plattformteam | wie im Entwurf | wie im Entwurf |
| V3 | Data Owner für die Kundendaten, mit der Datenschutzstelle | Unternehmen, Plattformteam | Einstufung, Zweckprüfung, Vertrag | Verzeichnis der Bearbeitungstätigkeiten, Freigabe |
| V4 | Data Owner der Referenzdaten «Land» | Data Steward, Plattformteam | Codeliste nach ISO 3166 | Data Dictionary, Codeliste im Data Catalog |

- **V1:** Owner ist etwa die Leitung Controlling. Der Data Steward schreibt den Glossareintrag mit zwei Benennungen, etwa «Umsatz» und «Umsatz einschliesslich Stornierungen». Das Plattformteam setzt die Berechnung um.
- **V2:** richtig.
- **V3:** Owner ist etwa die Leitung Vertrieb. Die Liste wird als vertraulich eingestuft. Das Unternehmen schliesst als Verantwortlicher einen Vertrag über die Auftragsbearbeitung (Art. 9 DSG, Art. 28 DSGVO). Das Plattformteam exportiert nur die Attribute, die der Zweck verlangt.
- **V4:** Owner ist etwa die Leitung Controlling. Der Data Steward ordnet jede gelieferte Bezeichnung einem Code zu, das Plattformteam setzt die Zuordnung als Referenztabelle um.

Entscheiden und Beheben dürfen nur in V2 bei derselben Stelle liegen.

### Begründung

#### V1: Was «Umsatz» heisst, ist fachlich

Mit dem Filter entscheidet die Technik über den Inhalt, und die Entscheidung steht nur im Code eines Berichts. Der nächste Bericht rechnet wieder anders.

Der Filter liefert zudem eine dritte Zahl. Bei «Status ungleich storniert» fallen in SQL die 25 Bestellungen ohne Status weg, weil ein Vergleich mit einem fehlenden Wert weder wahr noch falsch ist. Der Bericht zeigt dann 4'297'460.03 statt 4'299'423.38, also 1'963.35 weniger. Die Berechnungsvorschrift muss deshalb sagen, wie Bestellungen ohne Status zählen.

#### V2: richtig

Das Encoding ist eine technische Frage, die Bedeutung der Retourengründe bleibt gleich. Festgehalten ist es in der Vereinbarung, damit die nächste Lieferung nicht wieder falsch gelesen wird.

Deshalb dürfen hier Entscheiden und Beheben bei derselben Stelle liegen. Die Entscheidung bleibt innerhalb dessen, was andere fachlich festgelegt haben, und ändert keine Zahl und keine Bedeutung. In V1, V3 und V4 würde die ausführende Stelle sich selbst kontrollieren.

#### V3: Der Consumer gibt nicht frei

- Das Marketing ist hier Consumer und kann die Weitergabe nicht selbst freigeben.
- Das Plattformteam kann keinen Vertrag schliessen; Vertragspartei ist das Unternehmen.
- Die ganze Kundentabelle verletzt die Datenminimierung: Weitergegeben wird nur, was der Zweck verlangt.
- Eine E-Mail an die Agentur ist kein Nachweis.

Nutzt die Agentur die Daten für eigene Zwecke, ist es keine Auftragsbearbeitung mehr, sondern eine Bekanntgabe an Dritte, die eine eigene Rechtfertigung braucht.

#### V4: Zwei Stellen entscheiden

Wenn sich die beiden Stellen nicht einig sind, entscheidet niemand. Die Zuordnung im Code eines Berichts gilt zudem nur dort. Sie ist auch nicht rein technisch: «European Community» und «Unspecified» sind keine Länder, und «Channel Islands» umfasst Jersey und Guernsey, die in ISO 3166 eigene Codes haben. Das entscheidet der Fachbereich.

#### Über alle vier Zeilen

In V1, V3 und V4 entscheidet der Fachbereich, nur in V2 die Technik. In allen vier Zeilen gehört das Festhalten zur Lösung. Eine Entscheidung, die niemand findet, wird beim nächsten Vorfall neu getroffen, möglicherweise anders.

### Typische Denkfehler

- Jede Zeile für falsch halten, in der das Plattformteam entscheidet. In V2 ändert sich keine Bedeutung; dort darf die Technik entscheiden.
- In V1 nur den Entscheider ändern. Der Filter bleibt dann im Code eines Berichts und liefert eine dritte Zahl.
- Die Zuordnung der Länder in V4 für rein technisch halten. Wohin «European Community» und «Unspecified» gehören, entscheidet der Fachbereich.

</details>
