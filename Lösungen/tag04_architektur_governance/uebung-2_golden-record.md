# Golden Record für Kunden

Aufgabe: [tag04_architektur_governance/uebung-2_golden-record.md](../../tag04_architektur_governance/uebung-2_golden-record.md)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Unterscheiden Sie zwei Arten von Fällen. In Fall 1 und 2 steht dieselbe Kundennummer mehrfach da; die Frage ist, welcher Wert überlebt. In Fall 3 stehen zwei Nummern da; die Frage ist, ob es dieselbe Person ist.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Survivorship-Regeln bestimmen den überlebenden Wert: Source Priority (die führende Quelle gewinnt), Most Recent (der jüngste Wert), Most Complete (ein gefüllter Wert vor einem leeren), Most Frequent (die Mehrheit über die Quellen). Sie dürfen je Attribut verschieden sein. Für Fall 3: Wie viel sagt eine gleiche E-Mail-Adresse, wenn ein Viertel der Kunden die Adresse mit anderen teilt?

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

| Fall | Entscheidung | Regel |
|---|---|---|
| 1 K035469 | ein Golden Record, Name «Lawrence Gonzalez», Segment «privat» | Schreibweise mit Gross- und Kleinbuchstaben; Most Recent |
| 2 K009622 | Ort «Itingá do Pará» | jüngster gefüllter Wert, nach Rückfrage beim CRM-Team |
| 3 K054655, K099718 | nicht zusammenführen | im Zweifel trennen |

### Begründung

#### Fall 1: ein Golden Record

Die sechs Zeilen sind ein Kunde. Je Abzug stehen zwei Zeilen, die sich nur in der Schreibweise des Namens unterscheiden; das sind die bekannten Dubletten der Quelle (37, 38 und 39 je Abzug). Nach dem Standardisieren der Gross- und Kleinschreibung sind sie gleich.

- Name: «Lawrence Gonzalez». Regel: Schreibweise mit Gross- und Kleinbuchstaben vor reinen Grossbuchstaben.
- Segment: aktuell «privat» (Most Recent). Mit Historie entstehen zwei Versionen: «neu» ab dem Abzug vom 15.3., «privat» ab dem Abzug vom 15.11. Der tatsächliche Wechsel liegt irgendwann zwischen 15.7. und 15.11. Vollabzüge zeigen nur, dass sich etwas geändert hat, nicht wann.

#### Fall 2: Ort «Itingá do Pará»

Für den Ort gilt der jüngste gefüllte Wert, also Most Complete und unter den gefüllten Werten Most Recent. Die Regel «jüngster Wert» würde den leeren Ort vom 15.11. übernehmen. Postleitzahl und Region sind am 15.11. unverändert; ein Umzug ist damit unwahrscheinlich, eine Lücke in der Lieferung wahrscheinlich. Für das Segment gilt weiter der jüngste Wert. Die Regeln unterscheiden sich je Attribut.

Frage an das CRM-Team: Bedeutet ein leeres Feld im Vollabzug «nicht geliefert» oder «bewusst gelöscht», etwa auf Wunsch des Kunden? Bei einer Löschung darf der alte Wert im Golden Record nicht weiterleben. Erst mit der Antwort gilt die Regel für alle 77 Fälle.

#### Fall 3: nicht zusammenführen

Gleich sind Name, E-Mail, Alter und Geschlecht. Verschieden sind Land, Ort und Erfassungsdatum, zweieinhalb Jahre auseinander. Die Übereinstimmungen wiegen hier wenig: 25.5 % der Kunden teilen ihre E-Mail-Adresse, und 797 Kunden stimmen mit einem anderen in allen vier Merkmalen überein. Eine Übereinstimmung zählt umso weniger, je häufiger sie auch bei verschiedenen Personen vorkommt.

Im Zweifel wird nicht zusammengeführt. Ein falsches Zusammenführen vermischt Bestellungen, Einwilligungen und Personendaten zweier Menschen und ist schwer rückgängig zu machen. Eine verpasste Dublette lässt nur einen doppelten Satz stehen.

Über den Einzelfall entscheidet der Data Steward für die Kundendaten. Die Matching-Regel, also welche Merkmale mit welchen Schwellen verglichen werden, genehmigt der Data Owner für die Kundendaten. Festgehalten wird das Paar mit «geprüft, keine Dublette» in der Liste der Dublettenkandidaten, damit es beim nächsten Lauf nicht erneut auftaucht.

### Typische Denkfehler

- Über die E-Mail-Adresse abgleichen. Sie identifiziert in diesem Bestand keine Person.
- Den leeren Ort als neuesten Stand übernehmen, ohne zu klären, was leer bedeutet.
- Fall 1 als zwei Kunden zählen, weil der Name verschieden geschrieben ist.

</details>
