# Neue Statuswerte

Aufgabe: [tag06_data_engineering/uebung-2_neue-statuswerte.ipynb](../../tag06_data_engineering/uebung-2_neue-statuswerte.ipynb)

<details>
<summary><strong>Tipp 1</strong></summary>

Vergleichen Sie den Anteil stornierter Bestellungen im November und im Dezember. Was müsste eine Prüfung kennen, um die Änderung zu bemerken: nur die Spalten oder auch die Werte?

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Fragen Sie sich für jede Prüfung, ob eine Kennzahl falsch wird, wenn der Lauf trotzdem weitergeht. Dann passt `"stop"`, sonst `"warn"`. Für das Mapping genügt ein Dictionary vom Kürzel zum Wort, etwa `{"V": "versandt", ...}`.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-Notebook: [uebung-2_neue-statuswerte_loesung.ipynb](uebung-2_neue-statuswerte_loesung.ipynb)

Der Dezemberumsatz beträgt 599'351.83 CHF. Im Bericht standen 699'595.39 CHF, 16.7 % zu viel, weil 100'243.56 CHF aus stornierten Bestellungen mitgezählt wurden. Auch die Stornoquote von 0 % kommt von den Kürzeln. So lautet die Antwort an das Controlling.

### Warum die Schemaprüfung nichts bemerkt (Frage 1)

Spaltennamen, Reihenfolge und Datentyp sind gleich geblieben, und mehr prüft sie nicht. Die Regel `status != "storniert"` läuft weiter, schliesst aber keine Bestellung mehr aus, weil Stornierungen jetzt `S` heissen.

Erkennen lässt sich die Änderung an den Werten oder an ihrer Verteilung. Die Wertprüfung findet im Dezember 8'027 Bestellungen mit unbekanntem Status (V 2'402, A 2'017, O 1'701, S 1'116, R 791). Der Anteil stornierter Bestellungen fällt von rund 15 % auf 0 %.

### Das Quality Gate (Frage 2)

| Prüfung | Reaktion | Begründung |
|---|---|---|
| unbekannte Statuswerte | `stop` | Solange die Bedeutung unklar ist, darf keine Kennzahl entstehen. |
| Anteil Stornierungen | `stop` | 0 % zeigt, dass die Umsatzregel nicht mehr greift. |
| fehlender Status | `warn` | Einzelfälle kommen auch sonst vor, über das Jahr 0.04 %. |

Mit diesen Einstellungen gibt das Gate den November frei und hält den Dezember an. Die erlaubten Bereiche sind fachliche Entscheidungen und mit dem Controlling abzustimmen.

Unbekannte Werte als «sonstige» zu laden, hilft nicht. Der Lauf ginge durch, die Zahlen blieben falsch, und der Hinweis darauf wäre verschwunden.

### Das Mapping (Abschnitt 4)

```python
STATUS_MAP = {"V": "versandt", "A": "abgeschlossen", "O": "offen", "S": "storniert", "R": "retourniert"}
```

Der Core Layer bildet die Kürzel ab. Danach meldet die Wertprüfung nichts mehr, und der Dezember stimmt wieder. Der Raw Layer behält die Kürzel, damit nachvollziehbar bleibt, was die Quelle geschickt hat.

### Was das Shopsystem hätte tun müssen (Frage 3)

Die Änderung ankündigen und den Data Contract als Version 2.0 mit den neuen Werten veröffentlichen, bevor sie wirksam wird. Eine geänderte Wertemenge ist ein Breaking Change, und die Consumer brauchen Zeit, ihr Mapping anzupassen.

</details>
