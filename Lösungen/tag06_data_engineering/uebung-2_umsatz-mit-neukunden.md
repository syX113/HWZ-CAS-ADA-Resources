# Umsatz mit Neukunden

Aufgabe: [tag06_data_engineering/uebung-2_umsatz-mit-neukunden.ipynb](../../tag06_data_engineering/uebung-2_umsatz-mit-neukunden.ipynb)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Lesen Sie die Meldung der Prüfung und die Versionen von `K085130`. Wie viele aktuelle
Versionen hat der Kunde, und wie lang ist der Zeitraum der neuesten Version?

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Schritt B schliesst alle aktuellen Versionen eines geänderten Kunden. Welche Versionen
sind das, wenn Schritt A schon gelaufen ist? Bei der Zuordnung zum Umsatz hilft der
genaue Wortlaut der Frage des Marketings, «zum Zeitpunkt der Bestellung».

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

Mit Kunden, die bei der Bestellung im Segment «neu» waren, entstanden
2'598'403.25 CHF Umsatz. Mit dem heutigen Segment wären es 521'608.19 CHF.

| Segment | zum Bestellzeitpunkt | mit heutigem Segment |
|---|---:|---:|
| neu | 2'598'403.25 | 521'608.19 |
| privat | 1'272'980.39 | 2'532'262.45 |
| geschaeft | 299'695.56 | 1'087'773.79 |
| grosskunde | 11'512.38 | 40'947.15 |

### Begründung

#### Reihenfolge in `historize`

Zuerst schliessen, dann einfügen. In der Aufgabenfassung hängt Schritt A die neue
Version an, bevor Schritt B schliesst. Schritt B schliesst dann auch die eben angehängte
Version. Ihr Zeitraum beginnt und endet am selben Tag, und der Kunde hat keine aktuelle
Version mehr. Im nächsten Abzug gilt er als neu und erhält eine weitere Version, die
sich mit den alten überschneidet. Die Prüfung meldet 11'732 Kunden ohne genau eine
aktuelle Version.

Richtig aufgebaut hat die Historie nach drei Abzügen 116'922 Versionen für 94'043
Kunden, alle vier Assertions sind erfüllt. Der Kunde `K085130` war vom 22.8.2021 bis
15.7.2025 im Segment «neu», danach bis 15.11.2025 «privat», seither «geschaeft».

Im Ort steht in 2'510 Abzugszeilen der Text `nan`, ein Überbleibsel eines Exports. Die
Historie hier behandelt ihn als Wert. Die Tage 7 und 8 machen daraus `NULL`; dann
zählen fünf Wechsel zwischen leerem Ort und `nan` nicht mehr als Änderung, und es
entstehen 116'917 statt 116'922 Versionen.

#### Umsatz je Segment

Die Frage des Marketings für die Budgetrunde beantwortet die Zuordnung zum
Bestellzeitpunkt. Mit dem
heutigen Segment ist der Umsatz kleiner, weil viele Neukunden im Lauf des Jahres zu
«privat» oder «geschaeft» gewechselt haben. Beide Zahlen sind richtig, sie beantworten
verschiedene Fragen.

#### Fan-out

Ohne Bedingung auf den Zeitraum verbindet der Join jede Position mit jeder Version. Es
entstehen 112'291 statt 69'731 Zeilen und 2'630'950.54 CHF zu viel Umsatz. Ein Join
mit einer Type-2-Tabelle braucht immer Business Key und Zeitraum.

#### Positionen ohne Version

1'902 Positionen mit 116'831.80 CHF finden keine Version. 1'861 davon stammen von
Kunden, die erst ab dem 17. November bestellt haben und nach dem letzten Abzug vom
15. November erfasst wurden. 41 haben eine Kundennummer mit K9, die es im CRM nicht
gibt. Der Core Layer sollte diese Positionen einem Platzhalter «unbekannter Kunde»
zuordnen statt sie zu verwerfen; Tag 7 setzt das mit einem Platzhaltersatz um.

#### Annahme zur ersten Version

Neue Kunden erhalten ihre erste Version ab dem Erfassungsdatum. Was vor dem ersten
Abzug galt, weiss niemand; die Annahme gehört in die Dokumentation.

### Typische Denkfehler

- «Das aktuelle Segment genügt.» Es beantwortet die Frage nach den Kunden von heute,
  nicht nach dem Umsatz von damals.
- «Ein Join über `kunde_id` genügt.» Bei einer Historie vervielfacht er Zeilen.
- «Die erste Version beginnt am Tag des Abzugs.» Dann fänden alle Bestellungen vor dem
  15. März 2025 keine Version.

Vollständiger Lösungsweg mit Ausgaben:
[uebung-2_umsatz-mit-neukunden_loesung.ipynb](uebung-2_umsatz-mit-neukunden_loesung.ipynb)

</details>
