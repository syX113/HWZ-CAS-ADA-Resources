# Vorlage: Review-Checkliste und Definition of Done

Ein Sprint ist fertig, wenn jeder Punkt seiner Liste mit einer Query oder
einer Datei nachgewiesen ist. Die Reviews fragen nach diesen Nachweisen.

## Sprint 1: Raw Layer

- [ ] Alle Dateien der eigenen Quellen geladen
- [ ] Zeilenzahl der Tabelle gleich Zeilenzahl der Dateien (Query auf die Stage)
- [ ] Je Zeile `quelldatei`, `zeilennummer`, `geladen_am`
- [ ] Zweiter Lauf lädt nichts (Load-Metadaten, `CREATE TABLE IF NOT EXISTS`)
- [ ] Team B: Nachlieferung wird aufgenommen, ohne Bekanntes erneut zu laden
- [ ] Fünf Governance-Angaben gesetzt
- [ ] Datei im Workspace gespeichert

## Sprint 2a: Core Layer

- [ ] Typen explizit gesetzt
- [ ] Business Key eindeutig, geprüft mit `COUNT(*) - COUNT(DISTINCT ...)` = 0
- [ ] Dubletten entfernt, Regel im Kommentar
- [ ] Zeitzone nach Vorgabe: Timestamps in UTC, Tag in Europe/Zurich
- [ ] Werte nach Beschluss vereinheitlicht
- [ ] Bereinigungsentscheidungen im Kopfkommentar, Wirkung beziffert
- [ ] Abweichung zum Raw Layer beziffert
- [ ] Fünf Governance-Angaben, `classification` vom Quellobjekt geerbt

## Sprint 2b: Dimension

- [ ] Surrogate Key aus einer Sequenz, stabil bei einem zweiten Lauf
- [ ] Platzhalter `-1` (bei `dim_kunde` zusätzlich `-2`)
- [ ] Type 2 mit halboffenem Zeitraum, offenes Ende `9999-12-31`
- [ ] Vier Assertions bestanden (eindeutig, ein aktueller Satz, keine Überschneidung, keine Lücke)
- [ ] Data Contract mit Version, Änderungspolitik und Zusagen gespeichert
- [ ] Fünf Governance-Angaben gesetzt und mit dem Data Contract identisch

## Sprint 3: Fact Table

- [ ] Grain im Kopfkommentar und mit einer Query auf Eindeutigkeit geprüft
- [ ] Anschluss an die Dimensionsversion über die Event Time, halboffen
- [ ] Ladeschnitt als Filter gesetzt und im Kopfkommentar genannt
- [ ] Ladelauf wiederholbar: zweimal ausgeführt, gleiches Ergebnis
- [ ] Facts ohne gültige Referenz über Platzhalter oder Inferred Member aufgenommen, nicht entfernt
- [ ] Kennzahlenart je Kennzahl genannt (additiv, semi-additiv)
- [ ] Vollständigkeit gegen den Core Layer, Abweichung beziffert
- [ ] Fünf Governance-Angaben, `classification` als strengste aller Beiträge

## Sprint 4: Galaxy Schema

- [ ] Beide Fact Tables über Conformed Dimensions verbunden
- [ ] Getrennt aggregiert, dann verbunden
- [ ] Gemeinsamer Ladeschnitt genannt
- [ ] Invarianten erfüllt: Summen im Ergebnis gleich den Summen der Fact Tables
- [ ] Kopfkommentar mit den fünf Angaben der Beiträge: strengste `classification`, späteste `freshness_slo`

## Prüffragen für die Reviews

| Anlass | Fragen an das vorstellende Team |
|---|---|
| Review 1, Vollständigkeit | Wie viele Zeilen, aus wie vielen Dateien? Gegen welche Quelle geprüft? Was war unerwartet? |
| Review 2, Dimensionen | Stimmen Key-Format und Platzhalter mit dem Beschluss überein? Bestehen die vier Assertions? Stimmt der Kommentar mit dem Data Contract überein? |
| Review 3, Kontrollwerte | Welcher Ladeschnitt? Ist der Grain eindeutig? Mehr Zeilen als im Core Layer? Weniger als erwartet? Zeilen mit `-1`? |
| Sprint 4, Auswertung | Stimmen die Invarianten? Welche Einstufung hat das Ergebnis, und darf es weitergegeben werden? |
