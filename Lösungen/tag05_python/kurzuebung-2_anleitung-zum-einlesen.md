# Anleitung zum Einlesen prüfen

Aufgabe: [tag05_python/kurzuebung-2_anleitung-zum-einlesen.ipynb](../../tag05_python/kurzuebung-2_anleitung-zum-einlesen.ipynb)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Lesen Sie jeden Satz so, als stünde «immer» davor, und suchen Sie eine Datei im Datenbestand, an der er scheitern könnte. Kandidaten nennen die Vereinbarungen in `daten/LIESMICH.md`: Trennzeichen, fehlende Werte, eine leere Tagesdatei, zwei Encodings und zwei Zeitachsen.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Zwei Sätze stimmen, einer stimmt nur teilweise, vier stimmen nicht. Bei drei Sätzen geht es darum, wann pandas eine Meldung gibt und wann nicht. Für die Rangfolge fragen Sie bei jedem Fehler, wer ihn bemerkt: pandas sofort, ein späterer Schritt im Code oder erst jemand, der die Zahlen mit einem Kontrollwert vergleicht.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-Notebook: [kurzuebung-2_anleitung-zum-einlesen_loesung.ipynb](kurzuebung-2_anleitung-zum-einlesen_loesung.ipynb)

### Ergebnis

| Satz | Urteil | Nachweis im Datenbestand |
|---:|---|---|
| 1 | stimmt | `feiertage_ch_2025.json`: `launchYear` wird `None` |
| 2 | stimmt nicht | `bestellung_2025-02-12.csv`: `EmptyDataError` |
| 3 | stimmt nicht | `bestellposition_2025-01-01.csv`: ohne `sep` eine Spalte, mit `sep=";"` sechs |
| 4 | stimmt nicht | 31.12.2025, 23.40 Uhr UTC ist in Zürich der 1.1.2026, 00.40 Uhr |
| 5 | stimmt | `CustomerID` bleibt mit `dtype=str` der String «17850» |
| 6 | stimmt nur teilweise | `kunde_2025-03-15.csv.gz` als Latin-1: 6'936 von 80'380 Orten verändert |
| 7 | stimmt nicht | `rechnungszeile.csv.gz`: 127'216 von 516'384 Zeilen ohne `CustomerID` |

So lauten die falschen Sätze richtig:

- Satz 2: Eine Datei mit 0 Byte hat keine Kopfzeile, und `read_csv` bricht mit `EmptyDataError` ab. Der Loop prüft die Dateigrösse und meldet die leere Datei. Einen leeren DataFrame ergibt nur eine Datei mit Kopfzeile und ohne Zeilen.
- Satz 3: Ohne Angabe nimmt `read_csv` das Komma als Trennzeichen. Bei Dateien mit Semikolon entsteht meist ohne Meldung eine einzige Spalte. Nur wo ein Wert ein Komma enthält, bricht pandas mit `ParserError` ab, etwa in 11 Positionsdateien mit einem Preis wie «180,00». Das Trennzeichen wird deshalb immer angegeben.
- Satz 4: Bewegungsdaten wie Bestellungen führen lokale Schweizer Zeit, der Event Stream UTC (Spalte `zeitpunkt_utc`). Wer beide verbindet, rechnet zuerst eine Zeitachse um.
- Satz 6: Latin-1 als UTF-8 gelesen bricht ab. UTF-8 als Latin-1 gelesen läuft ohne Meldung durch und verändert jedes Sonderzeichen, etwa «Bühl» zu «BÃ¼hl».
- Satz 7: Weil Kundennummern fehlen, liest pandas die Spalte als `float64`. Aus 17850 wird die Zahl 17850.0, und ein Vergleich mit dem String «17850» findet nichts. IDs werden mit `dtype` als String gelesen.

Satz 5 stimmt mit einer Einschränkung, die in der Anleitung fehlt. Auch mit `dtype=str` werden leere Felder zu fehlenden Werten, nicht zu einem leeren String.

### Begründung

Eine vertretbare Rangfolge nach Schaden, vom grössten an:

1. Satz 4: Kein Schritt meldet etwas, und die Jahressummen stimmen fast. Nur Events kurz vor Mitternacht fallen auf den falschen Tag, über den Jahreswechsel ins falsche Jahr.
2. Satz 6 in der Richtung UTF-8 als Latin-1: Die Zahlen stimmen, aber 6'936 von 80'380 Orten sind falsch geschrieben. Sobald eine zweite Lieferung richtig gelesen wird, erscheint dieselbe Stadt in zwei Schreibweisen.
3. Satz 7: Summen stimmen, Abgleiche über die Kundennummer nicht. `merge` mit einer String-Spalte bricht mit `ValueError` ab, `isin` liefert ohne Meldung 0 Treffer.
4. Satz 3: Die Zeilenzahl stimmt, erst der Zugriff auf eine Spalte wie `menge` scheitert mit `KeyError`.
5. Satz 2: `EmptyDataError` hält den Lauf sofort an. Schaden entsteht erst, wenn jemand die leere Datei still überspringt und der Tag im Ergebnis fehlt.

Andere Reihenfolgen sind vertretbar. Wer nach Ort auswertet, setzt Satz 6 vor Satz 4. Wer Kundendaten aus zwei Systemen abgleicht, setzt Satz 7 nach oben. Eine gute Begründung nennt für jeden Fehler, was ihn sichtbar macht: eine Fehlermeldung, ein späterer Schritt oder erst ein Kontrollwert.

### Typische Denkfehler

- Keine Fehlermeldung gilt als Zeichen, dass richtig eingelesen wurde. Die Sätze 3, 6 und 7 zeigen drei Fälle ohne Meldung mit falschem Ergebnis.
- Was anders aussieht, gilt als Frage der Anzeige. 17850.0 ist aber ein anderer Datentyp, nicht ein anderes Format, und der Vergleich mit einem String scheitert.
- Leere Datei und leere Tabelle gelten als dasselbe. Eine Datei mit 0 Byte hat nicht einmal Spaltennamen.
- UTF-8 und Latin-1 gelten als fast gleich. Bei Buchstaben ohne Akzent sind sie es, deshalb fällt das falsche Encoding erst bei Umlauten auf.

### Leitfragen für die Besprechung

Im Plenum, 6 Minuten. Die Sätze werden der Reihe nach per Handzeichen beurteilt. Bei Uneinigkeit erklärt je eine Person beide Urteile.

1. Bei welchem Satz lag Ihre Erwartung vor der Prüfzelle falsch, und was hat Sie getäuscht?
2. Satz 2 stimmt für eine Datei mit Kopfzeile und ohne Zeilen. Wie lautet eine Anleitung, die beide Fälle trennt?
3. Welche Rangfolge haben Sie gewählt, und welcher Kontrollwert hätte den Fehler mit dem grössten Schaden aufgedeckt?
4. Wie liesse sich jede Regel der Anleitung als Prüfung schreiben, die beim Einlesen anschlägt?

</details>
