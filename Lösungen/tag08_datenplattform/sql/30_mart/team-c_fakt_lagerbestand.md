# Team C: fakt_lagerbestand, Periodic Snapshot

Aufgabe: [tag08_datenplattform/sql/30_mart/team-c_fakt_lagerbestand.sql](../../../../tag08_datenplattform/sql/30_mart/team-c_fakt_lagerbestand.sql) (Aufgaben 5.1, 5.3 und 5.4)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Ein Bestand ist ein Zustand an einem Tag. Was ergibt die Summe der Bestände
zweier Lager am selben Tag, was die Summe der Bestände desselben Lagers an
zwei Tagen?

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

- Durchschnitt über die Zeit: zuerst je Tag summieren (`GROUP BY datum_sid`),
  dann über die Tage mitteln.
- Die Zeitraumbedingung für `dim_artikel` lautet wie bei Team A, mit `b.datum`
  als Tag.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

| Lücke | Lösung | Begründung |
|---|---|---|
| 1 | `b.datum >= a.gueltig_ab AND b.datum < a.gueltig_bis` | die Artikelversion am Bestandstag |
| 2 | `b.datum < '2026-01-01'::DATE` | Ladeschnitt. Alle Bestandstage liegen davor; die Bedingung gehört trotzdem in die Lade-Query. |
| 3 | semi-additiv | summierbar über Artikel und Lager, nicht über die Zeit |
| 4 | `d.datum = '2025-12-31'::DATE` | 79'024 Stück am Jahresende |
| 5 | `datum_sid` | AVG mittelt danach über die 357 Tage mit Daten: 69'543.73 |

### Kontrollwerte

| Prüfung | Wert |
|---|---|
| Zeilen | 1'782'501, gleich `core.bestand` |
| Grain, Platzhalter | 0, 0 |
| Stichtag 31.12.2025 | 79'024 |
| durchschnittlicher Tagesbestand | 69'543.73 |
| Summe über alle Zeilen | 24'827'111, ohne Bedeutung |
| Summe durch 365 | 68'019.48, zählt acht fehlende Tage als null |
| Fan-out ohne Zeitraumbedingung | 3'034'143 Zeilen, Grain-Prüfung 0, Stichtag 134'569 |

Der Fan-out fällt bei der Grain-Prüfung nicht auf: Jede Kopie trägt eine
andere `artikel_sid` und ist auf dem Grain Tag, Artikel, Lager eindeutig. Erst
der Vergleich mit dem Core Layer zeigt ihn, 3'034'143 statt 1'782'501 Zeilen
(Frage 3 in Review 3, Meldung d).

Lösungs-SQL: [team-c_fakt_lagerbestand_loesung.sql](team-c_fakt_lagerbestand_loesung.sql)

</details>
