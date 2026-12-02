# Golden Record für Kunden

Zu zweit, 12 Minuten.

## Ausgangslage

Der Data Steward für die Kundendaten führt die drei CRM-Abzüge vom 15.3., 15.7. und 15.11.2025 zu einem Golden Record zusammen, also zu einem gültigen Datensatz je Kunde. Das Controlling braucht ihn Ende Januar für den ersten Bericht «Umsatz je Kunde». Drei Fälle sind noch offen. Für jeden will der Data Steward eine Entscheidung und die Regel dahinter, damit gleiche Fälle künftig gleich entschieden werden.

## Unterlagen

### Fall 1: K035469

| Abzug | name | email | alter | ort | segment |
|---|---|---|---:|---|---|
| 15.3. | Lawrence Gonzalez | lawrencegonzalez@example.com | 64 | Beijing | neu |
| 15.3. | LAWRENCE GONZALEZ | lawrencegonzalez@example.com | 64 | Beijing | neu |
| 15.7. | Lawrence Gonzalez | lawrencegonzalez@example.com | 64 | Beijing | neu |
| 15.7. | LAWRENCE GONZALEZ | lawrencegonzalez@example.com | 64 | Beijing | neu |
| 15.11. | Lawrence Gonzalez | lawrencegonzalez@example.com | 64 | Beijing | privat |
| 15.11. | LAWRENCE GONZALEZ | lawrencegonzalez@example.com | 64 | Beijing | privat |

### Fall 2: K009622

| Abzug | name | ort | plz | region | segment |
|---|---|---|---|---|---|
| 15.3. | Benjamin Stewart | Itingá do Pará | 68633-000 | Pará | neu |
| 15.7. | Benjamin Stewart | Itingá do Pará | 68633-000 | Pará | privat |
| 15.11. | Benjamin Stewart | *(leer)* | 68633-000 | Pará | privat |

Im Abzug vom 15.11. fehlt bei 77 Kunden der Ort, der am 15.7. noch gefüllt war.

### Fall 3: K054655 und K099718

| kunde_id | name | email | alter | geschlecht | ort | land | erfasst_am |
|---|---|---|---:|---|---|---|---|
| K054655 | Aaron Brown | aaronbrown@example.com | 38 | M | Denton | United States | 2022-06-01 |
| K099718 | Aaron Brown | aaronbrown@example.com | 38 | M | Taiyuan | China | 2024-11-29 |

Aus dem Profiling des Abzugs vom 15.11. (94'043 Kunden ohne Dubletten): 24'027 Kunden (25.5 %) teilen ihre E-Mail-Adresse mit mindestens einem anderen Kunden, bis zu 20 Kunden je Adresse. 797 Kunden stimmen mit einem anderen in Name, E-Mail, Alter und Geschlecht überein.

## Aufgabe

1. Fall 1
   - Wie viele Golden Records entstehen aus den sechs Zeilen?
   - Welcher Name gilt?
   - Welches Segment gilt, und ab welchem Abzug?
2. Fall 2
   - Welcher Ort gilt? Wählen Sie zwischen den Regeln «jüngster gefüllter Wert» und «jüngster Wert».
   - Welche Frage stellen Sie dem CRM-Team, bevor die Regel für alle 77 Fälle gilt?
3. Fall 3
   - Führen Sie die beiden Kundennummern zusammen?
   - Wer entscheidet darüber?
   - Was wird festgehalten?

Notieren Sie für jeden Fall Ihre Entscheidung und die Regel, nach der Sie entschieden haben. Ein Satz Begründung genügt.

> [!TIP]
> Tipps und Lösung: [Lösungen/tag04_architektur_governance/uebung-2_golden-record.md](../Lösungen/tag04_architektur_governance/uebung-2_golden-record.md)
