# Anleitung zum Einlesen prüfen

Aufgabe: [tag05_python/kurzuebung-2_anleitung-zum-einlesen.ipynb](../../tag05_python/kurzuebung-2_anleitung-zum-einlesen.ipynb)

<details>
<summary><strong>Tipp 1</strong></summary>

Lesen Sie jeden Satz so, als stünde «immer» davor, und suchen Sie im Datenbestand eine Datei, an der er scheitern könnte. Worin sich die Dateien unterscheiden, steht in `daten/LIESMICH.md` unter «Vereinbarungen über alle Dateien» und «Besonderheiten im Datenbestand».

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Zwei Sätze stimmen, einer stimmt nur teilweise, vier stimmen nicht. Überlegen Sie bei den Sätzen 2, 3 und 6, wann pandas eine Meldung ausgibt und wann nicht. Für die Rangfolge hilft die Frage, wer den Fehler bemerkt: pandas sofort, ein späterer Schritt im Code oder erst jemand, der die Zahl mit einem Kontrollwert vergleicht.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-Notebook: [kurzuebung-2_anleitung-zum-einlesen_loesung.ipynb](kurzuebung-2_anleitung-zum-einlesen_loesung.ipynb)

| Satz | Urteil | Beleg im Datenbestand |
|---:|---|---|
| 1 | stimmt | `feiertage_ch_2025_v4.json`: `subdivisionCodes` ist bei Neujahr `None` |
| 2 | stimmt nicht | `bestellung_2025-02-12.csv` (0 Byte): `EmptyDataError` |
| 3 | stimmt nicht | `bestellposition_2025-01-01.csv`: ohne `sep` eine Spalte, mit `sep=";"` sechs |
| 4 | stimmt nicht | Event Stream in UTC: Der 31.12.2025, 23.40 Uhr UTC, ist in Zürich der 1.1.2026, 00.40 Uhr |
| 5 | stimmt | `rechnungszeile.csv.gz`: `CustomerID` bleibt mit `dtype=str` der String «17850» |
| 6 | stimmt nur teilweise | `kunde_2025-03-15.csv.gz` als Latin-1 gelesen: 6'936 von 80'380 Orten verändert, ohne Meldung |
| 7 | stimmt nicht | `rechnungszeile.csv.gz`: 127'216 von 516'384 Zeilen ohne `CustomerID` |

### Die falschen Sätze, richtiggestellt

- Satz 2: Eine Datei mit 0 Byte hat nicht einmal eine Kopfzeile, `read_csv` bricht mit `EmptyDataError` ab. Der Loop prüft deshalb die Dateigrösse und meldet die leere Datei. Einen leeren DataFrame ergibt nur eine Datei mit Kopfzeile und ohne Zeilen.
- Satz 3: Ohne Angabe nimmt `read_csv` das Komma als Trennzeichen. Bei Dateien mit Semikolon entsteht meist ohne Meldung eine einzige Spalte. Mit `ParserError` bricht pandas nur ab, wo ein Wert ein Komma enthält, hier in den 11 Positionsdateien mit einem Preis wie «180,00». Das Trennzeichen wird deshalb immer angegeben.
- Satz 4: Bestellungen und andere Bewegungsdaten führen Schweizer Zeit, der Event Stream UTC (Spalte `zeitpunkt_utc`). Wer beide verbindet, rechnet zuerst um.
- Satz 6: Latin-1 als UTF-8 gelesen bricht ab. UTF-8 als Latin-1 gelesen läuft ohne Meldung durch und verändert jedes Sonderzeichen, etwa «Bühl» zu «BÃ¼hl».
- Satz 7: Weil Kundennummern fehlen, liest pandas die Spalte als `float64`. Aus 17850 wird die Zahl 17850.0, und ein Vergleich mit dem String «17850» findet nichts. IDs werden mit `dtype` als String gelesen.

Satz 5 stimmt. In die Anleitung gehört trotzdem ein Zusatz: Leere Felder werden auch mit `dtype=str` zu fehlenden Werten, nicht zu leeren Strings.

### Rangfolge

Vom Fehler, der am längsten unbemerkt bleibt, zum auffälligsten:

1. Satz 4: Kein Schritt meldet etwas, und die Jahressummen stimmen fast. Nur Events kurz vor Mitternacht fallen auf den falschen Tag, an Silvester ins falsche Jahr.
2. Satz 6, UTF-8 als Latin-1: Die Zahlen stimmen, die Ortsnamen nicht. Es fällt auf, wenn jemand die Liste ansieht oder wenn dieselbe Stadt nach der nächsten, richtig gelesenen Lieferung in zwei Schreibweisen vorkommt.
3. Satz 7: Summen stimmen, Abgleiche über die Kundennummer nicht. `merge` mit einer String-Spalte bricht mit `ValueError` ab, `isin` liefert ohne Meldung 0 Treffer.
4. Satz 3: Die Zeilenzahl stimmt, aber schon der Zugriff auf eine Spalte wie `menge` scheitert mit `KeyError`.
5. Satz 2: `EmptyDataError` hält den Lauf sofort an. Übersehen wird der fehlende Tag erst, wenn jemand die leere Datei ohne Meldung überspringt.

Andere Reihenfolgen sind vertretbar, wenn die Begründung sagt, was den Fehler sichtbar macht. Wer Kundendaten aus zwei Systemen nur mit `isin` abgleicht, setzt zum Beispiel Satz 7 an die Spitze.

### Fürs Plenum

Die Sätze werden der Reihe nach per Handzeichen beurteilt. Bei Uneinigkeit erklärt je eine Person beide Urteile.

1. Bei welchem Satz lag Ihre Erwartung vor der Prüfzelle falsch, und weshalb?
2. Wie lautet eine Anleitung, die leere Dateien und Dateien ohne Zeilen auseinanderhält?
3. Welche der Regeln liesse sich als Prüfung beim Einlesen programmieren?

</details>
