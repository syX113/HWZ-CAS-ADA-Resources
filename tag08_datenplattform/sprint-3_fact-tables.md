# Sprint 3: Fact Tables

14.15 bis 15.15 Uhr, danach Review 3 bis 15.35 Uhr. Um 14.30 Uhr trifft die
dritte Nachlieferung ein.

## Auftrag

Jedes Team lädt seine Fact Table und verbindet sie mit den Dimensionen zum
Star Schema. Für den Anschluss an eine historisierte Dimension zählt die
Event Time: Eine Bestellung vom 3. März erhält die Version, die am 3. März
galt.

| Team | Datei | Objekt | Grain |
|---|---|---|---|
| A | [sql/30_mart/team-a_fakt_bestellung.sql](sql/30_mart/team-a_fakt_bestellung.sql) | `mart.fakt_bestellung` | eine Zeile je Bestellposition |
| B | [sql/30_mart/team-b_fakt_ansicht.sql](sql/30_mart/team-b_fakt_ansicht.sql) | `mart.fakt_ansicht` | Tag, Besucher, Artikel, Kanal |
| C | [sql/30_mart/team-c_fakt_lagerbestand.sql](sql/30_mart/team-c_fakt_lagerbestand.sql) | `mart.fakt_lagerbestand` | Tag, Artikel, Lager |
| D | [sql/30_mart/team-d_fakt_retoure.sql](sql/30_mart/team-d_fakt_retoure.sql) | `mart.fakt_retoure` | eine Zeile je Retoure |

### Definition of Done

- Der Grain steht im Kopfkommentar und ist mit einer Query auf Eindeutigkeit
  belegt.
- Jede Zeile ist an die zur Event Time gültige Dimensionsversion gebunden.
- Der Ladeschnitt ist als Filter gesetzt.
- Ein zweiter Lauf ändert nichts.
- Facts ohne gültige Referenz sind über Platzhalter oder Inferred Member
  aufgenommen.
- Die Kennzahlenart ist genannt.
- Die Abweichung zum Core Layer ist beziffert.
- Die fünf Governance-Angaben stehen, `classification` als strengste aller
  Beiträge.

## Tipps aus der Praxis

- Snowflake erzwingt keinen Primary Key. Der Grain ist erst belegt, wenn
  `COUNT(*) - COUNT(DISTINCT <Grain>)` 0 ergibt.
- Halboffener Zeitraum beim Anschluss:
  `AND b.bestelltag >= k.gueltig_ab AND b.bestelltag < k.gueltig_bis`.
  Ohne diese Bedingung trifft jede Zeile jede Version (Fan-out).
- `COALESCE(k.kunde_sid, -1)` nach einem `LEFT JOIN` behält die Zeile und
  macht die fehlende Referenz sichtbar.
- Eine Fact Table erbt `classification` von allen Beiträgen. Wer `dim_kunde`
  verbindet, erbt deren Einstufung.

## Aufgabe 5.1: Fact Table laden

| Format | Richtzeit | Sozialform |
|---|---|---|
| Lücke im Gerüst | 40 Minuten | im Team, Datei des eigenen Teams |

### Ausgangslage

Das Gerüst Ihres Teams enthält die Lade-Query mit Lücken und die
Prüf-Queries.

### Material

Die Datei Ihres Teams aus der Tabelle unter [Auftrag](#auftrag).

### Aufgabe

1. Füllen Sie die Lücken und führen Sie die Datei aus.
2. Beantworten Sie die Fragen im Gerüst.
3. Team B führt die Datei nach 14.30 Uhr ein zweites Mal aus, nachdem
   `sql/20_core/team-b_event_artikel.sql` die dritte Nachlieferung übernommen
   hat.

### Ergebnis

Eine lauffähige Datei; Zeilenzahl, Kennzahlensumme und die Prüfungen am Ende
der Datei als Grundlage für Review 3.

## Aufgabe 5.2: Zwei Ladeläufe, zwei Ergebnisse

| Format | Richtzeit | Sozialform |
|---|---|---|
| Vorhersage | 10 Minuten | im Team |

### Ausgangslage

Team B lädt `fakt_ansicht` um 14.20 Uhr, nach der zweiten Nachlieferung:
183'753 Zeilen, 258'302 Ansichten. Um 14.30 Uhr kommt die dritte
Nachlieferung mit 3'700 Zeilen. Nach Abzug von Dubletten und Events nach dem
Ladeschnitt bleiben 967 neue Ansichten im Geschäftsjahr.

### Material

Zwei Ladeläufe stehen zur Wahl:

```sql
-- Lauf A: nur Tage anfügen, die in der Fact Table noch fehlen
INSERT INTO mart.fakt_ansicht
SELECT * FROM (<Ansichten je Grain>) q
WHERE q.datum_sid NOT IN (SELECT DISTINCT datum_sid FROM mart.fakt_ansicht);

-- Lauf B: MERGE auf dem Grain
MERGE INTO mart.fakt_ansicht f USING (<Ansichten je Grain>) q
ON f.datum_sid = q.datum_sid AND f.besucher_id = q.besucher_id
AND f.artikel_sid = q.artikel_sid AND f.kanal_sid = q.kanal_sid
WHEN MATCHED AND f.ansichten <> q.ansichten THEN UPDATE SET ansichten = q.ansichten
WHEN NOT MATCHED THEN INSERT ...;
```

### Aufgabe

1. Wie viele Zeilen und wie viele Ansichten zeigt `fakt_ansicht` nach Lauf A,
   wie viele nach Lauf B?
2. Warum wächst die Zeilenzahl bei Lauf B um weniger als 967?
3. Was zeigt ein dritter Lauf B ohne neue Daten?

### Ergebnis

Zwei Paare aus Zeilen und Ansichten, zuerst geschätzt, dann mit der eigenen
Tabelle geprüft, und eine Erklärung in zwei Sätzen.

## Aufgabe 5.3: Bestand über die Zeit

| Format | Richtzeit | Sozialform |
|---|---|---|
| Zahl plausibilisieren | 5 Minuten | im Team |

### Ausgangslage

Die Geschäftsleitung fragt Team C: «Wie viele Stück lagen am Jahresende im
Lager, und wie hoch war der Bestand im Jahresdurchschnitt?» Im Team kursieren
vier Zahlen aus `fakt_lagerbestand`.

### Material

| Zahl | Query |
|---:|---|
| 24'827'111 | Summe `bestand` über alle Zeilen |
| 79'024 | Summe `bestand` am 31.12.2025 |
| 69'543.73 | Durchschnitt der Tagessummen über alle Tage mit Daten |
| 68'019.48 | Summe über alle Zeilen geteilt durch 365 |

### Aufgabe

1. Welche Zahl beantwortet welche Frage?
2. Welche Zahlen sind ohne Bedeutung, und warum?
3. Was hat der Unterschied zwischen den beiden Durchschnitten mit Review 1 zu
   tun?

### Ergebnis

Zwei Antworten mit Zahl und je ein Satz zu den beiden verworfenen Zahlen.

## Aufgabe 5.4: Review 3, Abweichungen eingrenzen

| Format | Richtzeit | Sozialform |
|---|---|---|
| Fehlersuche | 20 Minuten | Plenum |

### Ausgangslage

Jedes Team zeigt Zeilenzahl, Kennzahlensumme, Ladeschnitt und
Vollständigkeitsprüfung. Abweichungen vom Kontrollwert werden in fester
Reihenfolge eingegrenzt; die erste zutreffende Frage nennt die Ursache:

1. Ist der Ladeschnitt derselbe wie beim Kontrollwert? Wenn nein:
   verschiedene Bezugszeitpunkte, Ladeschnitt der Plattform übernehmen.
2. Ist der Grain eindeutig? Wenn nein: Grain verletzt.
3. Hat die Fact Table mehr Zeilen als der Core Layer? Wenn ja: Fan-out über
   eine historisierte Dimension.
4. Hat sie weniger Zeilen als der Kontrollwert? Wenn ja: nachgetragene Daten
   fehlen, Ladelauf wiederholen.
5. Gibt es Zeilen mit Surrogate Key `-1`? Wenn ja: verwaiste Referenzen,
   Platzhalter oder Inferred Member prüfen.
6. Sonst: Fehler im Ladelauf.

### Material

Fünf Meldungen aus den Teams:

| Meldung | Team | gemeldet |
|---|---|---|
| a | D | 8'581 Zeilen, `retourwert` 523'656.97 |
| b | C | 3'034'143 Zeilen, Bestand am 31.12.2025 134'569 Stück |
| c | B | um 15.15 Uhr 183'753 Zeilen, 258'302 Ansichten |
| d | B | 184'460 Zeilen, 259'295 Ansichten |
| e | A | 71'633 Zeilen, davon 1'902 mit `kunde_sid = -1` |

### Aufgabe

1. Welche Frage der Reihenfolge entscheidet jede Meldung, und was ist die
   Ursache?
2. Welche Meldung ist kein Fehler?

### Ergebnis

Je Meldung die Nummer der entscheidenden Frage und die Ursache in einem Satz.

> [!TIP]
> Tipps und Lösung: [Lösungen/tag08_datenplattform/sprint-3_fact-tables.md](../Lösungen/tag08_datenplattform/sprint-3_fact-tables.md)
