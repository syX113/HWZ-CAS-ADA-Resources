# Zuständigkeitstabelle prüfen

Zu zweit, 12 Minuten. Die Besprechung im Plenum folgt nach der zweiten Aufgabe der Übung B.

## Ausgangslage

Am Donnerstag tagt das Data-Governance-Gremium. Auf der Traktandenliste stehen vier Vorfälle aus dem Datenbestand 2025. Das Plattformteam hat dafür eine Zuständigkeitstabelle entworfen, die das Gremium beschliessen soll. Die Vorsitzende bittet Sie, den Entwurf vorher zu prüfen.

## Unterlagen

### Rollen im Unternehmen

| Rolle | Wer | Aufgabe |
|---|---|---|
| Data Owner | Führungskraft im Fachbereich | entscheidet und verantwortet |
| Data Steward | Fachperson im Fachbereich | pflegt Definitionen und Daten im Auftrag des Owners |
| Data Custodian | Plattformteam | betreibt die Plattform technisch |
| Data Consumer | Fachbereich, der die Daten auswertet | verwendet die Daten im Rahmen der Freigabe |
| Datenschutzstelle | | berät und prüft |

### Vorfälle

- **V1:** Zwei Berichte nennen für 2025 verschiedene Umsätze: 4'299'423.38 und 5'039'685.59. Beide sind korrekt berechnet.
- **V2:** Im Retourenbericht erscheint der Grund G1 als «Gr��e passt nicht». Die Datei ist in Latin-1 kodiert, die Pipeline liest sie als UTF-8.
- **V3:** Das Marketing will die Kundenliste mit E-Mail-Adressen einer externen Agentur für eine Kampagne übergeben.
- **V4:** Für den Bericht «Umsatz je Land» über Shop und Altsystem passen die Länder nicht zusammen. Das CRM führt «Germany» und «Deutschland», «Spain» und «España». Das Altsystem führt «EIRE», «USA», «RSA», «Channel Islands», «European Community» und «Unspecified».

### Entwurf des Plattformteams

| Nr. | entscheidet | behebt | Instrument | festgehalten in |
|---|---|---|---|---|
| V1 | Plattformteam | Plattformteam | Filter «Status ungleich storniert» im Bericht | SQL-Code des Berichts |
| V2 | Plattformteam | Plattformteam | Datei mit Encoding Latin-1 lesen; Encoding in der Vereinbarung mit der liefernden Stelle festhalten | Vereinbarung mit der Quelle, Data Dictionary |
| V3 | Leitung Marketing | Plattformteam: schliesst den Vertrag mit der Agentur und exportiert die ganze Kundentabelle | Export als CSV-Datei | E-Mail an die Agentur |
| V4 | Controlling und Plattformteam | Plattformteam | Zuordnung der Länder im Code des Berichts | SQL-Code des Berichts |

## Aufgabe

1. Prüfen Sie jede Zeile nach drei Regeln: Genau eine Stelle entscheidet. Mindestens eine Stelle behebt. Fachliche Entscheidungen trifft der Fachbereich.
2. Markieren Sie, was falsch ist, und korrigieren Sie es. Eine Zeile ist richtig.
3. In welcher Zeile dürfen Entscheiden und Beheben bei derselben Stelle liegen, und warum gerade dort?

Notieren Sie die korrigierte Tabelle und zu jedem Fehler ein Stichwort, weshalb es einer ist.

> [!TIP]
> Tipps und Lösung: [Lösungen/tag04_architektur_governance/uebung-2_vorfaelle-zuordnen.md](../Lösungen/tag04_architektur_governance/uebung-2_vorfaelle-zuordnen.md)
