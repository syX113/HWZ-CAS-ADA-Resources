# Reflexion 2: Laden und Historie

Zu zweit, je eine Person aus zwei verschiedenen Teams, 10 Minuten, danach
5 Minuten im Plenum.

## Ausgangslage

Nach dem Block Stream und Batch, vor Sprint 3. Die Dimensionen stehen, der Core
Layer wird mit jeder Nachlieferung nachgeführt, und in Sprint 3 binden die Fact
Tables jede Zeile an eine Version. Prüfen Sie vorher, ob Ihr Bild stimmt. Was
behält die Plattform beim Laden, was historisiert sie, und was nicht?

In der Pause sitzen zwei Personen aus dem Controlling mit am Tisch, die ab
Januar mit der Plattform arbeiten. Dabei fallen fünf Aussagen:

1. «Von den drei CRM-Abzügen muss der Raw Layer nur den neusten aufbewahren.
   Die Historie steht ja in `dim_kunde`.»
2. «Zieht eine Kundin um, zeigen auch ihre Bestellungen vor dem Umzug den neuen
   Ort.»
3. «`fakt_bestellung` zeigt zu jeder Bestellung das Segment, das die Kundin am
   Bestelltag hatte.»
4. «Die Nachlieferungen enthalten Events, die schon geladen sind. Deshalb wird
   `fakt_ansicht` einige Ansichten doppelt zählen.»
5. «Ein Bericht zeigt für Juni 2025 nach einem Ladelauf 19'681 Ansichten, nach
   dem nächsten 19'750. Eine der beiden Zahlen ist falsch.»

## Unterlagen

| Angabe aus dem Datenbestand 2025 | Wert |
|---|---:|
| Kunden in den CRM-Vollabzügen vom 15.3., 15.7. und 15.11.2025 | 81'195, 87'526, 94'043 |
| Versionen in `dim_kunde`, ohne die zwei Platzhalter | 116'682 |
| Zeilen der ersten Nachlieferung in `raw_web.event` | 3'980 |
| Zuwachs von `core.event` bei derselben Nachlieferung | 3'460 |

## Aufgabe

1. Entscheiden Sie je Aussage: «stimmt», «stimmt nicht» oder «stimmt nur,
   wenn …».
2. Begründen Sie jedes Urteil kurz, wo möglich mit einer Zahl.
3. Markieren Sie die Aussage, bei der Sie sich nicht einig waren. Im Plenum
   wird sie ausführlicher besprochen.

> [!TIP]
> Tipps und Lösung: [Lösungen/tag08_datenplattform/reflexion-2_laden-und-historie.md](../Lösungen/tag08_datenplattform/reflexion-2_laden-und-historie.md)
