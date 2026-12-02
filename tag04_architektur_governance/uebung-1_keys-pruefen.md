# Keys prüfen

| Format | Richtzeit | Sozialform |
|---|---|---|
| Vorhersage, dann Prüfung an Messwerten | 15 Minuten | Dreiergruppen |

## Ausgangslage

Das Plattformteam will für vier Bestände im Raw Layer von Snowflake je einen Primary Key deklarieren und mit RELY kennzeichnen. Snowflake prüft solche Keys auf Standardtabellen nicht. Mit RELY verlässt sich der Optimizer trotzdem auf sie, etwa wenn er einen Join weglässt. Die Teamleiterin will vorher wissen, welche Vorschläge halten.

## Material

### Vorschläge

| Bestand | Zeilen | vorgeschlagener Key |
|---|---:|---|
| A: CRM, Abzug vom 15.11.2025 | 94'082 | kunde_id |
| B: Altsystem, Rechnungszeilen 2025 | 516'384 | (Invoice, StockCode) |
| C: Lager, Tagesbestand 2025 | 1'782'501 | (artikel_id, lager_id, datum) |
| D: Web-Events, Erstlieferung und drei Nachlieferungen | 830'157 | event_id |

Was über die Quellen bekannt ist: Das CRM liefert Vollabzüge. Rechnungszeilen im Altsystem haben keine Positionsnummer. Jeder Artikel ist einem Verteilzentrum zugeordnet. Das Web-Tracking liefert Events nach.

### Messwerte

<details>
<summary>Messwerte, erst nach der Vorhersage öffnen</summary>

| Bestand | Zeilen | verschiedene Werte des Vorschlags |
|---|---:|---:|
| A | 94'082 | 94'043 |
| B | 516'384 | 506'358 |
| C | 1'782'501 | 1'782'501 |
| D | 830'157 | 828'657 |

- **A:** 39 Kundennummern kommen zweimal vor. Die zweite Zeile ist gleich, nur der Name steht in Grossbuchstaben, etwa K000151 «Kimberly Thomas» und «KIMBERLY THOMAS».
- **B:** 9'105 Kombinationen kommen mehrfach vor. 4'989 Zeilen sind vollständige Kopien einer anderen Zeile. Rechnung 536381 enthält StockCode 71270 zweimal, mit Menge 1 und mit Menge 3.
- **C:** Auch (artikel_id, datum) hat 1'782'501 verschiedene Werte. Jeder Artikel liegt in genau einem Verteilzentrum.
- **D:** 1'500 event_id kommen zweimal vor, je einmal in der Erstlieferung und einmal in einer Nachlieferung, mit identischem Inhalt.

</details>

## Aufgabe

1. Vorhersage, 5 Minuten: Tippen Sie je Bestand, ob der Vorschlag eindeutig ist und ob er minimal ist oder sich eine Spalte weglassen lässt. Begründen Sie mit dem, was Sie über die Quelle wissen. Öffnen Sie erst danach die Messwerte.
2. Entscheidung, 10 Minuten: Welche Vorschläge halten? Was identifiziert eine Zeile im Raw Layer dort, wo ein Vorschlag nicht hält?
3. Für A: Welcher Key gilt im Raw Layer, welcher im Core Layer?
4. Für B: Welche fachliche Frage muss beantwortet sein, bevor ein Business Key möglich ist? Wer beantwortet sie?
5. Für C: Ist der Vorschlag ein Candidate Key? Was ändert sich, wenn ein Artikel künftig in mehreren Verteilzentren liegt?
6. Was kann passieren, wenn das Team für A trotzdem kunde_id als Primary Key mit RELY deklariert?

## Ergebnis

Je Bestand: hält oder hält nicht, Key im Raw Layer und im Core Layer, offene Frage mit zuständiger Stelle.

> [!TIP]
> Tipps und Lösung: [Lösungen/tag04_architektur_governance/uebung-1_keys-pruefen.md](../Lösungen/tag04_architektur_governance/uebung-1_keys-pruefen.md)
