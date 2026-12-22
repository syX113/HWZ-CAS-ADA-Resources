# Umsatz mit Neukunden

Aufgabe: [tag06_data_engineering/uebung-2_umsatz-mit-neukunden.ipynb](../../tag06_data_engineering/uebung-2_umsatz-mit-neukunden.ipynb)

<details>
<summary><strong>Tipp 1</strong></summary>

Lesen Sie die Meldung der Prüfung und die Versionen von `K085130`. Wie viele aktuelle Versionen hat der Kunde, und wie lang ist der Zeitraum der neuesten Version?

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Schritt B schliesst alle aktuellen Versionen eines geänderten Kunden. Welche Versionen sind das, wenn Schritt A schon gelaufen ist?

Welche Variante in Abschnitt 3 passt, entscheidet eine Angabe in der Aufgabe: Die Kunden waren «zum Zeitpunkt der Bestellung» im Segment «neu».

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-Notebook: [uebung-2_umsatz-mit-neukunden_loesung.ipynb](uebung-2_umsatz-mit-neukunden_loesung.ipynb)

Mit Kunden, die bei der Bestellung im Segment «neu» waren, entstanden 2'598'403.25 CHF Umsatz. Mit dem heutigen Segment sind es nur 521'608.19 CHF, weil viele Neukunden im Lauf des Jahres zu «privat» oder «geschaeft» gewechselt haben.

| Segment | zum Bestellzeitpunkt | mit heutigem Segment |
|---|---:|---:|
| neu | 2'598'403.25 | 521'608.19 |
| privat | 1'272'980.39 | 2'532'262.45 |
| geschaeft | 299'695.56 | 1'087'773.79 |
| grosskunde | 11'512.38 | 40'947.15 |

### Die Historie (Abschnitte 1 und 2)

Zuerst werden die abgelösten Versionen geschlossen, danach die neuen eingefügt. In der Aufgabenfassung ist es umgekehrt. Schritt B findet dann zu jedem geänderten Kunden zwei aktuelle Versionen und schliesst beide, auch die eben angehängte. Deren Zeitraum beginnt und endet am selben Tag, und der Kunde hat keine aktuelle Version mehr. Im nächsten Abzug gilt er deshalb als neu und erhält eine weitere Version, die sich mit den alten überschneidet. Die Prüfung meldet 11'732 Kunden ohne genau eine aktuelle Version.

Mit der richtigen Reihenfolge hat die Historie 116'922 Versionen für 94'043 Kunden, und alle vier Assertions sind erfüllt. `K085130` war vom 22.8.2021 bis 15.7.2025 im Segment «neu», danach bis 15.11.2025 «privat», seither «geschaeft».

### Die passende Variante (Frage 1)

Variante 2, denn für die Budgetrunde zählt, wer bei der Bestellung neu war. Variante 1 beantwortet eine andere Frage, nämlich wie viel Umsatz von den Kunden stammt, die heute in einem Segment sind. Beide Zahlen sind richtig gerechnet, im Bericht muss deshalb stehen, welche gemeint ist.

### Mehr Zeilen als Positionen (Frage 2)

Ohne Bedingung auf den Zeitraum verbindet der Join jede Position mit jeder Version des Kunden. Positionen von Kunden mit zwei oder drei Versionen erscheinen zwei- oder dreimal. So entstehen 112'291 statt 69'731 Zeilen und 2'630'950.54 CHF zu viel Umsatz (Fan-out). Ein Join mit einer Type-2-Tabelle braucht immer Business Key und Zeitraum.

### Positionen ohne Version (Frage 3)

1'902 Positionen mit 116'831.80 CHF finden keine Version. 1'861 davon stammen von Kunden, die erst ab dem 17. November bestellt haben und nach dem letzten Abzug vom 15. November erfasst wurden. 41 haben eine Kundennummer mit K9, die es im CRM nicht gibt.

Der Core Layer sollte diese Positionen behalten und einem Platzhalter «unbekannter Kunde» zuordnen. Liefert ein späterer Abzug den Kunden, wird die Zuordnung nachgetragen. Tag 7 setzt das mit einem Platzhaltersatz in der Dimension um.

### Zwei Annahmen in dieser Historie

Neue Kunden erhalten ihre erste Version ab dem Erfassungsdatum, obwohl niemand weiss, was vor dem ersten Abzug galt. Würde die Version erst am Tag des Abzugs beginnen, hätten alle Bestellungen vor dem 15. März 2025 keine. Die Annahme gehört in die Dokumentation.

Im Ort steht in 2'510 Abzugszeilen der Text `nan`, ein Überbleibsel eines Exports. Die Historie behandelt ihn hier als Wert. Die Tage 7 und 8 machen daraus `NULL`. Dann zählen fünf Wechsel zwischen leerem Ort und `nan` nicht mehr als Änderung, und es entstehen 116'917 Versionen.

</details>
