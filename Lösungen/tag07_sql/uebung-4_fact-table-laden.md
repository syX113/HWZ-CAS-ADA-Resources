# Die Fact Table laden

Aufgabe: [tag07_sql/uebung-4_fact-table-laden.sql](../../tag07_sql/uebung-4_fact-table-laden.sql)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Halboffen heisst: Der erste Tag gehört zum Zeitraum, der letzte nicht. Welche Vergleichsoperatoren drücken das aus? Und was liefert ein LEFT JOIN in `k.kunde_sid`, wenn keine Version passt?

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Lücken 1 und 2: `b.bestelltag >= k.gueltig_ab AND b.bestelltag < k.gueltig_bis`, für den Artikel entsprechend. Lücke 3: `COALESCE(..., -1)`. Lücke 4 kennen Sie aus der Aufgabe «Ohne Stornierungen». In der Bilanz zählt ein Ausschluss die stornierten Positionen, der andere die Positionen, zu denen es keine Bestellung gibt (`NOT EXISTS`).

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-SQL: [uebung-4_fact-table-laden_loesung.sql](uebung-4_fact-table-laden_loesung.sql)

### Ergebnis

Die vier Lücken der Lade-Query:

- Lücke 1: `b.bestelltag >= k.gueltig_ab AND b.bestelltag < k.gueltig_bis`
- Lücke 2: `b.bestelltag >= a.gueltig_ab AND b.bestelltag < a.gueltig_bis`
- Lücke 3: `COALESCE(k.kunde_sid, -1)`
- Lücke 4: `b.status IS DISTINCT FROM 'storniert'`

| Kontrollwert | Wert |
|---|---:|
| Zeilen | 71'633 |
| Umsatz (CHF) | 4'299'423.38 |
| Bestellungen | 49'446 |
| Zeilen mit `kunde_sid = -1` | 1'902 |
| Zeilen mit `artikel_sid = -1` | 0 |

| Posten | Betrag (CHF) |
|---|---:|
| Quelle: alle Positionen des Core Layers | 5'049'041.41 |
| ausgeschlossen: Positionen stornierter Bestellungen | 740'262.21 |
| ausgeschlossen: Positionen ohne Bestellung | 9'355.82 |
| Ziel: Fact Table | 4'299'423.38 |
| unerklärte Differenz | 0.00 |

Die Bilanz geht auf den Rappen auf.

### Begründung

Die Vorhersage: 71'633 Zeilen, eine je Position einer nicht stornierten Bestellung (Grain aus Übung 3). Mehr als 1'000 Zeilen mit `kunde_sid = -1`, denn 1'495 Bestellungen haben keinen Stammsatz im CRM, davon 1'296 nicht storniert, und jede hat eine oder mehrere Positionen. Keine Zeile mit `artikel_sid = -1`, denn jede bestellte Artikelnummer hat am Bestelltag eine Preisversion.

Mit dem halboffenen Zeitraum gehört der Bestelltag zu genau einer Version: Am Wechseltag endet die alte Version, und die neue beginnt.

Von den 1'902 Zeilen mit unbekanntem Kunden stammen 1'865 aus Bestellungen ab dem 15.11.2025; fast alle gehören zu Kunden, die nach dem letzten CRM-Abzug erfasst wurden. Die übrigen 37 liegen vor dem 15.11.2025 und tragen Kundennummern ausserhalb des Nummernkreises K000001 bis K100000. Der Unknown Member hält beide Gruppen sichtbar, statt sie zu verlieren: Ein INNER JOIN auf DIM_KUNDE hätte 116'831.80 CHF ohne Meldung entfernt.

Die Lücken der Bilanz: `WHERE b.status = 'storniert'` und `WHERE NOT EXISTS (SELECT 1 FROM ARBEIT.CORE.BESTELLUNG b WHERE b.bestell_id = p.bestell_id)`. Ein zweiter Weg vergleicht den Umsatz je Monat aus Fact Table und Core Layer in beide Richtungen; beide Richtungen ergeben 0 Abweichungen.

### Typische Denkfehler

- `BETWEEN` für den Gültigkeitszeitraum: Am Wechseltag trifft eine Position zwei Versionen (Aufgabe «Mehr Zeilen als Positionen»).
- `status <> 'storniert'`: Die 31 Positionen der 25 Bestellungen ohne Status fehlen, 1'963.35 CHF.
- INNER JOIN auf die Dimensionen statt LEFT JOIN mit Unknown Member.
- Eine Bilanz mit einem Rest, der «klein» ist. Jeder Franken Differenz hat eine Ursache, die sich benennen lässt.

</details>
