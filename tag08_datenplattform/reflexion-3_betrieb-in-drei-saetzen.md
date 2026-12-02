# Reflexion 3: Betrieb in drei Sätzen

Im Team, 10 Minuten, danach 5 Minuten im Plenum. Jedes Team erklärt die
Meldung eines anderen Teams.

## Ausgangslage

Nach Sprint 4, vor der Übergabe. Nach dem Kurs läuft die Plattform ohne die
Kursleitung weiter. Wer eine Störung meldet, braucht rasch drei Antworten: Wo
liegt die Ursache, was ist jetzt zu tun, und wer entscheidet? An einem Morgen
gehen vier Meldungen ein. Jede betrifft das Objekt eines Teams und wird von
einem anderen Team erklärt.

## Unterlagen

| Nr. | Meldung | Objekt, owner | erklärt |
|---:|---|---|---|
| 1 | Seit gestern stehen in `fakt_retoure` Retouren beim Grund `-1`, bisher nie eine. Das Retourenportal verwendet neu den Code G7. | `fakt_retoure`, Team D | Team B |
| 2 | Ein Dashboard der Lagerleitung zeigt als Bestand 2025 24'827'111 Stück. Die Lagerleitung rechnet mit rund 80'000. | `fakt_lagerbestand`, Team C | Team A |
| 3 | `fakt_bestellung` hat für gestern keine Zeile. Die Bestelldatei von gestern ist 0 Byte gross, die Positionsdatei hat 124 Zeilen. | `fakt_bestellung`, Team A | Team C |
| 4 | Seit dem Ende von Tag 8 kommen in `fakt_ansicht` keine Ansichten mehr dazu. Unter `web/` in der Landing Zone liegen seither neue Dateien. | `fakt_ansicht`, Team B | Team D |

Die Angaben `owner` und `freshness_slo` stehen im Kommentar jedes Objekts, die
Kontrollwerte im Kopf jeder Datei.

## Aufgabe

Erklären Sie Ihre Meldung dem Betrieb in genau drei Sätzen, je einem Satz zu
diesen Fragen:

1. Wo liegt die Ursache, in der Quelle, in der Plattform oder in der Nutzung?
   Mit welcher Prüfung und welcher erwarteten Zahl belegen Sie das?
2. Was ist jetzt zu tun, und was ausdrücklich nicht?
3. Wer entscheidet, und wer wird informiert?

Schreiben Sie die drei Sätze auf. Im Plenum lesen zwei Teams vor, und das Team,
dem das Objekt gehört, ergänzt oder widerspricht.

> [!TIP]
> Tipps und Lösung: [Lösungen/tag08_datenplattform/reflexion-3_betrieb-in-drei-saetzen.md](../Lösungen/tag08_datenplattform/reflexion-3_betrieb-in-drei-saetzen.md)
