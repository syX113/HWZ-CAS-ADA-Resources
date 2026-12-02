# Sprint 3: Fact Tables

Aufgabe: [tag08_datenplattform/sprint-3_fact-tables.md](../../tag08_datenplattform/sprint-3_fact-tables.md)

## Aufgabe 5.1: Fact Table laden

| Team | Tipps und Lösung | Lösungs-SQL |
|---|---|---|
| A | [sql/30_mart/team-a_fakt_bestellung.md](sql/30_mart/team-a_fakt_bestellung.md) | [team-a_fakt_bestellung_loesung.sql](sql/30_mart/team-a_fakt_bestellung_loesung.sql) |
| B | [sql/30_mart/team-b_fakt_ansicht.md](sql/30_mart/team-b_fakt_ansicht.md) | [team-b_fakt_ansicht_loesung.sql](sql/30_mart/team-b_fakt_ansicht_loesung.sql) |
| C | [sql/30_mart/team-c_fakt_lagerbestand.md](sql/30_mart/team-c_fakt_lagerbestand.md) | [team-c_fakt_lagerbestand_loesung.sql](sql/30_mart/team-c_fakt_lagerbestand_loesung.sql) |
| D | [sql/30_mart/team-d_fakt_retoure.md](sql/30_mart/team-d_fakt_retoure.md) | [team-d_fakt_retoure_loesung.sql](sql/30_mart/team-d_fakt_retoure_loesung.sql) |

## Aufgabe 5.2: Zwei Ladeläufe, zwei Ergebnisse

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Auf welche Tage fallen die nachgetragenen Ansichten? Es sind Late Events aus
dem Geschäftsjahr, also Events von Tagen, die `fakt_ansicht` schon kennt.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Eine neue Ansicht wird nur dann zu einer neuen Zeile, wenn ihre Kombination
aus Tag, Besucher, Artikel und Kanal noch nicht vorkommt. Sonst erhöht sie die
Zahl `ansichten` einer bestehenden Zeile.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

| Lauf | Zeilen | Ansichten |
|---|---:|---:|
| vor 14.30 Uhr | 183'753 | 258'302 |
| Lauf A, Tage anfügen | 183'753 | 258'302 |
| Lauf B, `MERGE` | 184'342 | 259'269 |
| dritter Lauf B ohne neue Daten | 184'342 | 259'269 |

### Begründung

Lauf A fügt nichts an. Jede der 967 Ansichten fällt auf einen Tag, für den
schon Zeilen bestehen, und `NOT IN` filtert sie heraus. Lauf B nimmt alle 967
auf. 589 davon bilden neue Kombinationen und damit 589 neue Zeilen mit je
einer Ansicht; die übrigen 378 erhöhen bestehende Zeilen. Deshalb wächst die
Zeilenzahl um weniger als 967.

Ein dritter Lauf B ändert nichts, denn jede Kombination existiert, und die
Bedingung `f.ansichten <> q.ansichten` trifft auf keine Zeile zu. Der Ladelauf
ist wiederholbar.

In den Task kommt Lauf B. Nur er nimmt Late Events auf, die auf Tage fallen,
für die schon Zeilen bestehen, und er lässt sich beliebig oft ausführen.

### Typische Denkfehler

- Viele halten Lauf A für sicher, weil er nichts doppelt lädt. Er lädt aber
  auch nichts nach, und die Lücke bleibt ohne Meldung bestehen.

</details>

## Aufgabe 5.3: Bestand über die Zeit

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Ein Bestand ist ein Zustand, keine Bewegung. Zählen Sie: Wie oft steckt
dasselbe Stück in der Summe über alle Zeilen, wenn es das ganze Jahr im Lager
liegt?

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

- **Jahresende: 79'024 Stück**, die Summe am Stichtag 31.12.2025.
- **Jahresdurchschnitt: 69'543.73 Stück**, der Durchschnitt der Tagessummen
  über die 357 Tage mit Daten.

Eine mögliche Antwort an die Geschäftsleitung: «Am 31.12.2025 lagen 79'024
Stück an Lager. Im Durchschnitt der 357 Tage, für die Daten vorliegen, waren
es 69'543.73 Stück; für acht Tage fehlt die Lieferung der Lagerverwaltung.»

### Begründung

24'827'111 ist ohne Bedeutung, denn die Summe über alle Zeilen addiert
denselben Bestand an jedem der 357 Tage. `bestand` ist semi-additiv, also
summierbar über Artikel und Lager, aber nicht über die Zeit. 68'019.48 ist
falsch, weil die Division durch 365 die acht fehlenden Tage als Bestand null
behandelt. Genau diese Annahme hat Review 1 zurückgewiesen: Ein fehlender Tag
ist ein unbekannter Bestand.

</details>

## Aufgabe 5.4: Review 3, Abweichungen eingrenzen

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Gehen Sie die Fragen streng der Reihe nach durch und hören Sie bei der ersten
auf, die zutrifft. Für Frage 1 hilft der Unterschied zwischen dem Ladeschnitt
in Schweizer Zeit und einem in UTC.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Kontrollwerte: `fakt_retoure` 8'357 Zeilen und 509'254.25 CHF,
`fakt_lagerbestand` 1'782'501 Zeilen und 79'024 Stück am 31.12.2025,
`fakt_ansicht` 184'342 Zeilen und 259'269 Ansichten nach 14.30 Uhr,
`fakt_bestellung` 71'633 Zeilen.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

| Meldung | Frage | Ursache |
|---|---:|---|
| a, B | 4 | Es fehlen Nachträge. Um 15.15 Uhr ist die dritte Nachlieferung da, die Tabelle zeigt aber den Stand vor 14.30 Uhr. Team B führt den Core Layer nach und führt den `MERGE` erneut aus, statt nur Tage anzufügen. |
| b, D | 1 | Der Ladeschnitt fehlt. Die 224 Retouren vom 1. bis 10.1.2026 sind enthalten, 8'581 statt 8'357 Zeilen und 14'402.72 CHF zu viel. Der Filter fehlt in der Lade-Query, und der Kalender reicht schon ins Jahr 2026 (Tipp 2 zu `fakt_retoure`). |
| c, A | 5 | Die 1'902 Zeilen mit `-1` sind Positionen aus den 1'495 Bestellungen, deren Kundennummer keinen Stammsatz hat. So beschlossen, kein Fehler. |
| d, C | 3 | Fan-out. Team C hat `dim_artikel` ohne Zeitraumbedingung angeschlossen, und jeder Tagesbestand trifft jede Preisversion seines Artikels. Frage 2 schlägt nicht an, weil die Kopien verschiedene `artikel_sid` tragen und auf dem Grain eindeutig sind. |
| e, B | 1 | Ladeschnitt und Tag sind in UTC statt in Europe/Zurich gerechnet, und 00.00 Uhr UTC ist 01.00 Uhr in Zürich. Die Zahlen beziehen sich auf einen anderen Zeitpunkt als die Vorgabe der Plattform. |

Kein Fehler ist Meldung c. Sie stimmt mit dem Kontrollwert überein, und die
Zeilen mit `-1` sind die beschlossene Behandlung eines Mangels der Quelle.

Zu Meldung d: Bei Team A wäre derselbe Fehler schon an Frage 2 aufgefallen.
Mit der Bestellposition als Grain erscheinen 39'342 Positionen zwei- oder
dreimal, 121'521 Zeilen statt 71'633. Ein Grain mit eigener Kennung
(Degenerate Dimension) macht einen Fan-out früher sichtbar als ein Grain aus
Surrogate Keys.

</details>
