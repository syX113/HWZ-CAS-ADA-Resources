# Neue Statuswerte

Aufgabe: [tag06_data_engineering/uebung-2_neue-statuswerte.ipynb](../../tag06_data_engineering/uebung-2_neue-statuswerte.ipynb)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Vergleichen Sie den Anteil stornierter Bestellungen im November und im Dezember. Was
müsste eine Prüfung kennen, um die Änderung zu bemerken: nur die Spalten oder auch die
Werte?

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Fragen Sie sich für jede Prüfung, ob eine Kennzahl falsch wird, wenn der Lauf trotzdem
weitergeht. Dann passt `"stop"`, sonst `"warn"`. Für das Mapping genügt ein
Dictionary vom Kürzel zum Wort, etwa `{"V": "versandt", ...}`.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

Nach dem Update liegt der Dezember um 16.7 % zu hoch, bei 699'595.39 statt
599'351.83 CHF. Bemerkt hätte das nur eine Prüfung der Werte, nicht die Schemaprüfung.
Mit dem Mapping ergibt der Dezember wieder 599'351.83 CHF. Dem Controlling kann das
Datenteam damit antworten, dass der Dezember 599'351.83 CHF statt 699'595.39 CHF beträgt
und die Stornoquote von 0 % von den Kürzeln kam.

| Prüfung | Reaktion | Begründung |
|---|---|---|
| unbekannte Statuswerte | `stop` | Solange die Bedeutung unklar ist, darf keine Kennzahl entstehen. |
| Anteil Stornierungen | `stop` | 0 % statt rund 15 % zeigt, dass die Umsatzregel nicht mehr greift. |
| fehlender Status | `warn` | Einzelfälle kommen auch sonst vor, über das Jahr 0.04 %. |

### Begründung

#### Der Monatsbericht

Die Regel `status != "storniert"` läuft weiter, trifft aber keine Bestellung mehr, weil
Stornierungen jetzt `S` heissen. 100'243.56 CHF aus stornierten Bestellungen zählen als
Umsatz.

#### Die zwei Prüfungen

Die Schemaprüfung meldet nichts, weil Spaltennamen, Reihenfolge und Datentyp gleich
geblieben sind. Die Wertprüfung findet im Dezember 8'027 Bestellungen mit unbekanntem
Status (V 2'402, A 2'017, O 1'701, S 1'116, R 791). Eine geänderte Wertemenge erkennt
nur eine Prüfung der Werte oder ihrer Verteilung.

#### Quality Gate

Mit den Einstellungen aus der Tabelle gibt das Gate den November frei und hält den
Dezember an. Die Bereiche selbst sind fachliche Entscheidungen und mit dem Controlling
abzustimmen.

#### Mapping

```python
STATUS_MAP = {"V": "versandt", "A": "abgeschlossen", "O": "offen", "S": "storniert", "R": "retourniert"}
```

Der Raw Layer behält die Kürzel, der Core Layer bildet sie ab. Danach meldet die
Wertprüfung nichts mehr, und der Dezember ergibt wieder 599'351.83 CHF.

#### Was das Shopsystem hätte tun müssen

Die Änderung ankündigen und den Data Contract als Version 2.0 mit den neuen Werten
veröffentlichen, bevor sie wirksam wird. Eine geänderte Wertemenge ist ein Breaking
Change; die Consumer brauchen Zeit, ihr Mapping anzupassen.

### Typische Denkfehler

- «Die Schemaprüfung hätte das gemeldet.» Sie prüft Namen und Typen, nicht die Werte.
- «Die Kürzel im Raw Layer überschreiben.» Der Raw Layer bleibt, wie geliefert; sonst
  lässt sich später nicht mehr nachvollziehen, was die Quelle geschickt hat.
- «Unbekannte Werte als ‹sonstige› laden.» Damit wird aus einer Störung eine stille
  Verfälschung.

Vollständiger Lösungsweg mit Ausgaben:
[uebung-2_neue-statuswerte_loesung.ipynb](uebung-2_neue-statuswerte_loesung.ipynb)

</details>
