# Schlüssel prüfen

**Format:** Vorhersage, dann Prüfung an Messwerten · **Richtzeit:** 15 Minuten

## Situation

Das Plattformteam will für vier Rohbestände in Snowflake je einen Primärschlüssel deklarieren und mit RELY kennzeichnen. Snowflake prüft solche Schlüssel auf Standardtabellen nicht. Mit RELY verlässt sich die Abfrageoptimierung trotzdem auf sie, etwa wenn sie einen Join weglässt. Die Teamleiterin will vorher wissen, welche Vorschläge halten.

| Bestand | Zeilen | Vorgeschlagener Schlüssel |
|---|---:|---|
| A: CRM, Abzug vom 15.11.2025 | 94'082 | kunde_id |
| B: Altsystem, Rechnungszeilen 2025 | 516'384 | (Invoice, StockCode) |
| C: Lager, Tagesbestand 2025 | 1'782'501 | (artikel_id, lager_id, datum) |
| D: Web-Ereignisse, Erstlieferung und drei Nachlieferungen | 830'157 | event_id |

Was über die Quellen bekannt ist: Das CRM liefert Vollabzüge. Rechnungszeilen im Altsystem haben keine Positionsnummer. Jeder Artikel ist einem Verteilzentrum zugeordnet. Das Web-Tracking liefert Ereignisse nach.

## Schritt 1: Vorhersage (5 Minuten)

Tippen Sie je Bestand: Ist der Vorschlag eindeutig? Ist er minimal, oder lässt sich eine Spalte weglassen? Begründen Sie mit dem, was Sie über die Quelle wissen.

## Schritt 2: Messwerte (erst nach der Vorhersage öffnen)

<details>
<summary>Messwerte</summary>

| Bestand | Verschiedene Werte des Vorschlags | Weitere Befunde |
|---|---:|---|
| A | 94'043 | 39 Kundennummern kommen zweimal vor. Die zweite Zeile ist gleich, nur der Name steht in Grossbuchstaben, etwa K000151 «Kimberly Thomas» und «KIMBERLY THOMAS». |
| B | 506'358 | 9'105 Kombinationen kommen mehrfach vor. 4'989 Zeilen sind vollständige Kopien einer anderen Zeile. Rechnung 536381 enthält StockCode 71270 zweimal, mit Menge 1 und mit Menge 3. |
| C | 1'782'501 | Auch (artikel_id, datum) hat 1'782'501 verschiedene Werte. Jeder Artikel liegt in genau einem Verteilzentrum. |
| D | 828'657 | 1'500 event_id kommen zweimal vor, je einmal in der Erstlieferung und einmal in einer Nachlieferung, mit identischem Inhalt. |

</details>

## Schritt 3: Entscheidung (10 Minuten)

1. Welche Vorschläge halten? Was identifiziert eine Zeile im Raw Layer dort, wo ein Vorschlag nicht hält?
2. Für A: Welcher Schlüssel gilt im Raw Layer, welcher im Core Layer?
3. Für B: Welche fachliche Frage muss beantwortet sein, bevor ein fachlicher Schlüssel möglich ist? Wer beantwortet sie?
4. Für C: Ist der Vorschlag ein Schlüsselkandidat? Was ändert sich, wenn ein Artikel künftig in mehreren Verteilzentren liegt?
5. Was kann passieren, wenn das Team für A trotzdem kunde_id als Primärschlüssel mit RELY deklariert?

## Ergebnis

Je Bestand: hält oder hält nicht, Schlüssel im Raw Layer und im Core Layer, offene Frage mit zuständiger Stelle.
