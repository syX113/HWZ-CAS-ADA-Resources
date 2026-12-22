# Vereinbarung für den Bestand «Kunde»

Aufgabe: [tag04_architektur_governance/uebung-2_vereinbarung-kunde.md](../../tag04_architektur_governance/uebung-2_vereinbarung-kunde.md)

<details>
<summary><strong>Tipp 1</strong></summary>

Jeder Punkt einer Vereinbarung muss prüfbar sein: Wer ist gemeint, was genau gilt, und woran misst man es? Ein System kann nichts entscheiden. Nicht jeder Punkt des Entwurfs ist falsch.

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Überlegen Sie bei der Qualitätsvorgabe, welche Fälle wegfallen, wenn das CRM täglich liefert, und welche bleiben. Zeigt eine Schwelle je Lieferung bei den verbleibenden Fällen noch etwas Sinnvolles an?

</details>

<details>
<summary><strong>Lösung</strong></summary>

So könnte die korrigierte Vereinbarung aussehen. Besetzungen und Fristen sind Beispiele.

| Punkt | Korrigierte Fassung |
|---|---|
| Verantwortung | Data Owner für die Kundendaten, etwa die Leitung Vertrieb. Die Daten pflegt der Data Steward für die Kundendaten, Ansprechstelle ist das CRM-Team. |
| Grain und Key | Eine Zeile ist ein Kunde nach dem Golden Record, ohne Dubletten. Business Key: kunde_id. |
| Freshness | unverändert: tägliche Lieferung, Stand des Vortags bis 07.00 Uhr verfügbar |
| Ankündigungsfrist | zehn Arbeitstage für Änderungen an Struktur und Codes, etwa neue Segmentwerte; das CRM-Team informiert den Data Steward und das Plattformteam |
| Qualität | Bestellungen ohne Kundenstammsatz höchstens 0.1 % je Monat; jeder Fall kommt ins Fehlerverzeichnis, und bis zur nächsten Lieferung steht für die Kundennummer ein Platzhaltersatz |

### Widerspruch zu den Fakten

Falsch ist der Key. 94'043 Kunden haben 79'600 verschiedene E-Mail-Adressen, und 24'027 Kunden teilen ihre Adresse mit anderen. Zudem kann sich eine Adresse ändern. Als Key eignet sich die kunde_id, nachdem die 37 bis 39 Dubletten je Abzug entfernt sind.

### Fehlende und nicht prüfbare Punkte

«CRM-System» nennt ein System, verantworten kann aber nur eine Person in einer Rolle. Die Ankündigungsfrist fehlt ganz; ohne sie erfährt die Plattform von einer Änderung erst, wenn eine Lieferung bricht.

Die Freshness kann bleiben. Sie nennt einen Zeitpunkt, zu dem sich prüfen lässt, ob die Lieferung da ist. Gegenüber heute, mit bis zu 123 Tagen zwischen zwei Abzügen (15.7. bis 15.11.), ist die tägliche Lieferung ausserdem die grösste Verbesserung im Entwurf.

### Qualitätsvorgabe

Mit dem heutigen Liefertakt hält die Vorgabe nicht. Im November fehlt bei 2.16 % der Bestellungen der Kundenstammsatz, im Dezember bei 16.50 %. Der Grund sind die 1'465 Bestellungen von Kunden, die nach dem 15.11. angelegt wurden. Eine Prüfung in der Plattform ändert daran nichts, und eine auf 17 % angehobene Schwelle würde nichts mehr messen. Es braucht einen anderen Liefertakt.

Mit der täglichen Lieferung entfallen diese 1'465 Fälle, und es bleiben die 30 fehlerhaften Kundennummern. Trotzdem hält die Vorgabe nicht: An 21 der 24 Tage mit einem solchen Fehler läge der Anteil über 0.5 %. Der Shop erhält an den meisten Tagen weniger als 200 Bestellungen, da genügt eine einzige fehlerhafte Nummer. Ob die Vorgabe anschlägt, hinge also vor allem davon ab, wie viele Bestellungen an diesem Tag eingehen.

Deshalb misst die korrigierte Fassung je Monat statt je Lieferung. Mit täglicher Lieferung läge der höchste Monatsanteil 2025 bei 0.09 % (Juli). Eine Schwelle von 0.1 % je Monat hält damit und schlägt an, wenn die Erfassung schlechter wird. Jeder einzelne Fall kommt trotzdem ins Fehlerverzeichnis und wird an der Quelle korrigiert.

</details>
