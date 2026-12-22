# Die Kundendimension nachvollziehen

Aufgabe: [tag07_sql/uebung-4_dim-kunde-nachvollziehen.sql](../../tag07_sql/uebung-4_dim-kunde-nachvollziehen.sql)

<details>
<summary><strong>Tipp 1</strong></summary>

Der MERGE vergleicht nur mit der aktuellen Version eines Kunden (`d.ist_aktuell`). Gehen Sie drei Fälle durch: Kunde neu im Abzug, Kunde bekannt mit gleichem Segment, Kunde bekannt mit anderem Segment. Welcher Zweig greift jeweils, und was bleibt danach für das INSERT übrig?

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Jeder Kunde erhält genau eine erste Version. Jeder Segmentwechsel erzeugt genau eine weitere. Der Unknown Member kommt einmal dazu. Für die Zusammenzählung brauchen Sie also nur die Zahl der Kunden, die Zahl der Segmentwechsel je Abzug und den Unknown Member.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-SQL: [uebung-4_dim-kunde-nachvollziehen_loesung.sql](uebung-4_dim-kunde-nachvollziehen_loesung.sql)

Die Dimension hat 116'683 Sätze, 94'044 davon aktuell. Alle vier Assertions ergeben 0, und `ort` bleibt Type 1.

### Der Ladecode für den 15.7.2025 (Schritte 1 und 2)

| Zweig | betrifft | Zeilen |
|---|---|---:|
| MERGE, UPDATE | Kunden, deren aktuelle Version ein anderes Segment hat als der Abzug. Der Tag des Abzugs wird ihr `gueltig_bis`. | 10'665 |
| MERGE, INSERT | Kunden ohne aktuelle Version, also neu im CRM. Ihre erste Version gilt ab `erfasst_am`. | 6'331 |
| INSERT danach | Kunden, die nach dem MERGE keine aktuelle Version mehr haben, also die eben abgeschlossenen. Die neue Version gilt ab dem Tag des Abzugs. | 10'665 |

Die Zahlen lassen sich aus der Quelle ablesen: 6'331 Kunden fehlen im Abzug vom 15.3., 10'665 haben dort ein anderes Segment. Kunden mit unverändertem Segment fallen durch beide Zweige, ihr Satz bleibt.

Der zweite Durchlauf ist nötig, weil ein MERGE denselben Kunden nicht zugleich abschliessen und neu einfügen kann. `IS DISTINCT FROM` in der Bedingung sorgt dafür, dass auch ein Wechsel von oder zu einem fehlenden Segment zählt; mit `<>` bliebe er unbemerkt.

### Gesamtzahl (Schritt 3)

94'043 erste Versionen plus 10'665 und 11'974 neue Versionen plus 1 Unknown Member ergeben 116'683 Sätze. Aktuell sind 94'044, jeder Kunde einmal und der Unknown Member. Abgeschlossen sind 22'639. Kunden mal Abzüge wäre zu hoch gegriffen, denn eine Version entsteht nur bei einer Änderung.

K000325 hat drei Versionen: «neu» ab der Erfassung am 31.8.2024, «privat» ab 15.7.2025 und «geschaeft» ab 15.11.2025. Die erste beginnt mit `erfasst_am` und nicht mit dem ersten Abzug, sonst fänden Bestellungen vor dem 15.3.2025 keine Version.

### Assertions (Schritt 4)

Alle vier ergeben 0, für DIM_KUNDE wie für DIM_ARTIKEL. Voraussetzung ist eine Quelle ohne Dubletten. Ein neuer Kunde mit zwei Zeilen im Abzug erhielte zwei aktuelle Versionen, und wenn zwei Quellzeilen dieselbe Zielzeile ändern, bricht Snowflake den MERGE mit einem Fehler ab. Der Core Layer entfernt die Dubletten deshalb vorher.

### `ort` als Type 2 (Schritt 5)

Die Query findet 235 zusätzliche Versionen. 120 Mal fehlte der Ort im früheren Abzug, 115 Mal im späteren. Einen Wechsel zwischen zwei bekannten Orten gibt es im Datenbestand nicht, jede dieser Versionen stünde also für einen Umzug, den es nie gab. Für die Frage des Marketings taugt das nicht, und `ort` bleibt Type 1 mit dem letzten bekannten Wert.

Das CRM schreibt für einen fehlenden Ort meist den Text 'nan'. Der Core Layer macht daraus NULL, damit 'nan' nicht als Ortsname gilt.

</details>
