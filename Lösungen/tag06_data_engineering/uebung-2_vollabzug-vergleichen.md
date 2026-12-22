# Vollabzug vergleichen

Aufgabe: [tag06_data_engineering/uebung-2_vollabzug-vergleichen.ipynb](../../tag06_data_engineering/uebung-2_vollabzug-vergleichen.ipynb)

<details>
<summary><strong>Tipp 1</strong></summary>

Welche Spalte unterscheidet sich zwischen zwei Abzügen bei jedem Kunden, auch wenn sich am Kunden selbst nichts geändert hat?

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

`HASH_COLUMNS` soll nur Spalten enthalten, die den Kunden beschreiben. Was zur Lieferung gehört, bleibt draussen: `[column for column in march.columns if column not in (KEY, "abzug")]`.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-Notebook: [uebung-2_vollabzug-vergleichen_loesung.ipynb](uebung-2_vollabzug-vergleichen_loesung.ipynb)

Zwischen dem 15.3. und dem 15.7.2025 sind 6'331 Kunden eingefügt, 10'782 geändert und 0 gelöscht.

### Die zwei Fehlerquellen (Frage 1)

Die Spalte `abzug` steckt im Hash. Sie nennt das Datum des Abzugs und ist in jedem Abzug anders, deshalb unterscheidet sich der Hash bei allen 81'195 gemeinsamen Kunden. Herkunftsangaben beschreiben die Lieferung und gehören nicht in den Vergleich.

Kundennummern kommen doppelt vor, im März 37, im Juli 38. Die zweite Zeile trägt jeweils den Namen in Grossbuchstaben. Ohne eindeutigen Business Key lässt sich eine Zeile ihrem Gegenstück nicht zuordnen, `compare` bricht deshalb mit einer Meldung ab. Behalten wird der Satz mit regulärer Schreibweise, wie es die Survivorship-Regel aus Teil 3 verlangt. `keep="first"` trifft ihn hier nur, weil jede Kopie am Ende der Datei steht. Verlässlicher ist eine Regel auf dem Namen.

### Was sich geändert hat

Die geänderten Kunden unterscheiden sich im Segment (10'665) und im Ort (132). Für die Herbstkampagne zählen vor allem die Segmentwechsel. Die 132 Änderungen im Ort sind keine Umzüge, denn jedes Mal ist der Ort in einem der beiden Abzüge leer. Der Hash meldet jede Abweichung. Ob sie fachlich eine Änderung ist, zeigt erst der Blick auf die Werte. Tag 7 historisiert den Ort deshalb nicht.

### Gelöschte Kunden (Frage 2)

Fehlt ein Kunde in einem Vollabzug, wurde er in der Quelle gelöscht, oder der Abzug ist unvollständig. Der Core Layer sollte ihn deshalb behalten, als «nicht mehr geliefert» markieren und den Fall klären lassen.

Unter den Abzügen erkennt nur der Vergleich von Vollabzügen eine Löschung, denn ein inkrementeller Abzug enthält gelöschte Sätze nicht. Change Data Capture liefert Löschungen als eigene Einträge.

</details>
