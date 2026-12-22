# Die Fact Table laden

Aufgabe: [tag07_sql/uebung-4_fact-table-laden.sql](../../tag07_sql/uebung-4_fact-table-laden.sql)

<details>
<summary><strong>Tipp 1</strong></summary>

Halboffen heisst: Der erste Tag gehört zum Zeitraum, der letzte nicht. Welche Vergleichsoperatoren drücken das aus? Und was liefert ein LEFT JOIN in `k.kunde_sid`, wenn keine Version passt?

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Lücken 1 und 2: `b.bestelltag >= k.gueltig_ab AND b.bestelltag < k.gueltig_bis`, für den Artikel entsprechend. Lücke 3: `COALESCE(..., -1)`. Lücke 4 kennen Sie aus der Aufgabe «Ohne Stornierungen». In der Bilanz zählt ein Ausschluss die stornierten Positionen, der andere die Positionen, zu denen es keine Bestellung gibt (`NOT EXISTS`).

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-SQL: [uebung-4_fact-table-laden_loesung.sql](uebung-4_fact-table-laden_loesung.sql)

Die Fact Table hat 71'633 Zeilen mit 4'299'423.38 CHF, und die Bilanz geht auf den Rappen auf.

### Vorhersage (Schritt 1)

Erwartet sind 71'633 Zeilen, eine je Position einer nicht stornierten Bestellung (Grain aus Übung 3). Mehr als 1'000 davon zeigen auf `kunde_sid = -1`, denn 1'296 nicht stornierte Bestellungen haben keinen Stammsatz im CRM, und jede hat mindestens eine Position. Auf `artikel_sid = -1` zeigt keine, weil jede bestellte Artikelnummer am Bestelltag eine Preisversion hat.

### Lücken (Schritt 2)

- Lücke 1: `b.bestelltag >= k.gueltig_ab AND b.bestelltag < k.gueltig_bis`
- Lücke 2: `b.bestelltag >= a.gueltig_ab AND b.bestelltag < a.gueltig_bis`
- Lücke 3: `COALESCE(k.kunde_sid, -1)`
- Lücke 4: `b.status IS DISTINCT FROM 'storniert'`

Mit dem halboffenen Zeitraum gehört jeder Bestelltag zu genau einer Version. `BETWEEN` träfe am Wechseltag zwei, davon handelt die Aufgabe «Mehr Zeilen als Positionen». Mit `<>` in Lücke 4 fehlten die 31 Positionen der 25 Bestellungen ohne Status, 1'963.35 CHF.

### Kontrollwerte (Schritt 3)

| Kontrollwert | Wert |
|---|---:|
| Zeilen | 71'633 |
| Umsatz (CHF) | 4'299'423.38 |
| Bestellungen | 49'446 |
| Zeilen mit `kunde_sid = -1` | 1'902 |
| Zeilen mit `artikel_sid = -1` | 0 |

Von den 1'902 Zeilen mit unbekanntem Kunden stammen 1'865 aus Bestellungen ab dem 15.11.2025, fast alle von Kunden, die nach dem letzten CRM-Abzug erfasst wurden. Die übrigen 37 liegen früher und tragen Kundennummern ausserhalb des Nummernkreises K000001 bis K100000. Ein INNER JOIN auf DIM_KUNDE hätte beide Gruppen mit zusammen 116'831.80 CHF ohne Meldung entfernt.

### Bilanz (Schritt 4)

| Posten | Betrag (CHF) |
|---|---:|
| Quelle: alle Positionen des Core Layers | 5'049'041.41 |
| ausgeschlossen: Positionen stornierter Bestellungen | 740'262.21 |
| ausgeschlossen: Positionen ohne Bestellung | 9'355.82 |
| Ziel: Fact Table | 4'299'423.38 |
| unerklärte Differenz | 0.00 |

Die beiden Bedingungen sind `b.status = 'storniert'` und `NOT EXISTS (SELECT 1 FROM ARBEIT.CORE.BESTELLUNG b WHERE b.bestell_id = p.bestell_id)`. Bliebe ein Rest, und sei er klein, wäre die Bilanz nicht abgeschlossen; das Controlling will jede Differenz benannt haben.

Als zweiter Weg vergleicht das Lösungs-SQL den Umsatz je Monat aus Fact Table und Core Layer in beide Richtungen und findet keine Abweichung.

</details>
