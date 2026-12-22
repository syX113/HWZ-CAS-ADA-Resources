# Reflexion 2: Laden und Historie

Aufgabe: [tag08_datenplattform/reflexion-2_laden-und-historie.md](../../tag08_datenplattform/reflexion-2_laden-und-historie.md)

<details>
<summary><strong>Tipp 1</strong></summary>

Fragen Sie bei jeder Aussage zuerst, auf welchem Layer sie spielt: Was behält RAW, was macht CORE daraus, was zeigt MART? Die Zahlen in den Unterlagen gehören zu den Aussagen 1 und 4.

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Zu Aussage 3: An welchem Tag beginnt in `dim_kunde` eine neue Version, und an welchem Tag hat die Kundin ihr Segment tatsächlich gewechselt? Zu Aussage 5: Darf sich die Zahl für Juni noch ändern, wenn Late Events nachgetragen werden?

</details>

<details>
<summary><strong>Lösung</strong></summary>

| Nr. | Aussage | Urteil |
|---:|---|---|
| 1 | nur den neusten CRM-Abzug aufbewahren | stimmt nicht |
| 2 | frühere Bestellungen zeigen den neuen Ort | stimmt |
| 3 | das Segment am Bestelltag | stimmt nur, wenn das CRM jeden Wechsel mit seinem Datum liefert |
| 4 | wiederholte Events zählen doppelt | stimmt nicht, solange CORE per `MERGE` auf `event_id` lädt |
| 5 | eine der beiden Zahlen ist falsch | stimmt nicht; stimmt erst, wenn der Juni abgeschlossen ist |

### Aussage 1, nur der neuste Abzug

`dim_kunde` ist abgeleitet und muss sich jederzeit aus den Dateien neu herstellen lassen. Die 22'639 Segmentwechsel stehen nur in den Unterschieden zwischen den drei Abzügen: 10'665 gelten ab dem 15.7., 11'974 ab dem 15.11. Das CRM selbst kennt nur den aktuellen Stand. Aus dem neusten Abzug allein entstehen 94'043 Sätze ohne jede Historie, und jedes neue Type-2-Attribut braucht alle drei Abzüge.

Auch im laufenden Betrieb entsteht ein Schaden. Läuft die Datei von Team A mit nur dem neusten Abzug, öffnet der `MERGE` die erste Version jedes Kunden bis 9999-12-31 und lässt die späteren Versionen stehen. 22'353 Kunden haben danach zwei aktuelle Versionen, die sich überschneiden, und die Assertions aus Review 2 schlagen an.

Eine Ausnahme bleibt: Ein Löschbegehren gilt auch für die Abzüge im Raw Layer.

### Aussage 2, der neue Ort

Nur `segment` ist Type 2. `ort` ist Type 1 mit dem letzten bekannten Wert, und der `MERGE` schreibt ihn in jede Version eines Kunden; in `dim_kunde` hat kein Kunde zwei verschiedene Orte. Nach einem Umzug zeigen deshalb auch frühere Bestellungen den neuen Ort. So ist es beschlossen (Aufgabe 4.2). In den Daten kommt kein Umzug vor, die Lücken im Ort sind keine Wechsel. Führte der Data Contract `ort` als Type 2, wäre die Aussage falsch.

### Aussage 3, das Segment am Bestelltag

Eine neue Version beginnt am Abzugstag, denn vom Wechsel erfährt die Plattform erst mit dem nächsten Abzug. Bei 36'209 der 69'731 Positionen mit bekanntem Kunden endet die Version am nächsten Abzugstag. Ob die Bestellung vor oder nach dem Wechsel lag, ist nicht bekannt; diese Positionen tragen 2'235'560.10 CHF. Vor dem ersten Abzug gilt das Segment vom 15.3. rückwirkend ab `erfasst_am`; das betrifft 9'919 Positionen mit 592'443.51 CHF.

Genau wird es erst, wenn das CRM jeden Wechsel mit Datum liefert, etwa als Change Log. Tägliche Abzüge verkleinern das Fenster auf einen Tag. Trotz dieser Unschärfe liegt Type 2 viel näher an der Wirklichkeit als der aktuelle Stand: Mit der Version am Bestelltag entfallen 2'598'403.25 CHF auf das Segment `neu`, mit der aktuellen Version nur 521'608.19 CHF.

### Aussage 4, doppelte Ansichten

Der Core Layer lädt per `MERGE` auf `event_id` und fügt nur Events an, die er noch nicht kennt. Von den 3'980 Zeilen der ersten Nachlieferung waren 520 schon geladen, 164 davon Ansichten; `core.event` wuchs deshalb nur um 3'460. Die zweite und die dritte Nachlieferung wiederholen je 490 Events. RAW behält die Wiederholungen, weil es festhält, was geliefert wurde, und `fakt_ansicht` zählt aus CORE.

Doppelt gezählt würde, wenn CORE mit `INSERT` statt `MERGE` lädt oder wenn die Quelle eine Wiederholung mit neuer `event_id` schickt. Im zweiten Fall hilft nur eine Regel über den Inhalt.

### Aussage 5, zwei Zahlen für den Juni

Beide Zahlen stimmen für ihren Stand. Die Plattform trägt Late Events nach, und der Juni wächst mit jeder Lieferung: 19'518 Ansichten aus der Erstlieferung, dann 71, 92 und 69 dazu. Ein Bericht nennt deshalb Ladeschnitt und Ladezeitpunkt, etwa «Geschäftsjahr 2025, Stand nach der Nachlieferung von 14.30 Uhr». Ohne diese Angabe lässt sich eine Zahl nicht prüfen.

Anders wäre es, wenn der Juni nach einer Frist abgeschlossen wäre. Dann verletzte die zweite Zahl die eigene Regel, und späte Ansichten gehörten in eine getrennt geführte Korrektur.

### Prüfung in Snowflake

Nach Sprint 3: Positionen, deren Kundenversion am nächsten Abzugstag endet, gezählt ab dem vorherigen Abzug. Erwartet werden 36'209 Positionen mit 2'235'560.10 CHF.

```sql
SELECT COUNT(*)      AS order_lines_in_window,
       SUM(f.umsatz) AS revenue_in_window
FROM mart.fakt_bestellung f
JOIN mart.dim_datum d ON d.datum_sid = f.datum_sid
JOIN mart.dim_kunde k ON k.kunde_sid = f.kunde_sid
WHERE (k.gueltig_bis = '2025-07-15'::DATE AND d.datum >= '2025-03-15'::DATE)
   OR (k.gueltig_bis = '2025-11-15'::DATE AND d.datum >= '2025-07-15'::DATE);
```

### Fürs Plenum

Zuerst stimmt das Plenum je Aussage per Handzeichen ab, danach kommen die markierten Aussagen dran.

1. Welche Zahl hat entschieden, wo sich die Paare nicht einig waren?
2. Was müsste das CRM liefern, damit Aussage 3 stimmt?
3. Wie sieht der Kopf eines Berichts aus, nach dem niemand mehr Aussage 5 macht?

</details>
