# Eine Regel ändert sich rückwirkend

Aufgabe: [tag06_data_engineering/uebung-1_regel-aendert-sich.ipynb](../../tag06_data_engineering/uebung-1_regel-aendert-sich.ipynb)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Überlegen Sie, was nach einem Lauf jedes Wegs noch vorhanden ist. Die neue Regel
braucht den Status jeder Bestellung. Wo steht dieser Status nach dem ETL-Job noch, wo
nach der ELT-Pipeline?

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Die neue Regel lautet `NEW_RULE = {"storniert", "retourniert"}`. Die ELT-Pipeline ruft
damit nur `transform` erneut auf. Für den ETL-Job zeigt `files_still_in_source`, welche
Tagesdateien das Shopsystem am 15.1.2026 noch aufbewahrt.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

Die ELT-Pipeline liefert die korrigierte Jahressumme mit einem einzigen Schritt. Der
ETL-Job kann sie für Januar bis Mitte Oktober nicht mehr liefern.

| Grösse | Wert |
|---|---:|
| Zeilen im Ergebnis, beide Wege | 8'873 |
| Jahresumsatz vor der Regeländerung, CHF | 4'299'423.38 |
| Zeilen im Raw Layer der ELT-Pipeline | 142'420 |
| Jahresumsatz nach der Regeländerung, CHF | 3'777'295.91 |
| Veränderung | -12.1 % |
| ETL-Job, alte Regel bis 16.10. und neue danach, CHF | 4'138'675.81 |

### Begründung

#### Vor der Regeländerung

Beide Wege liefern dasselbe Ergebnis, 8'873 Zeilen (Tag und Kategorie) und einen
Jahresumsatz von 4'299'423.38 CHF. Der Raw Layer der ELT-Pipeline enthält 142'420
Zeilen, nämlich 58'110 Bestellungen und 84'310 Positionen, mit Herkunftsangaben. Das
Load Log führt alle 730 Dateien auf, auch die leere Datei `bestellung_2025-02-12.csv`
mit 0 Zeilen.

#### Die ELT-Pipeline

Die ELT-Pipeline liefert die korrigierte Zahl mit einem einzigen Schritt, `transform`
mit der neuen Regel auf dem vorhandenen Raw Layer. Der Jahresumsatz sinkt auf
3'777'295.91 CHF, also um 12.1 %. Die Quelle wird nicht gebraucht, und die Zahl ist
lange vor dem Jahresbericht Mitte Februar bereit.

#### Der ETL-Job

Der ETL-Job hat im Ziel nur Summen je Tag und Kategorie. Der Status ist dort nicht mehr
vorhanden, die Retouren lassen sich nicht herausrechnen. Das Datenteam muss die Daten
neu beschaffen. Das Shopsystem hat am 15.1.2026 aber nur noch die 76 Tagesdateien ab
dem 17.10.2025. Kombiniert man die alte Regel bis zum 16.10. mit der neuen danach,
ergeben sich 4'138'675.81 CHF, also 361'379.90 CHF zu viel. Diese Zahl folgt keiner
Regel und ist für keinen Zweck brauchbar. Mit dem ETL-Job allein kann das Datenteam nur
melden, dass die Korrektur für Januar bis Mitte Oktober nicht möglich ist.

#### Was der Raw Layer kostet

Der Raw Layer belegt 2.24 MB, das Ergebnis 0.06 MB. Bei diesem Bestand ist das
vernachlässigbar. Bei grossen Beständen und bei Personendaten ist der Raw Layer eine
Entscheidung mit Kosten und Pflichten.

#### Load Log

Die Checksum `_checksum` je Datei zusammen mit `_run_id` zeigt, auf welchem Stand der
Dateien eine Zahl beruht. Liefert die Quelle eine Datei später neu, verrät eine andere
Checksum die Änderung.

### Typische Denkfehler

- «Der ETL-Job zieht die Retouren einfach von den Summen ab.» Dafür bräuchte es den
  Status je Bestellung, und der ist im Ergebnis verschwunden.
- «Die Quelle hat die Daten ja noch.» Nur 90 Tage lang. Wer sich auf die Quelle
  verlässt, ist von deren Aufbewahrungsregeln abhängig.
- «ELT ist immer besser.» ELT verschiebt Kosten in Storage und Verwaltung der Rohdaten.
  Bei einer Quelle, die alles dauerhaft aufbewahrt, ist ETL vertretbar.

Vollständiger Lösungsweg mit Ausgaben:
[uebung-1_regel-aendert-sich_loesung.ipynb](uebung-1_regel-aendert-sich_loesung.ipynb)

</details>
