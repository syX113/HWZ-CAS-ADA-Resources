# Golden Record für Kunden

Aufgabe: [tag04_architektur_governance/uebung-2_golden-record.md](../../tag04_architektur_governance/uebung-2_golden-record.md)

<details>
<summary><strong>Tipp 1</strong></summary>

In Fall 1 und 2 steht dieselbe Kundennummer mehrfach da; gefragt ist, welcher Wert überlebt. In Fall 3 stehen zwei Nummern da; gefragt ist, ob es dieselbe Person ist.

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Survivorship-Regeln bestimmen den überlebenden Wert: Source Priority (die führende Quelle gewinnt), Most Recent (der jüngste Wert), Most Complete (ein gefüllter Wert vor einem leeren), Most Frequent (die Mehrheit über die Quellen). Sie dürfen je Attribut verschieden sein.

Zu Fall 3: Wie viel sagt eine gleiche E-Mail-Adresse, wenn ein Viertel der Kunden die Adresse mit anderen teilt?

</details>

<details>
<summary><strong>Lösung</strong></summary>

| Fall | Entscheidung | Regel |
|---|---|---|
| 1 K035469 | ein Golden Record, Name «Lawrence Gonzalez», Segment «privat» | Schreibweise mit Gross- und Kleinbuchstaben; Most Recent |
| 2 K009622 | Ort «Itingá do Pará» | jüngster gefüllter Wert, nach Rückfrage beim CRM-Team |
| 3 K054655, K099718 | nicht zusammenführen | im Zweifel trennen |

### Fall 1

Alle sechs Zeilen beschreiben einen Kunden. Je Abzug stehen zwei Zeilen da, die sich nur in der Schreibweise des Namens unterscheiden. Solche Dubletten liefert das CRM in jedem Abzug, 37, 38 und 39. Sind Gross- und Kleinschreibung vereinheitlicht, sind die Zeilen gleich. Als Name gilt die Schreibweise mit Gross- und Kleinbuchstaben.

Beim Segment gilt der jüngste Wert, also «privat». Wer die Historie führt, erhält zwei Versionen: «neu» ab dem Abzug vom 15.3. und «privat» ab dem Abzug vom 15.11. Wann genau der Wechsel stattfand, zeigen Vollabzüge nicht; er liegt irgendwann zwischen dem 15.7. und dem 15.11.

### Fall 2

Postleitzahl und Region sind am 15.11. unverändert. Ein Umzug ist deshalb unwahrscheinlich, eine Lücke in der Lieferung wahrscheinlich. Für den Ort gilt darum der jüngste gefüllte Wert, also Most Complete und unter den gefüllten Werten Most Recent. Mit der Regel «jüngster Wert» stünde im Golden Record ein leerer Ort. Für das Segment gilt weiterhin der jüngste Wert.

Bevor die Regel für alle 77 Fälle gilt, braucht es eine Antwort des CRM-Teams: Heisst ein leeres Feld im Vollabzug «nicht geliefert» oder «bewusst gelöscht», etwa auf Wunsch des Kunden? Wurde gelöscht, darf der alte Wert im Golden Record nicht weiterleben.

### Fall 3

Gleich sind Name, E-Mail, Alter und Geschlecht. Verschieden sind Land und Ort, und erfasst wurden die beiden im Abstand von zweieinhalb Jahren. Die Übereinstimmungen sagen in diesem Bestand wenig aus: 25.5 % der Kunden teilen ihre E-Mail-Adresse, und 797 Kunden stimmen mit einem anderen in allen vier Merkmalen überein.

Im Zweifel bleiben die beiden getrennt. Falsch zusammengeführt, würden Bestellungen, Einwilligungen und Personendaten zweier Menschen vermischt, und das lässt sich später kaum mehr trennen. Bleibt eine echte Dublette unentdeckt, steht nur ein Satz zu viel im Bestand.

Den Einzelfall entscheidet der Data Steward für die Kundendaten. Die Matching-Regel, also welche Merkmale mit welchen Schwellen verglichen werden, genehmigt der Data Owner für die Kundendaten. Das Paar kommt mit dem Vermerk «geprüft, keine Dublette» in die Liste der Dublettenkandidaten, damit es beim nächsten Lauf nicht wieder auftaucht.

</details>
