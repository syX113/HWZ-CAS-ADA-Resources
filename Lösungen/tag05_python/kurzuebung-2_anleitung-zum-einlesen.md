# Anleitung zum Einlesen prüfen

Aufgabe: [tag05_python/kurzuebung-2_anleitung-zum-einlesen.ipynb](../../tag05_python/kurzuebung-2_anleitung-zum-einlesen.ipynb)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Lesen Sie jeden Satz so, als stünde «immer» davor, und suchen Sie eine Datei im Kursstand, an der er scheitern könnte. Kandidaten nennen die Vereinbarungen in `daten/LIESMICH.md`: Trennzeichen, fehlende Werte, eine leere Tagesdatei, zwei Encodings, zwei Zeitachsen.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Zwei Sätze stimmen, einer stimmt nur teilweise, vier stimmen nicht. Bei drei Sätzen geht es darum, wann pandas eine Meldung gibt und wann nicht. Für die Rangfolge fragen Sie je Fehler, wer ihn bemerkt: pandas sofort, ein späterer Schritt im Code oder erst jemand, der die Zahlen mit einem Kontrollwert vergleicht.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

| Satz | Urteil | Beleg auf dem Kursstand |
|---:|---|---|
| 1 | stimmt nicht | `bestellposition_2025-01-01.csv`: ohne `sep` eine Spalte, mit `sep=";"` sechs |
| 2 | stimmt | `CustomerID` bleibt mit `dtype=str` der String «17850» |
| 3 | stimmt nicht | `rechnungszeile.csv.gz`: 127'216 von 516'384 Zeilen ohne `CustomerID` |
| 4 | stimmt nicht | `bestellung_2025-02-12.csv`: `EmptyDataError` |
| 5 | stimmt nur teilweise | `kunde_2025-03-15.csv.gz` als Latin-1: 6'936 von 80'380 Orten verändert |
| 6 | stimmt | `feiertage_ch_2025.json`: `launchYear` wird `None` |
| 7 | stimmt nicht | 31.12.2025 23.40 Uhr UTC ist in Zürich der 1.1.2026, 00.40 Uhr |

Richtige Fassungen der falschen Sätze:

- Satz 1: Ohne Angabe nimmt `read_csv` das Komma als Trennzeichen. Bei Dateien mit Semikolon entsteht meist ohne Meldung eine einzige Spalte; nur wo ein Wert ein Komma enthält, bricht pandas mit `ParserError` ab, etwa in 11 Positionsdateien mit einem Preis wie «180,00». Das Trennzeichen wird deshalb immer angegeben.
- Satz 3: Weil Kundennummern fehlen, liest pandas die Spalte als `float64`. Aus 17850 wird die Zahl 17850.0, und ein Vergleich mit dem String «17850» findet nichts. IDs werden mit `dtype` als String gelesen.
- Satz 4: Eine Datei mit 0 Byte hat keine Kopfzeile; `read_csv` bricht mit `EmptyDataError` ab. Der Loop prüft die Dateigrösse und meldet die leere Datei. Einen leeren DataFrame ergibt nur eine Datei mit Kopfzeile und ohne Zeilen.
- Satz 5: Latin-1 als UTF-8 gelesen bricht ab. UTF-8 als Latin-1 gelesen läuft ohne Meldung durch und verändert jedes Sonderzeichen, etwa «Bühl» zu «BÃ¼hl».
- Satz 7: Bewegungsdaten wie Bestellungen führen lokale Schweizer Zeit, der Event Stream UTC (Spalte `zeitpunkt_utc`). Wer beide verbindet, rechnet zuerst eine Zeitachse um.

Satz 2 stimmt mit einer Einschränkung, die in der Anleitung fehlt: Auch mit `dtype=str` werden leere Felder zu fehlenden Werten, nicht zu einem leeren String.

### Begründung

Eine vertretbare Rangfolge nach Schaden, vom grössten an:

1. Satz 7: Kein Schritt meldet etwas, und die Jahressummen stimmen fast. Nur Events kurz vor Mitternacht fallen auf den falschen Tag, über den Jahreswechsel ins falsche Jahr.
2. Satz 5, Richtung UTF-8 als Latin-1: Die Zahlen stimmen, aber 6'936 von 80'380 Orten sind falsch geschrieben. Sobald eine zweite Lieferung richtig gelesen wird, erscheint dieselbe Stadt in zwei Schreibweisen.
3. Satz 3: Summen stimmen, Abgleiche über die Kundennummer nicht. `merge` mit einer String-Spalte bricht mit `ValueError` ab, `isin` liefert ohne Meldung 0 Treffer.
4. Satz 1: Die Zeilenzahl stimmt; erst der Zugriff auf eine Spalte wie `menge` scheitert mit `KeyError`.
5. Satz 4: `EmptyDataError` hält den Lauf sofort an. Schaden entsteht erst, wenn jemand die leere Datei still überspringt und der Tag im Ergebnis fehlt.

Andere Reihenfolgen sind vertretbar. Wer nach Ort auswertet, setzt Satz 5 vor Satz 7; wer Kundendaten aus zwei Systemen abgleicht, setzt Satz 3 nach oben. Eine gute Begründung nennt für jeden Fehler, was ihn sichtbar macht: eine Fehlermeldung, ein späterer Schritt oder erst ein Kontrollwert.

### Typische Denkfehler

- «Keine Fehlermeldung heisst richtig eingelesen.» Die Sätze 1, 3 und 5 zeigen drei Fälle ohne Meldung mit falschem Ergebnis.
- «Was anders aussieht, ist nur Anzeige.» 17850.0 ist ein anderer Datentyp, nicht ein anderes Format; der Vergleich mit einem String scheitert.
- «Leere Datei und leere Tabelle sind dasselbe.» Eine Datei mit 0 Byte hat nicht einmal Spaltennamen.
- «UTF-8 und Latin-1 unterscheiden sich kaum.» Bei Buchstaben ohne Akzent sind sie gleich, deshalb fällt das falsche Encoding erst bei Umlauten auf.

### Leitfragen für die Besprechung

Besprechung im Plenum, 6 Minuten. Die Sätze werden der Reihe nach per Handzeichen beurteilt; bei Uneinigkeit erklärt je eine Person beide Urteile.

1. Bei welchem Satz lag Ihre Vorhersage vor der Prüfzelle falsch, und was hat Sie getäuscht?
2. Satz 4 stimmt für eine Datei mit Kopfzeile und ohne Zeilen. Wie lautet eine Anleitung, die beide Fälle trennt?
3. Welche Rangfolge haben Sie gewählt, und welcher Kontrollwert hätte den Fehler mit dem grössten Schaden aufgedeckt?
4. Wie liesse sich jede Regel der Anleitung als Prüfung schreiben, die beim Einlesen anschlägt?

Lösungs-Notebook: [kurzuebung-2_anleitung-zum-einlesen_loesung.ipynb](kurzuebung-2_anleitung-zum-einlesen_loesung.ipynb)

</details>
