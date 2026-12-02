# Vereinbarung für den Bestand «Kunde»

Aufgabe: [tag04_architektur_governance/uebung-2_vereinbarung-kunde.md](../../tag04_architektur_governance/uebung-2_vereinbarung-kunde.md)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Jeder Punkt einer Vereinbarung muss prüfbar sein: Wer ist gemeint, was genau gilt, woran misst man es? Ein Systemname kann nichts entscheiden. Nicht jeder Punkt des Entwurfs ist falsch.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Zur Qualitätsvorgabe: Überlegen Sie, welche Fälle bei täglicher Lieferung des CRM wegfallen und welche bleiben. Dann fragen Sie, ob eine Schwelle je Lieferung bei den verbleibenden Fällen noch etwas Sinnvolles anzeigt.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

| Punkt | Ihre Fassung |
|---|---|
| Verantwortung | Data Owner für die Kundendaten, etwa die Leitung Vertrieb |
| Grain und Key | Eine Zeile ist ein Kunde nach dem Golden Record, ohne Dubletten. Business Key: kunde_id. |
| Freshness | unverändert: tägliche Lieferung, Stand des Vortags bis 07.00 Uhr verfügbar |
| Ankündigungsfrist | zehn Arbeitstage; das CRM-Team kündigt an |
| Qualität | Bestellungen ohne Kundenstammsatz höchstens 0.1 % je Monat |

Ergänzungen zu den Punkten:

- Verantwortung: Die Daten pflegt der Data Steward für die Kundendaten, Ansprechstelle ist das CRM-Team.
- Ankündigungsfrist: Sie gilt für Änderungen an Struktur und Codes, etwa neue Segmentwerte. Die Ankündigung geht an den Data Steward und an das Plattformteam.
- Qualität: Jeder Fall kommt ins Fehlerverzeichnis. Bis zur nächsten Lieferung steht für jede Kundennummer ohne Stammsatz ein Platzhaltersatz.

Die Besetzungen und Fristen sind Beispiele. Entscheidend ist, dass jeder Punkt eine Rolle, einen Wert oder eine Messgrösse nennt.

Die Qualitätsvorgabe des Entwurfs hält in keinem der beiden Fälle. Darum misst die korrigierte Fassung je Monat statt je Lieferung.

### Begründung

#### Widerspruch: E-Mail als Key

94'043 Kunden haben 79'600 verschiedene Adressen; 24'027 Kunden teilen ihre Adresse mit anderen. Eine Adresse kann sich zudem ändern. Die E-Mail-Adresse identifiziert keinen Kunden. Key ist die kunde_id; die 37 bis 39 Dubletten je Abzug werden vorher entfernt.

#### Was fehlt oder nicht prüfbar ist

- «CRM-System» ist ein System, keine Rolle. Verantworten und entscheiden kann nur eine Person in einer Rolle.
- Ohne Ankündigungsfrist erfährt die Plattform von einer Änderung erst, wenn eine Lieferung bricht.

Die Freshness ist in Ordnung. Sie nennt einen Zeitpunkt, an dem sich prüfen lässt, ob die Lieferung da ist. Heute liegen zwischen zwei Abzügen bis zu 123 Tage (15.7. bis 15.11.); die tägliche Lieferung ist die eigentliche Verbesserung des Entwurfs.

#### Qualitätsvorgabe

- Heutiger Takt: Die Vorgabe hält nicht. Im November liegt der Anteil bei 2.16 %, im Dezember bei 16.50 %. Ursache sind die 1'465 Bestellungen von Kunden, die nach dem 15.11. angelegt wurden. Keine Prüfung in der Plattform behebt das, erst ein anderer Liefertakt.
- Tägliche Lieferung: Die 1'465 Fälle aus dem Liefertakt entfallen, es bleiben die 30 fehlerhaften Kundennummern. An 21 der 24 Tage mit einem solchen Fehler läge der Anteil über 0.5 %, weil der Shop an den meisten Tagen weniger als 200 Bestellungen erhält. Je Tageslieferung gemessen schlägt die Vorgabe damit bei fast jedem einzelnen Fehler an. Ob sie anschlägt, hängt dann mehr davon ab, wie viele Bestellungen an diesem Tag eingingen, als von der Qualität der Lieferung.
- Anpassung: Gemessen wird je Monat statt je Lieferung. Mit täglicher Lieferung läge der höchste Monatsanteil 2025 bei 0.09 % (Juli). Eine Schwelle von 0.1 % je Monat hält und zeigt eine echte Verschlechterung an. Unabhängig von der Schwelle kommt jeder Fall ins Fehlerverzeichnis und wird an der Quelle korrigiert.

### Typische Denkfehler

- Die Schwelle auf 17 % anheben, damit sie mit dem heutigen Takt hält. Dann misst sie nichts mehr.
- Die Fälle aus dem Liefertakt in der Plattform «reparieren». Die Ursache liegt in der Lieferung und wird dort vereinbart.
- Eine Schwelle je Tageslieferung für besonders streng und damit gut halten. An einem gewöhnlichen Tag überschreitet schon eine einzige fehlerhafte Bestellung 0.5 %.
- Jeden Punkt des Entwurfs ändern. Die Freshness ist bereits prüfbar und kann bleiben.

</details>
