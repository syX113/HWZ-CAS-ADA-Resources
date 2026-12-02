# Die Kundendimension nachvollziehen

Aufgabe: [tag07_sql/uebung-4_dim-kunde-nachvollziehen.sql](../../tag07_sql/uebung-4_dim-kunde-nachvollziehen.sql)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Der MERGE vergleicht nur mit der aktuellen Version eines Kunden (`d.ist_aktuell`). Gehen Sie drei Fälle durch: Kunde neu im Abzug, Kunde bekannt mit gleichem Segment, Kunde bekannt mit anderem Segment. Welcher Zweig greift jeweils, und was bleibt danach für das INSERT übrig?

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Jeder Kunde erhält genau eine erste Version. Jeder Segmentwechsel erzeugt genau eine weitere. Der Unknown Member kommt einmal dazu. Für die Zusammenzählung brauchen Sie also nur die Zahl der Kunden, die Zahl der Segmentwechsel je Abzug und den Unknown Member.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-SQL: [uebung-4_dim-kunde-nachvollziehen_loesung.sql](uebung-4_dim-kunde-nachvollziehen_loesung.sql)

### Ergebnis

- Vorhersage für den 15.7.2025: Der MERGE schliesst 10'665 Versionen ab (UPDATE) und nimmt 6'331 neue Kunden auf (INSERT im MERGE); das INSERT danach legt 10'665 neue Versionen an.
- Gesamtzahl: 94'043 erste Versionen plus 10'665 plus 11'974 neue Versionen plus 1 Unknown Member ergibt 116'683 Sätze. Aktuell sind 94'044, jeder Kunde einmal und der Unknown Member; abgeschlossen sind 22'639.
- Alle vier Assertions ergeben 0, für DIM_KUNDE wie für DIM_ARTIKEL.
- `ort` bleibt Type 1 mit dem letzten bekannten Wert.

### Begründung

Der Ladecode für einen Abzug arbeitet in zwei Durchläufen:

- MERGE, UPDATE: Kunden, deren aktuelle Version ein anderes Segment hat als der Abzug. Die Version wird mit dem Tag des Abzugs als `gueltig_bis` abgeschlossen.
- MERGE, INSERT: Kunden, die noch keine aktuelle Version haben, also neu im CRM sind. Ihre erste Version gilt ab `erfasst_am`.
- INSERT danach: Kunden, die nach dem MERGE keine aktuelle Version mehr haben, also genau die eben abgeschlossenen. Die neue Version gilt ab dem Tag des Abzugs.

Kunden mit unverändertem Segment fallen durch beide Zweige, ihr Satz bleibt, wie er ist. Ein MERGE allein kann denselben Kunden nicht zugleich abschliessen und neu einfügen; deshalb braucht es den zweiten Durchlauf.

Die Quelle sagt den 15.7.2025 voraus: 6'331 Kunden fehlen im Abzug vom 15.3., 10'665 haben dort ein anderes Segment. Die Dimension bestätigt das, 10'665 Versionen enden am 15.7.2025 und 11'974 am 15.11.2025.

K000325 zeigt alle drei Versionen: «neu» ab der Erfassung am 31.8.2024, «privat» ab 15.7.2025, «geschaeft» ab 15.11.2025. Die erste Version beginnt bei `erfasst_am` und nicht beim ersten Abzug, sonst fänden Bestellungen vor dem 15.3.2025 keine Version.

Zu `ort`: Die Query findet 235 zusätzliche Versionen. 120 Mal fehlte der Ort im früheren Abzug, 115 Mal im späteren. Einen Wechsel zwischen zwei bekannten Orten gibt es im Datenbestand nicht. Ein Type 2 auf `ort` würde also nur fehlende Werte historisieren, und jede Version stünde für einen Umzug, den es nie gab. Für die Frage des Marketings taugt das nicht. Das CRM schreibt für einen fehlenden Ort meist den Text 'nan'; der Core Layer macht daraus NULL, damit 'nan' nicht als Ortsname gilt.

### Typische Denkfehler

- Die Gesamtzahl mit Kunden mal Abzügen schätzen (bis zu 3 je Kunde). Versionen entstehen nur bei einer Änderung.
- `IS DISTINCT FROM` durch `<>` ersetzen: Ein fehlendes Segment würde dann nie als Änderung erkannt.
- Den MERGE mit Dubletten in der Quelle laufen lassen. Ein neuer Kunde erhielte zwei aktuelle Versionen; soll eine Zielzeile von zwei Quellzeilen geändert werden, bricht Snowflake mit einem Fehler zum nicht deterministischen MERGE ab. Der Core Layer entfernt die Dubletten vorher.

</details>
