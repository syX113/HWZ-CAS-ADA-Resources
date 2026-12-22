# Team C: fakt_lagerbestand, Periodic Snapshot

Aufgabe: [tag08_datenplattform/sql/30_mart/team-c_fakt_lagerbestand.sql](../../../../tag08_datenplattform/sql/30_mart/team-c_fakt_lagerbestand.sql) (Aufgaben 5.1, 5.3 und 5.4)

<details>
<summary><strong>Tipp 1</strong></summary>

Ein Bestand ist ein Zustand an einem Tag. Was ergibt die Summe der Bestände zweier Lager am selben Tag, was die Summe der Bestände desselben Lagers an zwei Tagen?

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

- Durchschnitt über die Zeit: zuerst je Tag summieren (`GROUP BY datum_sid`), dann über die Tage mitteln.
- Die Zeitraumbedingung für `dim_artikel` lautet wie bei Team A, mit `b.datum` als Tag.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-SQL: [team-c_fakt_lagerbestand_loesung.sql](team-c_fakt_lagerbestand_loesung.sql)

| Lücke | Lösung | Begründung |
|---|---|---|
| 1 | `b.datum >= a.gueltig_ab AND b.datum < a.gueltig_bis` | die Artikelversion am Bestandstag |
| 2 | `b.datum < '2026-01-01'::DATE` | Ladeschnitt. Alle Bestandstage liegen davor; die Bedingung gehört trotzdem in die Lade-Query. |
| 3 | semi-additiv | summierbar über Artikel und Lager, nicht über die Zeit |
| 4 | `d.datum = '2025-12-31'::DATE` | 79'024 Stück am Jahresende |
| 5 | `datum_sid` | `AVG` mittelt danach über die 357 Tage mit Daten: 69'543.73. |

### Fan-out ohne Zeitraumbedingung (Abschnitt 5)

Es entstehen 3'034'143 Zeilen, und der Stichtag zeigt 134'569 statt 79'024 Stück. Die Grain-Prüfung meldet trotzdem 0, denn jede Kopie trägt eine andere `artikel_sid` und ist auf dem Grain Tag, Artikel, Lager eindeutig. Erst der Vergleich mit den 1'782'501 Zeilen des Core Layers zeigt den Fehler (Frage 3 in Review 3, Meldung d).

### Kontrollwerte

| Prüfung | Wert |
|---|---|
| Zeilen | 1'782'501, gleich `core.bestand` |
| Grain, Platzhalter | 0, 0 |
| Stichtag 31.12.2025 | 79'024 |
| durchschnittlicher Tagesbestand | 69'543.73 |
| Summe über alle Zeilen | 24'827'111, ohne Bedeutung |
| Summe durch 365 | 68'019.48, zählt acht fehlende Tage als null |

</details>
