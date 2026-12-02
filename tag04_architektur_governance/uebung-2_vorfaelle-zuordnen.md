# Vorfälle zuordnen

| Format | Richtzeit | Sozialform |
|---|---|---|
| Fehlersuche in einem Entwurf | 12 Minuten | Zweiergruppen |

## Ausgangslage

Vier Vorfälle aus dem Kursstand 2025 liegen beim Data-Governance-Gremium. Das Plattformteam hat dafür eine Zuständigkeitstabelle entworfen. Bevor das Gremium sie beschliesst, sollen Sie sie prüfen.

Rollen im Unternehmen:

- **Data Owner:** Fachbereich; entscheidet und verantwortet
- **Data Steward:** pflegt Definitionen und Daten im Auftrag des Owners
- **Data Custodian:** Plattformteam; technischer Betrieb
- **Data Consumer:** nutzt die Daten
- **Datenschutzstelle:** berät und prüft

## Material

### Vorfälle

- **V1:** Zwei Berichte nennen für 2025 verschiedene Umsätze: 4'299'423.38 und 5'039'685.59. Beide sind korrekt berechnet.
- **V2:** Das Marketing will die Kundenliste mit E-Mail-Adressen einer externen Agentur für eine Kampagne übergeben.
- **V3:** Für den Bericht «Umsatz je Land» über Shop und Altsystem passen die Länder nicht zusammen. Das CRM führt «Germany» und «Deutschland», «Spain» und «España». Das Altsystem führt «EIRE», «USA», «RSA», «Channel Islands», «European Community» und «Unspecified».
- **V4:** Im Retourenbericht erscheint der Grund G1 als «Gr��e passt nicht». Die Datei ist in Latin-1 kodiert, die Pipeline liest UTF-8.

### Entwurf des Plattformteams

| Nr. | entscheidet | behebt | Instrument | festgehalten in |
|---|---|---|---|---|
| V1 | Plattformteam | Plattformteam | Filter «Status ungleich storniert» im Bericht | SQL-Code des Berichts |
| V2 | Leitung Marketing | Plattformteam: schliesst den Vertrag mit der Agentur und exportiert die ganze Kundentabelle | Export als CSV-Datei | E-Mail an die Agentur |
| V3 | Controlling und Plattformteam | Plattformteam | Zuordnung der Länder im Code des Berichts | SQL-Code des Berichts |
| V4 | Plattformteam | Plattformteam | Datei mit Encoding Latin-1 lesen; Encoding in der Vereinbarung mit der liefernden Stelle festhalten | Vereinbarung mit der Quelle, Data Dictionary |

## Aufgabe

1. Prüfen Sie jede Zeile mit zwei Regeln: Genau eine Stelle entscheidet, mindestens eine behebt. Fachliche Entscheidungen trifft der Fachbereich.
2. Markieren Sie, was falsch ist, und korrigieren Sie es. Eine Zeile ist richtig.
3. In welcher Zeile dürfen Entscheiden und Beheben bei derselben Stelle liegen? Warum dort?

## Ergebnis

Korrigierte Tabelle mit vier Zeilen, je Fehler ein Stichwort zur Begründung.

> [!TIP]
> Tipps und Lösung: [Lösungen/tag04_architektur_governance/uebung-2_vorfaelle-zuordnen.md](../Lösungen/tag04_architektur_governance/uebung-2_vorfaelle-zuordnen.md)
