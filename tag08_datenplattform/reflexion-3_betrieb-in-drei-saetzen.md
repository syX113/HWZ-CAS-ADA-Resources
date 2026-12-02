# Reflexion 3: Betrieb in drei Sätzen

| Format | Richtzeit | Sozialform |
|---|---|---|
| Erklärung in drei Sätzen | 10 Minuten, danach 5 Minuten Plenum | im Team, je Team eine Meldung |

## Ausgangslage

Nach Sprint 4, vor der Übergabe. Nach dem Kurs läuft die Plattform ohne die
Kursleitung weiter. Wer eine Störung meldet, braucht rasch drei Antworten: Wo
liegt die Ursache, was ist jetzt zu tun, und wer entscheidet? An einem Morgen
kommen vier Meldungen. Jede betrifft das Objekt eines Teams und wird von einem
anderen Team erklärt.

## Material

| Nr. | Meldung | Objekt, owner | erklärt |
|---:|---|---|---|
| 1 | `fakt_bestellung` hat für gestern keine Zeile. Die Bestelldatei von gestern ist 0 Byte gross, die Positionsdatei hat 124 Zeilen. | `fakt_bestellung`, Team A | Team C |
| 2 | Seit dem Ende von Tag 8 kommen in `fakt_ansicht` keine Ansichten mehr dazu. Unter `web/` in der Landing Zone liegen seither neue Dateien. | `fakt_ansicht`, Team B | Team D |
| 3 | Ein Dashboard der Lagerleitung zeigt als Bestand 2025 24'827'111 Stück. Die Lagerleitung rechnet mit rund 80'000. | `fakt_lagerbestand`, Team C | Team A |
| 4 | Seit gestern stehen in `fakt_retoure` Retouren beim Grund `-1`, bisher nie eine. Das Retourenportal verwendet neu den Code G7. | `fakt_retoure`, Team D | Team B |

Die Angaben `owner` und `freshness_slo` stehen im Kommentar jedes Objekts, die
Kontrollwerte im Kopf jeder Datei.

## Aufgabe

Erklären Sie Ihre Meldung dem Betrieb in genau drei Sätzen:

1. Ursache: Liegt sie in der Quelle, in der Plattform oder in der Nutzung? Mit
   welcher Prüfung und welcher erwarteten Zahl belegen Sie das?
2. Sofort: Was ist jetzt zu tun, und was ausdrücklich nicht?
3. Zuständig: Wer entscheidet, und wer wird informiert?

## Ergebnis

Drei Sätze je Team, schriftlich. Zwei Teams lesen im Plenum vor; das Team, dem
das Objekt gehört, ergänzt oder widerspricht.

> [!TIP]
> Tipps und Lösung: [Lösungen/tag08_datenplattform/reflexion-3_betrieb-in-drei-saetzen.md](../Lösungen/tag08_datenplattform/reflexion-3_betrieb-in-drei-saetzen.md)
