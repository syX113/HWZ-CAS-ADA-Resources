# Eine Regel ändert sich rückwirkend

Aufgabe: [tag06_data_engineering/uebung-1_regel-aendert-sich.ipynb](../../tag06_data_engineering/uebung-1_regel-aendert-sich.ipynb)

<details>
<summary><strong>Tipp 1</strong></summary>

Überlegen Sie, was nach einem Lauf jedes Wegs noch vorhanden ist. Die neue Regel braucht den Status jeder Bestellung. Wo steht er nach dem ETL-Job noch, wo nach der ELT-Pipeline?

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Die neue Regel lautet `NEW_RULE = {"storniert", "retourniert"}`. Die ELT-Pipeline ruft damit nur `transform` erneut auf. Für den ETL-Job zeigt `files_still_in_source`, welche Tagesdateien das Shopsystem am 15.1.2026 noch aufbewahrt.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-Notebook: [uebung-1_regel-aendert-sich_loesung.ipynb](uebung-1_regel-aendert-sich_loesung.ipynb)

Die korrigierte Jahressumme beträgt 3'777'295.91 CHF, 12.1 % weniger als bisher. Liefern kann sie nur die ELT-Pipeline.

| Jahresumsatz 2025 | CHF |
|---|---:|
| alte Regel, beide Wege | 4'299'423.38 |
| neue Regel, ELT-Pipeline | 3'777'295.91 |
| ETL-Job, alte Regel bis 16.10. und neue danach | 4'138'675.81 |

### Die ELT-Pipeline (Frage 1)

Sie braucht einen einzigen Schritt, `transform` mit der neuen Regel auf dem vorhandenen Raw Layer. Dort liegen alle 58'110 Bestellungen mit ihrem Status und alle 84'310 Positionen, zusammen 142'420 Zeilen. Das Shopsystem wird nicht gebraucht, und die Zahl ist lange vor dem Jahresbericht Mitte Februar bereit.

### Der ETL-Job (Frage 2)

Im Ziel des ETL-Jobs liegen nur die 8'873 Summen je Tag und Kategorie. Der Status fehlt darin, die Retouren lassen sich also nicht nachträglich abziehen. Das Datenteam muss die Tagesdateien neu holen und bekommt vom Shopsystem am 15.1.2026 noch 76 Tage, ab dem 17.10.2025.

Wer die alte Regel bis zum 16.10. mit der neuen ab dem 17.10. kombiniert, erhält eine Zahl, die um 361'379.90 CHF zu hoch liegt und keiner der beiden Regeln folgt. Das Datenteam kann mit diesem Weg nur melden, dass die Korrektur für Januar bis Mitte Oktober nicht möglich ist.

Damit der ETL-Job solche Änderungen künftig umsetzen kann, müsste er die Tagesdateien selbst aufbewahren. Dann hat auch er einen Raw Layer. Bewahrt eine Quelle ihre Daten dauerhaft auf, ist ETL ohne Raw Layer vertretbar.

Der Raw Layer belegt hier 2.24 MB, das Ergebnis 0.06 MB. Bei grossen Beständen und bei Personendaten kommen Kosten und Pflichten dazu, die man vorher abwägt.

### Das Load Log (Frage 3)

Die Checksum je Datei (`_checksum`) zeigt zusammen mit `_run_id`, auf welchem Stand der Dateien eine Zahl beruht. Liefert die Quelle eine Datei später neu, verrät eine andere Checksum die Änderung. Das Log führt alle 730 Dateien auf, auch die leere Datei `bestellung_2025-02-12.csv` mit 0 Zeilen. Sie wurde also geliefert und ging nicht unterwegs verloren.

</details>
