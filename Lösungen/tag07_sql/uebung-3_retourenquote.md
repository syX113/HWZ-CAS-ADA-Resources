# Retourenquote je Monat

Aufgabe: [tag07_sql/uebung-3_retourenquote.sql](../../tag07_sql/uebung-3_retourenquote.sql)

<details>
<summary><strong>Tipp 1</strong></summary>

Fragen Sie jede Abteilung, was sie mit der Zahl entscheidet. Wer Personal für das Retourenlager plant, braucht, was in einem Monat eintrifft. Wer Artikel beurteilt, will wissen, welcher Anteil dessen, was in einem Monat verkauft wurde, zurückkommt.

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Eine Quote ist nicht additiv. Sie entsteht erst nach dem Summieren, als `SUM(retourwert) / SUM(umsatz)` über die gewählte Gruppe. In der Fact Table stehen nur additive Kennzahlen wie `menge` und `retourwert`. Für zwei Lesarten braucht sie zwei Datumsbezüge oder einen Weg zur Bestellung.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-SQL: [uebung-3_retourenquote_loesung.sql](uebung-3_retourenquote_loesung.sql)

FAKT_RETOURE bekommt eine Zeile je Retoure. Die Logistik braucht den Eingangstag, das Category Management den Bestelltag, und die Quote entsteht in der Query als `SUM(retourwert) / SUM(umsatz)`. Wie die beiden Daten ins Modell kommen, lässt sich verschieden lösen.

### Was eine Zeile beschreibt (Schritt 1)

8'581 Zeilen, 8'581 `retoure_id` und 8'581 Paare aus Bestellung und Artikel: Eine Zeile ist eine Retoure, und jede betrifft höchstens eine Position. Die Menge ist 1, ein einziges Mal 0 mit Wert 0.00.

Die Retouren reichen bis zum 10.1.2026. 224 davon mit 14'402.72 CHF liegen nach dem Ladeschnitt und gehören nicht in den Bericht 2025. Es bleiben 8'357 Retouren mit 509'254.25 CHF.

### Eingangsmonat oder Bestellmonat (Schritt 2)

| Monat | Umsatz (CHF) | Quote nach Eingangsmonat | Quote nach Bestellmonat |
|---|---:|---:|---:|
| Januar | 238'499.51 | 9.58 % | 11.57 % |
| April | 267'887.86 | 13.56 % | 12.21 % |
| Dezember | 599'351.83 | 11.12 % | 8.80 % |
| Jahr | 4'299'423.38 | 11.84 % | 11.71 % |

In den übrigen Monaten liegen die beiden Quoten höchstens 0.65 Punkte auseinander. Eine Retoure trifft 0 bis 11 Tage nach der Bestellung ein, im Median nach 5 Tagen. Die Quoten unterscheiden sich deshalb nur durch Retouren, die über eine Monatsgrenze wandern:

- Im Januar ist die Quote nach Eingangsmonat zu tief. Der Datenbestand beginnt am 1.1.2025, Retouren aus Bestellungen vom Dezember 2024 fehlen.
- Im Dezember ist die Quote nach Bestellmonat zu tief. 222 Retouren aus Dezember-Bestellungen mit 14'292.85 CHF treffen erst nach dem Ladeschnitt ein; mit ihnen läge die Quote bei 11.18 %.
- Im April ist die Quote nach Eingangsmonat höher. 121 Retouren aus März-Bestellungen mit 7'722.17 CHF treffen im April ein, aber nur 85 aus April-Bestellungen mit 4'585.00 CHF erst im Mai.
- Über das ganze Jahr fehlen nach Bestellmonat 51 Retouren mit 5'726.53 CHF. Zu ihnen gibt es keine gültige Bestellung und damit keinen Bestellmonat.

### Drei vertretbare Entwürfe (Schritt 3)

Im einfachsten Entwurf ist `datum_sid` der Retourentag, dazu kommen Kunde, Artikel, Grund, Lager und `bestell_id` als Bezug. So baut Team D die Tabelle an Tag 8. Das passt zur Logistik, und den Bestelltag findet das Category Management über `bestell_id`. Wer den Retourenwert eines Monats durch den Umsatz desselben Monats teilt, vergleicht allerdings Bestellungen aus zwei Monaten.

Der zweite Entwurf ergänzt `bestelldatum_sid`. Beide Keys zeigen auf `DIM_DATUM`, dieselbe Dimension in zwei Rollen, und beide Abteilungen lesen ohne Umweg. Die jüngsten Bestellmonate bleiben unvollständig: Die Quote für Dezember steigt noch, bis alle Retouren da sind.

Der dritte Entwurf führt retournierte Menge und Retourenwert als Kennzahlen in `FAKT_BESTELLUNG`, je Position. Umsatz und Retouren stehen dann in derselben Zeile, und die Quote nach Bestellmonat braucht keine zweite Fact Table. Dafür müssen bereits geladene Zeilen nachgeführt werden, 39 Retouren ohne passende Position finden keinen Platz, und den Eingang im Lager zeigt das Modell nicht.

In keinem Entwurf steht die Quote als Spalte in der Fact Table. Wer Monatsquoten ablegt und für das Jahr mittelt, gewichtet den Dezember mit 599'351.83 CHF Umsatz gleich wie den Februar mit 223'031.47 CHF.

Beim Verbinden mit den Positionen braucht es `bestell_id` und `artikel_id`. Nur über `bestell_id` entsteht ein Fan-out mit 15'879 Zeilen und 967'185.50 CHF statt 8'318 Zeilen und 504'734.94 CHF.

Offen bleibt je nach Entwurf Verschiedenes: im ersten die Quote nach Bestellmonat ohne Umweg, im dritten die Auslastung des Retourenlagers. Warum zurückgeschickt wurde, zeigt keiner, solange `DIM_GRUND` fehlt; auch sie baut Team D an Tag 8.

### Fürs Plenum (10 Minuten)

Zwei oder drei Gruppen stellen ihren Entwurf vor, möglichst mit verschiedenen Datumsbezügen. Die übrigen ergänzen, was fehlt.

1. Welches Datum hat Ihre Gruppe für welche Abteilung gewählt, und mit welcher Frage der Abteilung begründen Sie es?
2. Was passiert, wenn jemand zwölf Monatsquoten mittelt?
3. Welche Frage beantwortet Ihr Entwurf nicht, und welcher Entwurf könnte sie beantworten?

</details>
