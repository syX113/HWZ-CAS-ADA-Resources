# Vereinbarung für den Bestand «Kunde»

<details>
<summary>Tipp 1</summary>

Jeder Punkt einer Vereinbarung muss prüfbar sein: Wer ist gemeint, was genau gilt, woran misst man es? Ein Systemname kann nichts entscheiden, und «möglichst» lässt sich nicht messen.

</details>

<details>
<summary>Tipp 2</summary>

Zur Qualitätsvorgabe: Rechnen Sie aus, wie viele fehlerhafte Bestellungen an einem Tag mit 150 Bestellungen schon 0.5 % ergeben. Und überlegen Sie, welche Fälle bei täglicher Lieferung des CRM wegfallen würden.

</details>

<details>
<summary>Lösung</summary>

### Korrigierte Fassung

| Punkt | Stichworte |
|---|---|
| Verantwortung | Data Owner Kunde, etwa Leitung Vertrieb; Pflege: Data Steward Kunde; Ansprechstelle: CRM-Team |
| Schlüsselbedeutung | eine Zeile ist ein Kunde nach dem Golden Record, ohne Dubletten; Business Key kunde_id |
| Aktualität | tägliche Lieferung, Stand des Vortags bis 07.00 Uhr verfügbar; gemessen als Abstand zwischen Stichtag und Bereitstellung |
| Ankündigungsfrist | Änderungen an Struktur und Codes, etwa neue Segmentwerte, zehn Arbeitstage im Voraus; das CRM-Team kündigt an, an Data Steward und Plattformteam |
| Qualität | Bestellungen ohne Kundenstammsatz höchstens 0.1 % je Monat; jeder Fall ins Fehlerverzeichnis; bis zur nächsten Lieferung Platzhaltersatz je Kundennummer |

Die Besetzungen und Fristen sind Beispiele. Entscheidend ist, dass jeder Punkt eine Rolle, einen Wert oder eine Messgrösse nennt.

### 1. Widerspruch: E-Mail als Schlüssel

94'043 Kunden haben 79'600 verschiedene Adressen; 24'027 Kunden teilen ihre Adresse mit anderen. Eine Adresse kann sich zudem ändern. Die E-Mail-Adresse identifiziert keinen Kunden. Schlüssel ist die kunde_id; die 37 bis 39 Dubletten je Abzug werden vorher entfernt.

### 2. Lücken

- «CRM-System» ist ein System, keine Rolle. Verantworten und entscheiden kann nur eine Person in einer Rolle.
- «möglichst aktuell» ist nicht prüfbar. Heute liegen zwischen zwei Abzügen bis zu 123 Tage (15.7. bis 15.11.), am Jahresende 47 Tage bis zum Ladeschnitt. Eine Uhrzeit oder Höchstdauer macht die Zusage messbar.
- Ohne Ankündigungsfrist erfährt die Plattform von einer Änderung erst, wenn eine Lieferung bricht.

### 3. Qualitätsvorgabe

**Heutiger Takt:** Die Vorgabe hält nicht. Im November liegt der Anteil bei 2.16 %, im Dezember bei 16.50 %. Ursache sind Kunden, die nach dem 15.11. angelegt wurden. Keine Prüfung in der Plattform behebt das; erst ein anderer Liefertakt.

**Tägliche Lieferung:** Die 1'465 Fälle aus dem Liefertakt entfallen, es bleiben die 30 fehlerhaften Kundennummern. Eine einzige davon ergibt an einem Tag mit weniger als 200 Bestellungen schon mehr als 0.5 %. An 21 der 24 Tage mit einem solchen Fehler wäre die Vorgabe verletzt. Gemessen je Tageslieferung lässt die Schwelle damit fast keinen Fehler zu.

**Anpassung:** Messung je Monat statt je Lieferung. Mit täglicher Lieferung läge der höchste Monatsanteil 2025 bei 0.09 % (Juli); eine Schwelle von 0.1 % je Monat hält und zeigt eine echte Verschlechterung an. Unabhängig von der Schwelle kommt jeder Fall ins Fehlerverzeichnis und wird an der Quelle korrigiert.

### Typische Denkfehler

- Die Schwelle auf 17 % anheben, damit sie hält. Dann misst sie nichts mehr.
- Die Fälle aus dem Liefertakt in der Plattform «reparieren». Die Ursache liegt in der Lieferung und wird dort vereinbart.

</details>
