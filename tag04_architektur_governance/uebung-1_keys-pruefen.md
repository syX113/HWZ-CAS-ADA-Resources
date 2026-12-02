# Keys prüfen

Zu dritt, 15 Minuten.

## Ausgangslage

Im Ticket DATA-214 schlägt das Plattformteam vor, für vier Bestände im Raw Layer von Snowflake je einen Primary Key zu deklarieren und mit RELY zu kennzeichnen. Snowflake prüft solche Keys auf Standardtabellen nicht. Mit RELY verlässt sich der Optimizer trotzdem auf sie, etwa wenn er einen Join weglässt. Die Umsetzung ist für nächste Woche geplant. Die Teamleiterin will vorher wissen, welche Vorschläge halten.

## Unterlagen

### Vorschläge aus dem Ticket

| Bestand | Zeilen | vorgeschlagener Key |
|---|---:|---|
| A: CRM, Abzug vom 15.11.2025 | 94'082 | kunde_id |
| B: PIM, Preishistorie 2025 | 49'429 | (artikel_id, gueltig_ab) |
| C: Lager, Tagesbestand 2025 | 1'782'501 | (artikel_id, lager_id, datum) |
| D: Altsystem, Rechnungszeilen 2025 | 516'384 | (Invoice, StockCode) |

Was über die Quellen bekannt ist: Das CRM liefert Vollabzüge. Die Preishistorie führt je Artikel einen oder mehrere Preisstände, jeder mit dem Datum, ab dem er gilt. Jeder Artikel ist einem Verteilzentrum zugeordnet. Rechnungszeilen im Altsystem haben keine Positionsnummer. Der Raw Layer speichert zu jeder Zeile, aus welcher Datei sie stammt und an welcher Stelle sie in der Datei steht (`quelldatei`, `zeilennummer`).

### Messwerte

<details>
<summary>Messwerte, erst nach Ihrer Beurteilung öffnen</summary>

| Bestand | Zeilen | verschiedene Werte des Vorschlags |
|---|---:|---:|
| A | 94'082 | 94'043 |
| B | 49'429 | 49'429 |
| C | 1'782'501 | 1'782'501 |
| D | 516'384 | 506'358 |

- A: 39 Kundennummern kommen zweimal vor. Die zweite Zeile ist gleich, nur der Name steht in Grossbuchstaben, etwa K000151 «Kimberly Thomas» und «KIMBERLY THOMAS».
- B: `artikel_id` allein hat 29'120 verschiedene Werte, `gueltig_ab` allein 361. 16'014 Artikel haben mehr als einen Preisstand.
- C: Auch (artikel_id, datum) hat 1'782'501 verschiedene Werte. Jeder Artikel liegt in genau einem Verteilzentrum.
- D: 9'105 Kombinationen kommen mehrfach vor. 4'989 Zeilen sind vollständige Kopien einer anderen Zeile. Rechnung 536381 enthält StockCode 71270 zweimal, mit Menge 1 und mit Menge 3.

</details>

## Aufgabe

1. Beurteilen Sie für jeden Bestand, ob der Vorschlag eindeutig ist und ob er minimal ist, also keine Spalte enthält, die sich weglassen lässt. Begründen Sie mit dem, was Sie über die Quelle wissen. Öffnen Sie erst danach die Messwerte.
2. Welche Vorschläge halten?
3. Für A und D: Was identifiziert eine Zeile im Raw Layer, und welcher Key gilt im Core Layer?
4. Für C: Ist der Vorschlag ein Candidate Key? Was ändert sich, wenn ein Artikel künftig in mehreren Verteilzentren liegt?
5. Für B und D: Welche fachliche Frage muss geklärt sein, bevor Sie sich auf einen Business Key verlassen, und wer klärt sie?
6. Was kann passieren, wenn das Team für A trotzdem kunde_id als Primary Key mit RELY deklariert?

Halten Sie als Antwort auf das Ticket für jeden Bestand fest, ob der Vorschlag hält, welcher Key im Raw Layer und im Core Layer gilt und welche Frage an wen offen ist.

> [!TIP]
> Tipps und Lösung: [Lösungen/tag04_architektur_governance/uebung-1_keys-pruefen.md](../Lösungen/tag04_architektur_governance/uebung-1_keys-pruefen.md)
