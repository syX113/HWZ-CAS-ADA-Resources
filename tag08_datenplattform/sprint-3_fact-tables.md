# Sprint 3: Fact Tables

Sprint 3 dauert von 14.15 bis 15.15 Uhr, danach folgt Review 3 bis 15.35 Uhr.
Um 14.30 Uhr trifft die dritte Nachlieferung ein.

## Auftrag

Jedes Team lädt seine Fact Table und verbindet sie mit den Dimensionen zum
Star Schema. Für den Anschluss an eine historisierte Dimension zählt die
Event Time. Eine Bestellung vom 3. März erhält also die Version, die am
3. März galt.

| Team | Datei | Objekt | Grain |
|---|---|---|---|
| A | [sql/30_mart/team-a_fakt_bestellung.sql](sql/30_mart/team-a_fakt_bestellung.sql) | `mart.fakt_bestellung` | eine Zeile je Bestellposition |
| B | [sql/30_mart/team-b_fakt_ansicht.sql](sql/30_mart/team-b_fakt_ansicht.sql) | `mart.fakt_ansicht` | Tag, Besucher, Artikel, Kanal |
| C | [sql/30_mart/team-c_fakt_lagerbestand.sql](sql/30_mart/team-c_fakt_lagerbestand.sql) | `mart.fakt_lagerbestand` | Tag, Artikel, Lager |
| D | [sql/30_mart/team-d_fakt_retoure.sql](sql/30_mart/team-d_fakt_retoure.sql) | `mart.fakt_retoure` | eine Zeile je Retoure |

### Definition of Done

- Der Grain steht im Kopfkommentar und ist mit einer Query auf Eindeutigkeit
  geprüft.
- Jede Zeile ist an die Dimensionsversion gebunden, die zur Event Time galt.
- Der Ladeschnitt ist als Filter gesetzt.
- Ein zweiter Lauf ändert nichts.
- Facts ohne gültige Referenz sind über Platzhalter oder Inferred Member
  aufgenommen.
- Die Kennzahlenart ist genannt.
- Die Abweichung zum Core Layer ist beziffert.
- Die fünf Governance-Angaben stehen, `classification` als strengste aller
  Beiträge.

## Tipps aus der Praxis

- Snowflake erzwingt keinen Primary Key. Der Grain ist erst geprüft, wenn
  `COUNT(*) - COUNT(DISTINCT <Grain>)` 0 ergibt.
- Halboffener Zeitraum beim Anschluss:
  `AND b.bestelltag >= k.gueltig_ab AND b.bestelltag < k.gueltig_bis`.
  Ohne diese Bedingung trifft jede Zeile jede Version (Fan-out).
- `COALESCE(k.kunde_sid, -1)` nach einem `LEFT JOIN` behält die Zeile und
  macht die fehlende Referenz sichtbar.
- Eine Fact Table erbt `classification` von allen Beiträgen. Wer `dim_kunde`
  verbindet, erbt deren Einstufung.

## Aufgabe 5.1: Fact Table laden

Im Team, 40 Minuten, in der Datei des eigenen Teams.

### Ausgangslage

Das Gerüst Ihres Teams enthält die Lade-Query mit Lücken und die
Prüf-Queries.

### Unterlagen

Die Datei Ihres Teams aus der Tabelle unter [Auftrag](#auftrag).

### Aufgabe

1. Füllen Sie die Lücken und führen Sie die Datei aus.
2. Beantworten Sie die Fragen im Gerüst.
3. Team B führt die Datei nach 14.30 Uhr ein zweites Mal aus, nachdem
   `sql/20_core/team-b_event_artikel.sql` die dritte Nachlieferung übernommen
   hat.

Halten Sie Zeilenzahl, Kennzahlensumme und die Ergebnisse der Prüfungen am
Ende der Datei fest. Sie brauchen sie in Review 3.

## Aufgabe 5.2: Zwei Ladeläufe, zwei Ergebnisse

Im Team, 10 Minuten.

### Ausgangslage

Nach dem Kurs soll ein Task `fakt_ansicht` jede Stunde laden. Team B muss
entscheiden, welcher Ladelauf in diesen Task kommt. Als Testfall dient die
dritte Nachlieferung: Team B hat `fakt_ansicht` um 14.20 Uhr geladen, nach der
zweiten Nachlieferung, mit 183'753 Zeilen und 258'302 Ansichten. Um 14.30 Uhr
kommt die dritte Nachlieferung mit 3'700 Zeilen. Ohne Dubletten und ohne
Events nach dem Ladeschnitt bleiben 967 neue Ansichten im Geschäftsjahr.

### Unterlagen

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
   wie viele nach Lauf B? Schätzen Sie zuerst. Sobald Team B nach 14.30 Uhr
   geladen hat, können alle Teams die Zahlen von Lauf B in `mart.fakt_ansicht`
   nachsehen.
2. Warum wächst die Zeilenzahl bei Lauf B um weniger als 967?
3. Was zeigt ein dritter Lauf B ohne neue Daten?

Entscheiden Sie zum Schluss, welcher Lauf in den Task kommt, und begründen
Sie das in zwei Sätzen.

## Aufgabe 5.3: Bestand über die Zeit

Im Team, 5 Minuten.

### Ausgangslage

Die Geschäftsleitung fragt Team C: «Wie viele Stück lagen am Jahresende im
Lager, und wie hoch war der Bestand im Jahresdurchschnitt?» Im Team kursieren
vier Zahlen aus `fakt_lagerbestand`.

### Unterlagen

| Zahl | Query |
|---:|---|
| 24'827'111 | Summe `bestand` über alle Zeilen |
| 79'024 | Summe `bestand` am 31.12.2025 |
| 69'543.73 | Durchschnitt der Tagessummen über alle Tage mit Daten |
| 68'019.48 | Summe über alle Zeilen geteilt durch 365 |

### Aufgabe

1. Welche Zahl beantwortet welche Frage der Geschäftsleitung?
2. Welche Zahlen sind ohne Bedeutung, und warum?
3. Was hat der Unterschied zwischen den beiden Durchschnitten mit Review 1 zu
   tun?

Notieren Sie die Antwort an die Geschäftsleitung mit den beiden Zahlen.

## Aufgabe 5.4: Review 3, Abweichungen eingrenzen

Im Plenum, 20 Minuten.

### Ausgangslage

Bevor die Leitung E-Commerce die erste Auswertung erhält, zeigt jedes Team
Zeilenzahl, Kennzahlensumme, Ladeschnitt und Vollständigkeitsprüfung seiner
Fact Table. Weicht eine Zahl vom Kontrollwert ab, gehen Sie die folgenden
Fragen der Reihe nach durch. Die erste Frage, die zutrifft, nennt die Ursache.

1. Gilt derselbe Ladeschnitt wie beim Kontrollwert? Wenn nicht, beziehen sich
   die Zahlen auf verschiedene Zeitpunkte; übernehmen Sie den Ladeschnitt der
   Plattform.
2. Ist der Grain eindeutig? Wenn nicht, ist der Grain verletzt.
3. Hat die Fact Table mehr Zeilen als der Core Layer? Wenn ja, liegt ein
   Fan-out über eine historisierte Dimension vor.
4. Hat sie weniger Zeilen als der Kontrollwert? Wenn ja, fehlen nachgetragene
   Daten; wiederholen Sie den Ladelauf.
5. Gibt es Zeilen mit Surrogate Key `-1`? Wenn ja, fehlt eine Referenz;
   prüfen Sie Platzhalter und Inferred Member.
6. Trifft keine Frage zu, liegt ein Fehler im Ladelauf vor.

### Unterlagen

Fünf Meldungen aus den Teams:

| Meldung | Team | gemeldet |
|---|---|---|
| a | B | um 15.15 Uhr 183'753 Zeilen, 258'302 Ansichten |
| b | D | 8'581 Zeilen, `retourwert` 523'656.97 |
| c | A | 71'633 Zeilen, davon 1'902 mit `kunde_sid = -1` |
| d | C | 3'034'143 Zeilen, Bestand am 31.12.2025 134'569 Stück |
| e | B | 184'460 Zeilen, 259'295 Ansichten |

### Aufgabe

1. Bei welcher Frage halten Sie für jede Meldung an, und was ist die
   Ursache?
2. Welche Meldung ist kein Fehler?

Notieren Sie je Meldung die Nummer der Frage und die Ursache.

> [!TIP]
> Tipps und Lösung: [Lösungen/tag08_datenplattform/sprint-3_fact-tables.md](../Lösungen/tag08_datenplattform/sprint-3_fact-tables.md)
