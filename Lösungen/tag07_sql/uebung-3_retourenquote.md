# Retourenquote je Monat

Aufgabe: [tag07_sql/uebung-3_retourenquote.sql](../../tag07_sql/uebung-3_retourenquote.sql)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Fragen Sie jede Abteilung, was sie mit der Zahl entscheidet. Wer Personal für das Retourenlager plant, braucht, was in einem Monat eintrifft. Wer Artikel beurteilt, will wissen, welcher Anteil dessen, was in einem Monat verkauft wurde, zurückkommt.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Eine Quote ist nicht additiv. Sie entsteht erst nach dem Summieren, als `SUM(retourwert) / SUM(umsatz)` über die gewählte Gruppe. In der Fact Table stehen nur additive Kennzahlen wie `menge` und `retourwert`. Für zwei Lesarten braucht sie zwei Datumsbezüge oder einen Weg zur Bestellung.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-SQL: [uebung-3_retourenquote_loesung.sql](uebung-3_retourenquote_loesung.sql)

### Was die Daten zeigen

8'581 Zeilen, 8'581 `retoure_id` und 8'581 Paare aus Bestellung und Artikel. Der Grain ist eine Zeile je Retoure, und jede Retoure betrifft höchstens eine Position, gegeben durch Bestellung und Artikel. Die Menge ist immer 1, einmal 0 mit Wert 0.00. Die Retouren reichen bis zum 10.1.2026; 224 davon mit 14'402.72 CHF liegen nach dem Ladeschnitt und gehören nicht ins Geschäftsjahr 2025. Es bleiben 8'357 Retouren mit 509'254.25 CHF.

| Monat | Umsatz | Quote nach Eingangsmonat | Quote nach Bestellmonat |
|---|---:|---:|---:|
| Januar | 238'499.51 | 9.58 % | 11.57 % |
| April | 267'887.86 | 13.56 % | 12.21 % |
| Dezember | 599'351.83 | 11.12 % | 8.80 % |
| Jahr | 4'299'423.38 | 11.84 % | 11.71 % |

In den übrigen Monaten liegen die beiden Quoten höchstens 0.65 Punkte auseinander. Eine Retoure trifft 0 bis 11 Tage nach der Bestellung ein, im Median nach 5 Tagen. Die Quote verschiebt sich nur durch Retouren, die über eine Monatsgrenze wandern:

- Im Januar ist die Quote nach Eingangsmonat zu tief: Der Datenbestand beginnt am 1.1.2025, Retouren aus Bestellungen vom Dezember 2024 fehlen.
- Im Dezember ist die Quote nach Bestellmonat zu tief: 222 Retouren aus Dezember-Bestellungen mit 14'292.85 CHF treffen erst im Januar 2026 ein, nach dem Ladeschnitt. Mit ihnen läge die Quote bei 11.18 %.
- Im April ist die Quote nach Eingangsmonat höher: 121 Retouren aus März-Bestellungen mit 7'722.17 CHF treffen im April ein, aber nur 85 aus April-Bestellungen mit 4'585.00 CHF erst im Mai.
- Im ganzen Jahr fehlen nach Bestelldatum 51 Retouren ohne gültige Bestellung mit 5'726.53 CHF; sie haben keinen Bestellmonat.

### Mögliche Lösungen

Die Quote entsteht in allen drei Entwürfen in der Query, als Verhältnis zweier Summen über dieselbe Gruppe.

#### Entwurf 1: Eingangstag

- Aufbau: `FAKT_RETOURE`, eine Zeile je Retoure, `datum_sid` ist der Retourentag, dazu Kunde, Artikel, Grund, Lager und `bestell_id` als Bezug. So baut Team D an Tag 8.
- Stärke: Passt zur Logistik. Den Bestelltag findet man über `bestell_id`.
- Schwäche: Die Monatsquote mischt Bestellungen aus zwei Monaten.

#### Entwurf 2: Zwei Datumsbezüge

- Aufbau: wie Entwurf 1, zusätzlich `bestelldatum_sid`. Beide Keys zeigen auf `DIM_DATUM`, dieselbe Dimension in zwei Rollen.
- Stärke: Beide Abteilungen lesen ohne Umweg.
- Schwäche: Die jüngsten Bestellmonate sind unvollständig; die Quote für Dezember steigt noch, bis alle Retouren da sind.

#### Entwurf 3: Kennzahl der Bestellung

- Aufbau: retournierte Menge und Retourenwert als Kennzahlen in `FAKT_BESTELLUNG`, je Position.
- Stärke: Umsatz und Retouren stehen in derselben Zeile; die Quote nach Bestellmonat braucht keine zweite Fact Table.
- Schwäche: Bereits geladene Zeilen müssen nachgeführt werden. 39 Retouren ohne passende Position finden keinen Platz, und den Eingang im Lager zeigt das Modell nicht.

Eine Frage, die kein Entwurf ohne weitere Dimension beantwortet: Warum wurde zurückgeschickt? Dafür braucht es `DIM_GRUND`, an Tag 8 Teil von Team D.

### Kriterien einer guten Antwort

- Der Grain nennt das Event und seinen Bezug, also eine Retoure zu einer Position.
- Das Datum folgt aus der Frage der Abteilung.
- Die Quote entsteht als `SUM(retourwert) / SUM(umsatz)` in der Query; die Fact Table enthält nur additive Kennzahlen.
- Der Entwurf nennt die Ränder: Januar, Dezember, Ladeschnitt und die Retouren ohne gültige Bestellung.

### Typische Denkfehler

- Die Quote als Spalte speichern. Je Zeile ergäbe sie 100 % oder 0 %. Wer Monatsquoten ablegt und für das Jahr mittelt, gewichtet den Dezember mit 599'351.83 CHF Umsatz gleich wie den Februar mit 223'031.47 CHF.
- Retouren nur über `bestell_id` mit den Positionen verbinden. Das ergibt 15'879 Zeilen mit 967'185.50 CHF statt 8'318 mit 504'734.94 CHF, ein Fan-out.
- Eingangsmonat und Bestellmonat für dasselbe halten. An den Rändern des Jahres liegen sie bis 2.32 Punkte auseinander.
- Die 224 Retouren vom Januar 2026 in den Bericht 2025 aufnehmen.

### Leitfragen für die Besprechung

Zwei oder drei Gruppen stellen ihren Entwurf vor, möglichst mit verschiedenen Datumsbezügen. Die übrigen ergänzen, was fehlt.

1. Welches Datum hat Ihre Gruppe für welche Abteilung gewählt, und mit welcher Frage der Abteilung begründen Sie es?
2. Warum ist die Quote im Januar nach Eingangsmonat und im Dezember nach Bestellmonat zu tief?
3. Wo entsteht die Quote, und was passiert, wenn jemand zwölf Monatsquoten mittelt?
4. Welche Frage beantwortet Ihr Entwurf nicht, und welcher Entwurf könnte sie beantworten?

</details>
