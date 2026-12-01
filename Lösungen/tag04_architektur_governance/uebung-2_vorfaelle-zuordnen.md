# Vorfälle zuordnen

<details>
<summary>Tipp 1</summary>

Fragen Sie je Zeile: Ändert die Entscheidung, was eine Zahl oder ein Wert bedeutet, oder wer Daten erhält? Dann ist sie fachlich und gehört zum Owner. Bleibt die Bedeutung gleich und ändert sich nur die technische Umsetzung, darf die Technik entscheiden.

</details>

<details>
<summary>Tipp 2</summary>

Prüfen Sie die Spalte «Festgehalten in»: Findet jemand, der den nächsten Bericht baut, die Entscheidung dort? SQL-Code eines einzelnen Berichts und eine E-Mail findet niemand.

</details>

<details>
<summary>Lösung</summary>

### Korrigierte Tabelle

| Nr. | Entscheidet | Behebt | Instrument | Festgehalten in |
|---|---|---|---|---|
| V1 | Data Owner Umsatz, etwa Leitung Controlling | Data Steward schreibt den Glossareintrag; Plattformteam setzt die Berechnung um | Glossareintrag mit Berechnungsvorschrift und zwei Benennungen, etwa «Umsatz» und «Umsatz einschliesslich Stornierungen» | Business Glossary, Kopf jedes Berichts |
| V2 | Data Owner Kunde, etwa Leitung Vertrieb, mit der Datenschutzstelle | Unternehmen als Verantwortlicher schliesst den Vertrag; Plattformteam exportiert nur die nötigen Attribute | Einstufung «vertraulich», Zweckprüfung, Vertrag über die Auftragsbearbeitung (Art. 9 DSG, Art. 28 DSGVO) | Verzeichnis der Bearbeitungstätigkeiten, Freigabe |
| V3 | Data Owner der Referenzdaten «Land», etwa Leitung Controlling | Data Steward pflegt die Zuordnung; Plattformteam setzt sie als Referenztabelle um | Codeliste nach ISO 3166 mit Zuordnung jeder gelieferten Bezeichnung | Data Dictionary, Codeliste im Datenkatalog |
| V4 | Plattformteam | Plattformteam | wie im Entwurf | wie im Entwurf |

### Fehler im Entwurf

**V1.** Welche Zahl «Umsatz» heisst, ist fachlich. Mit dem Filter entscheidet die Technik über den Inhalt, und die Entscheidung steht nur im Code eines Berichts. Der nächste Bericht rechnet wieder anders.

Der Filter selbst liefert zudem eine dritte Zahl. Bei «Status ungleich storniert» fallen in SQL die 25 Bestellungen ohne Status weg, weil ein Vergleich mit einem fehlenden Wert weder wahr noch falsch ist. Ergebnis 4'297'460.03 statt 4'299'423.38, Differenz 1'963.35. Die Berechnungsvorschrift muss deshalb sagen, wie Bestellungen ohne Status zählen.

**V2.** Das Marketing ist hier Consumer und kann die Weitergabe nicht selbst freigeben. Das Plattformteam kann keinen Vertrag schliessen; Vertragspartei ist das Unternehmen. Die ganze Kundentabelle verletzt die Datenminimierung: weitergegeben wird nur, was der Zweck verlangt. Eine E-Mail an die Agentur ist kein Nachweis. Nutzt die Agentur die Daten für eigene Zwecke, ist es keine Auftragsbearbeitung mehr, sondern eine Bekanntgabe an Dritte mit eigener Rechtfertigung.

**V3.** Zwei Stellen entscheiden; bei Uneinigkeit entscheidet niemand. Die Zuordnung im Code eines Berichts gilt nur dort. Sie ist zudem nicht rein technisch: «European Community» und «Unspecified» sind keine Länder, und «Channel Islands» umfasst Jersey und Guernsey, die in ISO 3166 eigene Codes haben. Das entscheidet der Fachbereich.

**V4.** Richtig. Die Kodierung ist eine technische Frage, die Bedeutung der Retourengründe bleibt gleich. Festgehalten in der Vereinbarung, damit die nächste Lieferung nicht wieder falsch gelesen wird.

### Entscheiden und Beheben bei derselben Stelle

Nur in V4. Die Entscheidung liegt innerhalb dessen, was andere fachlich festgelegt haben, und ändert keine Zahl und keine Bedeutung. In V1 bis V3 würde die ausführende Stelle sich selbst kontrollieren.

### Beobachtung über alle vier Zeilen

In V1 bis V3 entscheidet der Fachbereich, nur in V4 die Technik. In allen vier Zeilen gehört das Festhalten zur Lösung. Eine Entscheidung, die niemand findet, wird beim nächsten Vorfall neu getroffen, möglicherweise anders.

</details>
